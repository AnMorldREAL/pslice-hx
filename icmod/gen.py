"""common.hx + song part -> mod/data/<song>/indiecross.hx ; the other json files of the mod"""
import json, os, re, sys, shutil
sys.path.insert(0, '/home/claude/icport')
import build
HX = '/home/claude/icport/hx/'; OUT = build.OUT
PART = {'field': 'cup', 'devilhall': 'cup', 'hall': 'sans', 'papyrus': 'sans', 'factory': 'ink', 'machine': 'ink', 'gose': 'odd', 'void': 'odd'}
VIDEO = {'snake-eyes': 'cuphead-1', 'technicolor-tussle': 'cuphead-2', 'knockout': 'cuphead-3', 'whoopee': 'sans-1', 'sansational': 'sans-2', 'final-stretch': 'sans-3', 'burning-in-hell': 'sans-3b',
         'imminent-demise': 'bendy-1', 'terrible-sin': 'bendy-2', 'last-reel': 'bendy-3', 'last-reel-old': 'bendy-3', 'nightmare-run': 'bendy-4'}

DEBUG = '--debug' in sys.argv

def hoist(src):
    """Top level `var x = v;` becomes `x = v;`: such names live in the script's global table, so every function sees them
    and a function call does not have to copy all of them. All names are created at the top."""
    names = []; out = []; depth = 0
    strip = lambda l: re.sub(r"'(?:\\.|[^'\\])*'|\"(?:\\.|[^\"\\])*\"", "''", re.sub(r'//.*', '', l)) if "'" in l or '"' in l or '//' in l else l
    inraw = False
    for line in src.split('\n'):
        s = strip(line)
        if depth == 0 and re.match(r'\s*var\s', line):
            def f(m): names.append(m[2]); return m[1] + m[2]
            # only declarations at depth 0 of this line
            res = ''; d = 0; i = 0; q = None
            while i < len(line):
                c = line[i]
                if q:
                    if c == '\\': res += line[i:i + 2]; i += 2; continue
                    if c == q: q = None
                elif c in '\'"': q = c
                elif c in '{([': d += 1
                elif c in '})]': d -= 1
                elif d == 0 and re.match(r'var\s+(\w+)\s*;', line[i:]) and (i == 0 or not line[i - 1].isalnum()):
                    m = re.match(r'var\s+(\w+)\s*;', line[i:]); names.append(m[1]); i += len(m[0]); continue
                elif d == 0 and re.match(r'var\s+(\w+)', line[i:]) and (i == 0 or not line[i - 1].isalnum()):
                    m = re.match(r'var\s+(\w+)', line[i:]); names.append(m[1]); res += m[1]; i += len(m[0]); continue
                res += c; i += 1
            line = res
        out.append(line)
        depth += s.count('{') - s.count('}')
    dup = {n for n in names if names.count(n) > 1}
    assert not dup, ('declared twice', dup)
    return names, '\n'.join(out)

