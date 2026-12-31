import re, json, os
from atlas import *
CODE = open('/home/claude/indie/src/source/Character.hx', encoding='utf-8').read()
ALIAS = {'bfFUCKINWHATTHEFUCKBITCH': 'bf-reel', 'bfwhoareyou': 'bf-demise', 'bfNightmareBendynew': 'bf-despair', 'angrycuphead': 'cuphead-angry',
         'cupheadNightmare': 'cuphead-nightmare', 'bfSans': 'bf-sans', 'bfsanswaterfall': 'bf-waterfall', 'bfSansNightmare': 'bf-badtime', 'bfnightmareCup': 'bf-gambit',
         'bfChase': 'bf-run', 'bfChaseDark': 'bf-run-dark', 'bendyChase': 'bendy-run', 'bendyChaseDark': 'bendy-run-dark', 'bendyNightmare': 'bendy-nightmare',
         'bendyDA': 'bendy-machine', 'bfda': 'bf-machine', 'bfSammy': 'bf-ritual', 'rainbf': 'bf-rain', 'bfwinter': 'bf-winter', 'bfbattle': 'bf-battle', 'bfchara': 'bf-chara',
         'charabattle': 'chara-battle', 'sansScared': 'sans-phase3', 'sansNightmare': 'sans-nightmare', 'sanswaterfall': 'sans-waterfall', 'sanswinter': 'sans-winter',
         'sansbattle': 'sans-battle', 'devilFull': 'devil', 'bfswag': 'bf-cuphead'}
SKIP = {'dad', 'none'}
ICON = {'sans': 'sans', 'sansScared': 'sans-phase3', 'sansbattle': 'sans', 'sanswaterfall': 'sans', 'sanswinter': 'sans', 'sansNightmare': 'sans-nightmare', 'cuphead': 'cuphead',
        'angrycuphead': 'cuphead-angry', 'cupheadNightmare': 'cuphead-nightmare', 'bendy': 'bendy', 'bendyChase': 'bendy', 'bendyChaseDark': 'bendy', 'bendyNightmare': 'bendy-nightmare',
        'bendyDA': 'bendy-machine', 'sammy': 'sammy', 'papyrus': 'papyrus', 'devilFull': 'devil', 'gose': 'gose', 'saness': 'saness'}
COL = {'bendy': (22, 22, 22), 'bendyChase': (22, 22, 22), 'bendyChaseDark': (22, 22, 22), 'bendyNightmare': (255, 204, 0), 'sansNightmare': (102, 255, 255), 'cuphead': (171, 22, 74),
       'angrycuphead': (171, 22, 74), 'cupheadNightmare': (171, 22, 74), 'papyrus': (171, 22, 74), 'gose': (255, 255, 255)}
BUDGET = {'bf': 7, 'sansNightmare': 13, 'bendyNightmare': 14, 'bendyChase': 9, 'bendyChaseDark': 9, 'bfChase': 6, 'bfChaseDark': 6}

def blocks():
    # yorum içindeki sahte 'saness' bölümlerini at
    code = re.sub(r'/\*.*?\*/', '', CODE, flags=re.S)
    code = re.sub(r'^\s*//.*$', '', code, flags=re.M)
    body = code[code.index('switch (curCharacter)'):code.index("case 'none':")]
    parts = re.split(r"\n\t\t\tcase '([^']+)':", body)
    return {parts[i]: parts[i + 1] for i in range(1, len(parts), 2)}

def build(out):
    table = {}
    for name, b in blocks().items():
        if name in SKIP: continue
        new = 'ic-' + ALIAS.get(name, name)
        m = re.search(r"getSparrowAtlas\('([^']+)', '(\w+)'", b); img, lib = m.group(1), m.group(2)
        anims = {}; order = []
        def add(n, p, fps, loop, idx=()):
            if n not in anims: order.append(n)
            anims[n] = dict(anim=n, name=p, fps=int(fps), loop=loop, indices=list(idx), offsets=[0, 0])
        for l in b.split('\n'):
            l = l.strip()
            q = r"""(?:'((?:[^'\\]|\\.)*)'|"([^"]*)")"""
            m = re.match(r"animation\.addByPrefix\(%s, %s, (\d+)(?:, (true|false))?" % (q, q), l)
            if m: add(m[1] or m[2], m[3] if m[3] is not None else m[4], m[5], m[6] != 'false'); continue
            m = re.match(r"animation\.addByIndices\(%s, %s, \[([\d, ]+)\], \"\", (\d+), (true|false)" % (q, q), l)
            if m: add(m[1] or m[2], m[3] or m[4], m[6], m[7] == 'true', [int(x) for x in m[5].split(',')]); continue
            m = re.match(r"moroAnim\(%s, %s(?:, (true|false))?" % (q, q), l)
            if m: add(m[1] or m[2], (m[3] or m[4]) + ' instance 1', 24, m[5] == 'true'); continue
            m = re.match(r"addOffset\(%s(?:, (-?[\d.]+), (-?[\d.]+))?" % q, l)
            if m:
                n = m[1] or m[2]
                if n in anims: anims[n]['offsets'] = [float(m[3] or 0), float(m[4] or 0)]
        if name == 'bfSansNightmare' and 'dodge' not in anims: add('dodge', 'boyfriend dodge instance 1', 24, False)
        zoom = 1.0; sc = 1.0; hit = False; dx = 0
        m = re.search(r'setZoom\(([\d.]+)\)', b)
        if m: zoom = sc = float(m[1])
        m = re.search(r'scale\.set\(([\d.]+)', b) or re.search(r'scale\.x = ([\d.]+)', b)
        if m: sc = float(m[1])
        m = re.search(r'setGraphicSize\(Std\.int\(frameWidth \* ([\d.]+)', b)
        if m: sc = float(m[1])
        hit = 'updateHitbox();' in b
        if name == 'bfNightmareBendynew': sc = 512 / 243      # setGraphicSize(width) idle karesine göre
        m = re.search(r'\bx -= (\d+)', b)
        if m: dx = -int(m[1])
        src = '%s/images/%s' % (lib, img)
        base = re.sub(r'[^A-Za-z0-9_-]+', '_', img.replace('characters/', '').replace('/', '-'))
        # animasyonlarda kullanılan ilk kareler
        r = atlas(src, out + '/images/characters/indiecross/' + base, [a['name'] for a in anims.values()], budget=BUDGET.get(name, 8))
        f = r['f']; W, H = r['first']; w2, h2 = r['new_first']
        ex = [w2 / 2 * (1 - sc / f) - W / 2 * (1 - sc), h2 / 2 * (1 - sc / f) - H / 2 * (1 - sc)]
        if hit:
            # orijinal: kutu yeniden hesaplanır, başlangıç noktası oynayan ilk karenin ortasıdır
            fr = [x for x in read_xml(SRC + src + '.xml') if x['name'].startswith(anims['idle']['name'])][0]
            W, H = fr.get('frameWidth', fr['width']), fr.get('frameHeight', fr['height'])
            ex = [w2 / 2 * (1 - sc / f) - W / 2 * (1 - sc), h2 / 2 * (1 - sc / f) - H / 2 * (1 - sc)]
        if name == 'charabattle':
            for a, b2 in (('singLEFT', 'singRIGHT'), ('singLEFTmiss', 'singRIGHTmiss')):
                if a in anims and b2 in anims: anims[a]['name'], anims[b2]['name'] = anims[b2]['name'], anims[a]['name']
        lst = []
        for n in order:
            a = anims[n]; n2 = n.replace('idleLeft', 'danceLeft').replace('idleRight', 'danceRight')
            if name == 'bfSammy': n2 = re.sub(r'^(sing\w+?)A$', r'\1', n)
            lst.append(dict(a, anim=n2, offsets=[round(a['offsets'][0] * zoom + ex[0] - dx), round(a['offsets'][1] * zoom + ex[1])]))
        isbf = name.startswith('bf') or name in ('charabattle', 'rainbf')
        icon = ICON.get(name, 'bf' if isbf else 'face')
        j = dict(animations=lst, image='characters/indiecross/' + base, scale=round(sc / f, 6), sing_duration=6, healthicon='indiecross-' + icon,
                 position=[0, 0], camera_position=[0, 0], flip_x='flipX = true' in b, no_antialiasing=False,
                 healthbar_colors=list((8, 191, 212) if isbf else COL.get(name, (37, 75, 120) if name.startswith('sans') else (73, 73, 73))), vocals_file='', _editor_isPlayer=isbf)
        os.makedirs(out + '/characters', exist_ok=True)
        json.dump(j, open(out + '/characters/%s.json' % new, 'w'), indent=1)
        mw = [W * (sc if hit else 1), H * (sc if hit else 1)]
        table[new] = [round(mw[0] / 2 + dx, 1), round(mw[1] / 2, 1), round(ex[0] - dx, 1), round(ex[1], 1), zoom]
        print(new, 'f', f, r['size'], 'tam renk' if not r['q'] else '', os.path.getsize(out + '/images/characters/indiecross/' + base + '.png') // 1024, 'KB', len(lst), 'anim')
    return table
if __name__ == '__main__':
    t = build('/home/claude/icport/mod'); json.dump(t, open('/home/claude/icport/chars.json', 'w'))