def script(song, title, stage, art):
    base = 'last-reel' if song == 'last-reel-old' else song
    src = open(HX + 'common.hx').read(); part = open(HX + PART[stage] + '.hx').read()
    # functions of the song part replace the common ones with the same name
    for fn in re.findall(r'^function (\w+)\(', part, re.M):
        src = re.sub(r'^function %s\(.*?^\}\n' % fn, '', src, flags=re.M | re.S) if re.search(r'^function %s\([^\n]*\{\n' % fn, src, re.M) else re.sub(r'^function %s\([^\n]*\n' % fn, '', src, flags=re.M)
    head, body = src.split('//--BODY--\n')
    names, body = hoist(body + '\n' + part)
    for n in re.findall(r'^function (\w+)\(', body, re.M): assert n not in names, ('function and variable', n)
    # x++ on local variables does nothing in this script engine
    body = re.sub(r'(^|[;{)\s])([A-Za-z_][\w.]*)\+\+', r'\1\2 += 1', body, flags=re.M); body = re.sub(r'(^|[;{)\s])([A-Za-z_][\w.]*)--', r'\1\2 -= 1', body, flags=re.M)
    assert '++' not in body and '--' not in re.sub(r'//.*', '', body), 'increment left'
    body = re.sub(r'^function (\w+)\(([\w, ]+)\)', lambda m: 'function %s(%s)' % (m[1], ', '.join('?' + p.strip() for p in m[2].split(','))), body, flags=re.M)
    scales = json.load(open('scales.json')); chars = json.load(open('chars.json')); ns = json.load(open('notescale.json'))
    pre = {'cup': 'cup/', 'sans': 'sans/', 'ink': 'bendy/', 'odd': 'gose/'}[PART[stage]]
    sc = {k: v for k, v in scales.items() if k.startswith((pre, 'ui/', 'icons/'))}
    fx = {('splash' if k == 'splash-src' else k): v for k, v in ns.items() if v < 1 and (k.startswith('fx') or k == 'splash-src')}
    ch = {k: v for k, v in chars.items()}
    j = lambda o: '[' + ', '.join("'%s' => %s" % (k, json.dumps(v)) for k, v in o.items()) + ']' if o else "['-' => 1]"
    decl = '\n'.join(' '.join('%s = null;' % n for n in names[i:i + 12]) for i in range(0, len(names), 12))
    t = head + '\n' + decl + '\n\n' + body
    for a, b in (('@SONG@', song), ('@STAGE@', stage), ('@SCALES@', j(sc)), ('@CHARS@', j(ch)), ('@FXSCALES@', j(fx)), ('@VIDEO@', 'indiecross-' + VIDEO[song] if song in VIDEO else ''), ('@ARTIST@', art.replace('&', 'and') if PART[stage] == 'ink' else art), ('@TITLE@', title.replace("'", "\\'"))):
        t = t.replace(a, b)
    if DEBUG:
        t = testmobile(t)
        # test build: engine callbacks and delayed functions report every native error to a file
        CB = 'onCreate|onCreatePost|onUpdate|onUpdatePost|onBeatHit|onStepHit|onSongStart|onStartCountdown|onCountdownStarted|onEndSong|onGameOver|onGameOverStart|onPause|onResume|onDestroy|goodNoteHitPre|goodNoteHit|noteMiss|opponentNoteHitPre|opponentNoteHit'
        cb = re.findall(r'^function (%s)\((\??\w*)\)' % CB, t, re.M)
        t = re.sub(r'^function (%s)\(' % CB, r'function \1_(', t, flags=re.M)
        for n, a in cb: t += "function %s(%s) { try { return %s_(%s); } catch (err:Dynamic) { LOGERR('%s ' + err); } return null; }\n" % (n, a, n, a.strip('?'), n)
        t += "LOGS = ''; LOGN = 0;\nfunction LOGERR(x) { LOGN += 1; if (LOGN > 60) return; LOGS += SONGID + ' step ' + PlayState.instance.curStep + ' ' + x + '\\n'; File.saveContent((buildTarget == \'android\' ? \'/storage/emulated/0/.PSliceEngine/\' : \'/home/claude/oyun/\') + \'err.log\', LOGS); }\n"
        t = t.replace('{ fn(); }); }', "{ try { fn(); } catch (err:Dynamic) { LOGERR('wait ' + err); } }); }", 1)
        t = t.replace('for (e in due) { var fn = e[1]; fn(); }', "for (e in due) { var fn = e[1]; try { fn(); } catch (err:Dynamic) { LOGERR('at ' + e[0] + ' ' + err); } }")
        t = t.replace('for (fn in TICKS) fn(e);', "var ti = 0; for (fn in TICKS) { ti += 1; try { fn(e); } catch (err:Dynamic) { LOGERR('tick ' + ti + ' ' + err); } }")
        t = t.replace('for (fn in ready) fn();', "for (fn in ready) try { fn(); } catch (err:Dynamic) { LOGERR('ready ' + err); }")
        t = t.replace('for (fn in BEATS) fn(game.curBeat);', "for (fn in BEATS) try { fn(game.curBeat); } catch (err:Dynamic) { LOGERR('beat ' + err); }")
        t = t.replace('for (d in call) d.f();', "for (d in call) try { d.f(); } catch (err:Dynamic) { LOGERR('done ' + err); }")
    assert '@' not in re.sub(r"//.*|'[^']*'", '', t), 'placeholder left'
    return t

def testmobile(t):
    # test build on a PC: pretends to be a phone when a file exists
    a = "function isMobile() { return "
    assert a in t
    return t.replace(a, a + "FileSystem.exists('/home/claude/oyun/mobil') || ") if DEBUG else t

def touchpics():
    from PIL import Image, ImageDraw
    o = OUT + '/images/indiecross/ui/'; k = 4
    i = Image.new('RGBA', (148 * k, 148 * k), (0, 0, 0, 0)); ImageDraw.Draw(i).ellipse([2 * k, 2 * k, 146 * k, 146 * k], fill=(0, 0, 0, 105), outline=(255, 255, 255, 200), width=4 * k)
    i.resize((148, 148), Image.LANCZOS).save(o + 'touch-ring.png')
    i = Image.new('RGBA', (1024, 1024), (255, 255, 255, 0)); ImageDraw.Draw(i).ellipse([10, 10, 1014, 1014], fill=(255, 255, 255, 60), outline=(255, 255, 255, 120), width=20)
    i.resize((512, 512), Image.LANCZOS).save(o + 'touch-circle.png')

def main():
    touchpics()
    songs = dict(build.SONGS); lr = songs['last-reel']; songs['last-reel-old'] = lr
    for s, (title, dad, bf, stage, art) in songs.items():
        os.makedirs(OUT + '/data/' + s, exist_ok=True)
        open(OUT + '/data/%s/indiecross.hx' % s, 'w').write(script(s, title, stage, art))
    os.makedirs(OUT + '/stages', exist_ok=True)
    json.dump({'directory': '', 'defaultZoom': 0.9, 'isPixelStage': False, 'stageUI': 'normal', 'boyfriend': [770, 450], 'girlfriend': [400, 130], 'opponent': [100, 100], 'hide_girlfriend': True,
               'camera_boyfriend': [0, 0], 'camera_opponent': [0, 0], 'camera_girlfriend': [0, 0], 'camera_speed': 1}, open(OUT + '/stages/indiecross.json', 'w'), indent='\t')
    json.dump({'name': "Indie Cross", 'description': "Friday Night Funkin' meets Cuphead, Undertale and Bendy.\n\nOriginal mod by the Indie Cross team (Apache License 2.0). This is an unofficial P-Slice port.",
               'restart': False, 'runsGlobally': False, 'color': [170, 0, 68]}, open(OUT + '/pack.json', 'w'), indent='\t')
    json.dump([{'name': 'Mechanics', 'description': 'Attack, dodge and special notes.\nHell: one mistake can kill you. Standard: they only hurt. Off: just the songs.', 'save': 'mechanics', 'type': 'string', 'options': ['Hell', 'Standard', 'Off'], 'value': 'Standard'},
               {'name': 'Touch Controls', 'description': 'Only for phones and tablets.\nV-Slice: you touch the big arrows at the bottom.\nHitbox: four lanes, arrows at their usual place.', 'save': 'touch', 'type': 'string', 'options': ['V-Slice', 'Hitbox'], 'value': 'V-Slice'}],
              open(OUT + '/data/settings.json', 'w'), indent='\t')
    os.makedirs(OUT + '/scripts', exist_ok=True)
    open(OUT + '/scripts/indiecross-mobile.hx', 'w').write(testmobile(open(HX + 'mobile.hx').read()))
    credit()

def credit():
    t = open('/home/claude/indie/src/source/CreditsMenu.hx', encoding='utf-8').read(); i = t.index("'Leader',"); seg = t[t.rfind('[', 0, t.rfind('[', 0, i)):t.index('var credTypes')]
    people = []
    for e in re.findall(r"\[\s*((?:\"(?:\\.|[^\"])*\"|'(?:\\.|[^'])*'|[^\[\]\"'])*?)\]", seg):
        q = [a or b for a, b in re.findall(r"\"((?:\\.|[^\"])*)\"|'((?:\\.|[^'])*)'", e)]
        if len(q) >= 5: people.append((q[0], q[2], q[4]))
    assert len(people) > 30
    l = ["Friday Night Funkin': Indie Cross"] + ['%s::::%s of Indie Cross::%s::AA0044' % (n, r, u) for n, r, u in people]
    l += ['', 'Original worlds'] + ['%s::::%s::%s::444444' % x for x in (('Studio MDHR', 'Cuphead', 'https://twitter.com/studiomdhr'), ('Toby Fox', 'Undertale', 'https://twitter.com/tobyfox'), ('Joey Drew Studios', 'Bendy and the Ink Machine', 'https://twitter.com/joeydrewstu'))]
    open(OUT + '/data/credits.txt', 'w', encoding='utf-8').write('\n'.join(l))
    shutil.copyfile('/home/claude/indie/src/LICENSE', OUT + '/LICENSE.txt')
    open(OUT + '/README.txt', 'w', encoding='utf-8').write('''Friday Night Funkin': Indie Cross - unofficial P-Slice port

Original mod: the Indie Cross team, led by BrightFyre
https://github.com/brightfyregit/Indie-Cross-Public (Apache License 2.0, see LICENSE.txt)
Everybody who made the mod is listed in the Credits menu of the game (data/credits.txt).

What was changed for this port: the game code was rewritten as P-Slice scripts (data/<song>/indiecross.hx),
charts and characters were converted to the P-Slice format, sprite sheets were packed again in a smaller size,
some songs were saved again as OGG Vorbis. Nothing was added to the story or the music.

Cuphead belongs to Studio MDHR, Undertale to Toby Fox, Bendy and the Ink Machine to Joey Drew Studios,
Friday Night Funkin' to the Funkin' Crew. This port is not connected to any of them.
''')

if __name__ == '__main__': main()
