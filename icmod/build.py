import json, os, shutil, sys, re, math
from atlas import *
import atlas as A, chars
OUT = '/home/claude/icport/mod'; S = SRC
IMG = OUT + '/images/indiecross/'
def put(src, dst):
    os.makedirs(os.path.dirname(OUT + '/' + dst), exist_ok=True); shutil.copyfile(S + src, OUT + '/' + dst)
def dump(o, p):
    os.makedirs(os.path.dirname(OUT + '/' + p), exist_ok=True); json.dump(o, open(OUT + '/' + p, 'w'), ensure_ascii=False, indent='\t' if p.count('data/') == 0 else None)

# ------------------------------------------------ şarkılar
TYPES = {1: 'IC Blue Bone', 2: 'IC Orange Bone', 3: 'IC Ink', 4: 'IC Death Ink', 5: 'IC Parry', 8: 'IC Nightmare', 9: 'IC Tunnel Ink', 10: 'IC Black Ink', 11: 'IC Blue Bounce', 12: 'IC Orange Bounce', 13: 'IC Fire'}
#        klasör: (görünen ad, rakip, oyuncu, sahne, bpm yazısı, sanatçı)
SONGS = {
 'snake-eyes': ('Snake Eyes', 'cuphead', 'bf-cuphead', 'field', 'Mike Geno'),
 'technicolor-tussle': ('Technicolor Tussle', 'cuphead', 'bf-cuphead', 'field', 'BLVKAROT'),
 'knockout': ('Knockout', 'cuphead-angry', 'bf-rain', 'field', 'Orenji Music'),
 'whoopee': ('Whoopee', 'sans', 'bf-sans', 'hall', 'YingYang48 & Saster'),
 'sansational': ('Sansational', 'sans', 'bf-sans', 'hall', 'Tenzubushi'),
 'burning-in-hell': ('Burning In Hell', 'sans-phase3', 'bf-chara', 'hall', 'TheInnuendo & Saster'),
 'final-stretch': ('Final Stretch', 'sans', 'bf-sans', 'hall', 'Saru'),
 'imminent-demise': ('Imminent Demise', 'bendy', 'bf-bendo', 'factory', 'Saru & CDMusic'),
 'terrible-sin': ('Terrible Sin', 'bendy', 'bf-demise', 'factory', 'CDMusic & Rozebud'),
 'last-reel': ('Last Reel', 'bendy', 'bf-reel', 'factory', 'Joan Atlas'),
 'nightmare-run': ('Nightmare Run', 'bendy-run', 'bf-run', 'factory', 'Orenji Music & Rozebud'),
 'satanic-funkin': ('Satanic Funkin', 'devil', 'bf-cuphead', 'devilhall', 'TheInnuendo'),
 'bad-to-the-bone': ('Bad To The Bone', 'papyrus', 'bf-winter', 'papyrus', 'Yamahearted'),
 'bonedoggle': ('Bonedoggle', 'papyrus', 'bf-winter', 'papyrus', 'Saster'),
 'ritual': ('Ritual', 'sammy', 'bf-ritual', 'factory', 'BBPanzu & Brandxns'),
 'freaky-machine': ('Freaky Machine', 'bendy-machine', 'bf-machine', 'machine', 'DAGames & Saster'),
 'devils-gambit': ('Devils Gambit', 'cuphead-nightmare', 'bf-gambit', 'devilhall', 'Saru & TheInnuend0'),
 'bad-time': ('Bad Time', 'sans-nightmare', 'bf-badtime', 'hall', 'Tenzubushi'),
 'despair': ('Despair', 'bendy-nightmare', 'bf-despair', 'factory', 'CDMusic, Joan Atlas & Rozebud'),
 'gose': ('Gose', 'gose', 'bf-cuphead', 'gose', 'CrystalSlime'),
 'gose-classic': ('Gose Classic', 'gose', 'bf-cuphead', 'gose', 'CrystalSlime'),
 'saness': ('Saness', 'saness', 'bf-cuphead', 'void', 'CrystalSlime')}
HIDDEN = ('gose', 'gose-classic', 'saness')
DEATH = {'field': None, 'devilhall': None}

def charts():
    for s, (title, dad, bf, stage, art) in SONGS.items():
        base = S + ('hiddenContent' if s in HIDDEN else 'preload') + '/data/' + s
        diffs = {}
        for d in ('easy', 'normal', 'hard'):
            f = '%s/%s%s.json' % (base, s, '' if d == 'normal' else '-' + d)
            if os.path.exists(f): diffs[d] = json.JSONDecoder().raw_decode(open(f, encoding='utf-8-sig').read())[0]['song']
        # hikâye modunda her zorlukta açılması gerekenler (asıl oyunda da hep zor chart açılır)
        if s in ('final-stretch', 'nightmare-run'): diffs['easy'] = diffs['normal'] = diffs['hard']
        for d, o in diffs.items():
            jump = 12 if s == 'bonedoggle' else 8
            secs = []; n = 0; last = 0
            for x in o['notes']:
                must = bool(x.get('mustHitSection')); arr = []
                for nt in x['sectionNotes']:
                    v = int(nt[1]); t = v // jump; m = v % jump
                    p3 = m > 7; hit = must if m <= 3 else (not must); hit = hit and not p3
                    row = [round(max(0, nt[0]), 3), v % 4 + (0 if hit else 4), round(max(0, nt[2] or 0), 3)]
                    ty = 'IC Sans' if p3 else TYPES.get(t, '')
                    if ty: row.append(ty)
                    arr.append(row); n += 1; last = max(last, nt[0])
                sec = dict(sectionNotes=arr, sectionBeats=4, mustHitSection=must)
                if x.get('altAnim'): sec['altAnim'] = True
                if x.get('focusCamOnPlayer3'): sec['icPlayer3'] = True
                if x.get('changeBPM'): sec['changeBPM'] = True; sec['bpm'] = x['bpm']
                secs.append(sec)
            while secs and not secs[-1]['sectionNotes'] and len(secs) > last / (240000 / o['bpm']) + 12: secs.pop()
            old = s == 'last-reel' and d == 'easy'
            song = dict(song='Last Reel Old' if old else title, notes=secs, events=[], bpm=o['bpm'], needsVoices=True, speed=o['speed'], offset=0,
                        player1='ic-' + bf, player2='ic-' + dad, gfVersion='gf', stage='indiecross', format='psych_v1', disableNoteRGB=True,
                        arrowSkin='indiecross/notes/' + ('cup' if stage in ('field', 'devilhall') else 'normal'), artist=art, charter='Indie Cross Team')
            dump(song, 'data/%s/%s%s.json' % (s, s, '' if d == 'normal' else '-' + d))
        a = S + ('hiddenContent' if s in HIDDEN else '') + '/songs/' + s
        for k in ('Inst', 'Voices'):
            put(os.path.relpath(a, S) + '/%s.ogg' % k, 'songs/%s/%s.ogg' % (s, k))
            if s == 'last-reel': put('songs/%s/%s-easy.ogg' % (s, k), 'songs/last-reel-old/%s.ogg' % k)

# ------------------------------------------------ haftalar
def week(name, songs, story, title, diffs='', hide_story=False, hide_free=False, bg='indiecross'):
    c = {'cuphead': [171, 22, 74], 'sans': [37, 75, 120], 'bendy': [140, 105, 20], 'devil': [150, 20, 40], 'gose': [150, 150, 150], 'papyrus': [171, 22, 74], 'sammy': [120, 90, 20]}
    def ic(s):
        i = chars.ICON.get({v: k for k, v in chars.ALIAS.items()}.get(SONGS[s][1], SONGS[s][1]), 'bf')
        if s == 'bonedoggle': i = 'papyrusandsans'
        return 'indiecross-' + i, next((v for k, v in c.items() if k in i), [90, 90, 90])
    dump(dict(songs=[[SONGS[s][0], *ic(s)] for s in songs], weekCharacters=['', '', ''], weekBackground=bg, weekBefore='tutorial', storyName=story, weekName=title, startUnlocked=True,
              hiddenUntilUnlocked=False, hideStoryMode=hide_story, hideFreeplay=hide_free, difficulties=diffs), 'weeks/%s.json' % name)
def weeks():
    d = 'Easy, Normal, Hard'
    week('ic1-cuphead', ['snake-eyes', 'technicolor-tussle', 'knockout'], 'Inkwell Isle', 'Indie Cross: Cuphead', d, bg='ic-cuphead')
    week('ic2-sans', ['whoopee', 'sansational', 'final-stretch'], 'Judgement Hall', 'Indie Cross: Sans', d, bg='ic-sans')
    week('ic2-sans-genocide', ['burning-in-hell'], '', 'Indie Cross: Sans', d, hide_story=True, bg='ic-sans')
    week('ic3-bendy', ['imminent-demise', 'terrible-sin', 'last-reel', 'nightmare-run'], 'Joey Drew Studios', 'Indie Cross: Bendy', d, bg='ic-bendy')
    week('ic4-bonus', ['satanic-funkin', 'bad-to-the-bone', 'bonedoggle', 'ritual', 'freaky-machine'], '', 'Indie Cross: Bonus', d, hide_story=True)
    week('ic5-nightmare', ['devils-gambit', 'bad-time', 'despair'], '', 'Indie Cross: Nightmare', 'Hard', hide_story=True)
    week('ic6-secret', ['gose', 'gose-classic', 'saness'], '', 'Indie Cross: Secret', 'Hard', hide_story=True)
    open(OUT + '/weeks/weekList.txt', 'w').write('\n'.join(['ic1-cuphead', 'ic2-sans', 'ic2-sans-genocide', 'ic3-bendy', 'ic4-bonus', 'ic5-nightmare', 'ic6-secret']))

# ------------------------------------------------ efekt resimleri: anahtar -> (kaynak, animasyon başları ya da None, MP bütçesi)
AT = {
 'cup/static': ('cup/images/CUpheqdshid', None, 4), 'cup/grain': ('cup/images/Grainshit', None, 2), 'cup/thing': ('cup/images/the_thing2.0', None, 3), 'cup/wallop': ('cup/images/ready_wallop', None, 6),
 'cup/rain1': ('cup/images/angry/NewRAINLayer01', None, 3), 'cup/rain2': ('cup/images/angry/NewRainLayer02', None, 3), 'cup/knock': ('cup/images/knock', None, 2),
 'cup/hadoken': ('cup/images/bull/Cuphead Hadoken', None, 6), 'cup/roundabout': ('cup/images/bull/Roundabout', None, 2), 'cup/chaser': ('cup/images/bull/GreenShit', None, 2),
 'cup/shoot': ('cup/images/bull/Cupheadshoot', None, 4), 'cup/nmattack': ('cup/images/bull/NMcupheadAttacks', None, 6), 'cup/nmbullet': ('cup/images/bull/NMcupheadBull', None, 4),
 'cup/nmlight': ('cup/images/NMClight', None, 3), 'cup/card': ('cup/images/Cardcrap', None, 2), 'cup/ghost': ('cup/images/BF_Ghost', None, 2), 'cup/running': ('cup/images/NewCupheadrunAnim', None, 2),
 'cup/mugman': ('shared/images/characters/Mugman Fucking dies', None, 5), 'cup/sign': ('shared/images/mozo', None, 2), 'cup/sign-down': ('shared/images/gay', None, 2),
 'cup/imp': ('shared/images/bonusSongs/That Annoying Bitch', None, 5), 'cup/devil-intro': ('shared/images/characters/Devil_Intro', None, 10),
 'sans/nightmare-bg': ('sans/images/Nightmare Sans Stage', None, 14), 'sans/dodge': ('sans/images/DodgeMechs', None, 6), 'sans/dodge-chara': ('sans/images/Cardodge', None, 6),
 'sans/bones': ('sans/images/Sans_Shit_NM', None, 6), 'sans/blaster': ('sans/images/Gaster_blasterss', None, 8), 'sans/textbox': ('sans/images/Sans_Text_box', None, 4), 'sans/soul': ('sans/images/Soul_ded', None, 2),
 'bendy/hallway': ('bendy/images/run/Fuck_the_hallway', None, 12), 'bendy/trans': ('bendy/images/dark/Trans', None, 4), 'bendy/fire': ('bendy/images/Fyre', None, 5),
 'bendy/musicbox': ('bendy/images/first/MusicBox', None, 2), 'bendy/light': ('bendy/images/first/Light(Add-Blend)', None, 3), 'bendy/sammybg': ('bendy/images/third/SammyBg', None, 2),
 'bendy/gang': ('bendy/images/third/Butchergang_Bg', None, 3), 'bendy/inkrain': ('bendy/images/third/InkRain', None, 4), 'bendy/jack': ('bendy/images/third/JzBoy', None, 2),
 'bendy/piper': ('bendy/images/third/Piper', None, 6), 'bendy/striker': ('bendy/images/third/Striker', None, 6), 'bendy/piper-nm': ('bendy/images/third/PiperDespair', None, 6), 'bendy/striker-nm': ('bendy/images/third/StrikerDespair', None, 6),
 'bendy/scare-piper': ('bendy/images/jumpscares/PiperJumpscare', None, 5), 'bendy/scare-fisher': ('bendy/images/jumpscares/DontmindmeImmajustwalkby', None, 5), 'bendy/candles': ('bendy/images/Candles', None, 3),
 'bendy/cutouts': ('bendy/images/Cutouts/BendyCutouts', None, 6), 'bendy/ded': ('bendy/images/Ded', None, 3), 'bendy/axe': ('shared/images/characters/SammyRemastered', ['Axe attack instance 1'], 5),
 'bendy/fisher': ('shared/images/bonusSongs/Fisher', None, 6), 'bendy/nmscare': ('shared/images/bonusSongs/NightmareJumpscares03', None, 6), 'bendy/tvstatic': ('shared/images/bonusSongs/static', None, 2),
 'ui/actions': ('shared/images/Notmobilegameanymore', None, 2), 'gose/bg': ('hiddenContent/images/BG', None, 8),
 'icons/new': ('preload/images/NewIcons', None, 2), 'icons/ui': ('preload/images/UI_assets', None, 2), 'icons/sansnm': ('preload/images/UISansIcon_assets', None, 2), 'icons/papyrus': ('preload/images/Pee', None, 2),
 'icons/bros': ('preload/images/UTbros', None, 2), 'icons/devil': ('preload/images/NewDevilIcon', None, 2), 'icons/sammy': ('preload/images/SammyIcon', None, 2), 'icons/gose': ('hiddenContent/images/goose_icons', None, 1),
 'icons/saness': ('hiddenContent/images/FuckBoi', None, 1),
}
SI = {
 'cup/bg0': 'cup/images/BG-00', 'cup/bg1': 'cup/images/BG-01', 'cup/bg2': 'cup/images/Foreground', 'cup/rbg0': 'cup/images/angry/CH-RN-00', 'cup/rbg1': 'cup/images/angry/CH-RN-01', 'cup/rbg2': 'cup/images/angry/CH-RN-02',
 'cup/nmbg': 'cup/images/nightmarecupbg', 'cup/devilbg': 'shared/images/bonusSongs/devil', 'cup/cardempty': 'cup/images/cardempty', 'cup/cardfull': 'cup/images/cardfull', 'cup/death': 'cup/images/death',
 'cup/death1': 'cup/images/cuphead_death', 'cup/death2': 'cup/images/cuphead_death2', 'cup/death3': 'cup/images/devil_death',
 'sans/hall': 'sans/images/hall', 'sans/halldark': 'sans/images/halldark', 'sans/waterfall': 'sans/images/Waterfall', 'sans/battle': 'sans/images/battleUI/battle', 'sans/battlebg': 'sans/images/battleUI/bg',
 'sans/heart': 'sans/images/heart', 'sans/gameover': 'sans/images/gameover', 'sans/papyrusbg': 'shared/images/bonusSongs/Papyrus_BG',
 'bendy/far': 'bendy/images/BACKBACKgROUND', 'bendy/wall': 'bendy/images/BackgroundwhereDEEZNUTSfitINYOmOUTH', 'bendy/mid': 'bendy/images/MidGrounUTS', 'bendy/chain': 'bendy/images/ChainUTS', 'bendy/pipes': 'bendy/images/NUTS',
 'bendy/front': 'bendy/images/ForegroundEEZNUTS', 'bendy/ritualbg': 'bendy/images/SammyS', 'bendy/inkydepths': 'bendy/images/inky depths', 'bendy/nmfront': 'bendy/images/nightmareBendy_foreground', 'bendy/room': 'bendy/images/first/BG01',
 'bendy/cardboard': 'bendy/images/first/Boi', 'bendy/pillar': 'bendy/images/first/Pillar', 'bendy/postdemise': 'bendy/images/postdemise', 'bendy/ink1': 'bendy/images/Damage01', 'bendy/ink2': 'bendy/images/Damage02', 'bendy/ink3': 'bendy/images/Damage03',
 'bendy/ink4': 'bendy/images/Damage04', 'bendy/inkscroll': 'bendy/images/third/Ink_shit', 'bendy/ready': 'bendy/images/ready', 'bendy/set': 'bendy/images/set', 'bendy/go': 'bendy/images/go',
 'bendy/title1': 'bendy/images/introductionsong1', 'bendy/title2': 'bendy/images/introductionsong2', 'bendy/title3': 'bendy/images/introductionsong3', 'bendy/title4': 'bendy/images/introductionsong4',
 'bendy/title5': 'bendy/images/introductionbonus2', 'bendy/title6': 'bendy/images/introductionbonus', 'bendy/title7': 'bendy/images/introductiondespair',
 'bendy/stairs': 'bendy/images/stairs/stairs', 'bendy/stairs-bg': 'bendy/images/stairs/scrollingBG', 'bendy/stairs-l': 'bendy/images/stairs/chainleft', 'bendy/stairs-r': 'bendy/images/stairs/chainright', 'bendy/stairs-shade': 'bendy/images/stairs/gradient',
 'bendy/br0': 'bendy/images/gay/C_00', 'bendy/br1': 'bendy/images/gay/C_01', 'bendy/br2': 'bendy/images/gay/C_02', 'bendy/br3': 'bendy/images/gay/C_03', 'bendy/br4': 'bendy/images/gay/C_04', 'bendy/br5': 'bendy/images/gay/C_05',
 'bendy/br6': 'bendy/images/gay/C_06_BLEND_MODE_ADD', 'bendy/br7': 'bendy/images/gay/C_07', 'bendy/dust0': 'bendy/images/gay/Particlestuff0', 'bendy/dust1': 'bendy/images/gay/Particlestuff1', 'bendy/dust2': 'bendy/images/gay/Particlestuff2',
 'bendy/machine': 'shared/images/bonusSongs/dabg', 'bendy/curtain1': 'shared/images/bonusSongs/Curtain1', 'bendy/curtain2': 'shared/images/bonusSongs/Curtain2',
 'ui/bar-bendy': 'preload/images/healthbar/bendyhealthbar', 'ui/bar-cup': 'preload/images/healthbar/cuphealthbar', 'ui/bar-sans1': 'preload/images/healthbar/sanshealthbar1', 'ui/bar-sans2': 'preload/images/healthbar/sanshealthbar2',
 'ui/bar-sans3': 'preload/images/healthbar/sanshealthbar3', 'ui/musicbar': 'preload/images/musicBar', 'ui/fight': 'shared/images/undertaleActions1', 'ui/dodge': 'shared/images/undertaleActions2',
 'ui/help-cup1': 'preload/images/instructions/Cuphead', 'ui/help-cup2': 'preload/images/instructions/Cuphead2', 'ui/help-sans': 'preload/images/instructions/Sans', 'ui/help-bendy2': 'preload/images/instructions/Bendy-Phase2',
 'ui/help-bendy3': 'preload/images/instructions/Bendy-Phase3', 'ui/help-bendy4': 'preload/images/instructions/Bendy-Phase4', 'ui/bendyicon': 'preload/images/BendyIcon',
}
def effects():
    sc = {}; info = {}
    for k, (src, pre, bud) in AT.items():
        r = atlas(src, IMG + k, pre, budget=bud); info[k] = r
        sc[k] = r['f']; print(k, r['f'], r['size'], '' if r['q'] else 'tam renk', os.path.getsize(IMG + k + '.png') // 1024, 'KB')
    for k, src in SI.items():
        r = single(src, IMG + k); sc[k] = r['f']; info[k] = r
        if r['f'] < 1 or not r['q']: print(k, round(r['f'], 3), (r['w'], r['h']), '' if r['q'] else 'tam renk', os.path.getsize(IMG + k + '.png') // 1024, 'KB')
    json.dump({k: round(v, 5) for k, v in sc.items() if v < 1}, open('scales.json', 'w'), indent=0)

# ------------------------------------------------ notalar
def notes():
    DIR = {'left': 'purple', 'down': 'blue', 'up': 'green', 'right': 'red'}
    def strum(n):
        n = re.sub(r' instance 1', '', n)
        m = re.match(r'(purple|blue|green|red) (alone|hold|tail)(\d+)$', n)
        if m: return '%s%s%s' % (m[1], {'alone': '', 'hold': ' hold piece', 'tail': ' hold end'}[m[2]], m[3])
        return n
    for k, src in (('normal', 'NOTE_assets'), ('cup', 'NOTE_cup'), ('nightmare', 'NOTE_NMassets'), ('run', 'NOTE_nmrunassets')):
        r = atlas('notes/images/' + src, IMG + 'notes/' + k, rename=strum, factor=1.0); print('nota', k, r['size'])
    # tek renkli özel notalar: baş + uzatma (uzatması olmayanlar normal notanınkini kullanmaz, görünmez olur)
    def special(names, hold=None, tail=None):
        inv = {v: i for i, v in enumerate(names)}
        cols = ['purple', 'blue', 'green', 'red']
        def fn(n):
            m = re.match(r'(.*?)(\d{4})$', n); b, num = m[1], m[2]
            return b, num
        return names, cols, fn
    SP = {'bone-blue': ('NOTE_bones', ['leftB alone', 'downB alone', 'upB alone', 'rightB alone'], 'leftB hold', 'leftB tail'),
          'bone-orange': ('NOTE_bones', ['leftO alone', 'downO alone', 'upO alone', 'rightO alone'], 'leftO hold', 'leftO tail'),
          'ink': ('NOTE_sin', ['0 alone', '002ae alone', '001Ink note alone', '003Bruue alone'], None, None),
          'death': ('NOTE_sin', ['EER alone', 'CE alone', 'DEATH NOTE alone', 'Bruh alone'], None, None),
          'parry': ('NOTE_parry', ['LEf alone', 'OO alone', 'Pink note alone', 'EF alone'], None, None),
          'tunnel': ('NOTE_sin_notes', ['D-Left', 'D-Down', 'D-Up', 'D-Right'], None, None),
          'tunnel-down': ('NOTE_sin_notes_downscroll', ['downscrollleft', 'downscrolldown', 'downscrollup', 'downscrollright'], None, None),
          'blackink': ('NOTE_ink_notes2', ['left', 'down', 'up', 'right'], None, None),
          'bounce-blue': ('NOTE_bounce', ['Left instance 1 alone', 'Down instance 1 alone', 'Up instance 1 alone', 'Right instance 1 alone'], None, None),
          'bounce-orange': ('NOTE_bounce', ['Left Orng instance 1 alone', 'Down Orenji instance 1 alone', 'Up Orang instance 1 alone', 'Right Orng instance 1 alone'], None, None),
          'fire': ('NOTE_fire', ['Left alone', 'Down alone', 'Up alone', 'Right alone'], None, None),
          'fire-down': ('NOTE_fire', ['DownScroll-Left alone', 'DownScroll-Down alone', 'DownScroll-Up alone', 'DownScroll-Right alone'], None, None)}
    cols = ['purple', 'blue', 'green', 'red']
    for k, (src, names, hold, tail) in SP.items():
        f = read_xml(S + 'notes/images/' + src + '.xml'); lines = []
        by = lambda p: [x for x in f if re.fullmatch(re.escape(p) + r'\d*', x['name'])]
        tmp = []
        for i, n in enumerate(names):
            fr = by(n); assert fr, (k, n)
            for q, x in enumerate(fr): tmp.append(dict(x, name='%s%04d' % (cols[i], q)))
            for p, nm in ((hold, 'hold piece'), (tail, 'hold end')):
                fr2 = by(p) if p else fr[:1]
                tmp.append(dict(fr2[0], name='%s %s0000' % (cols[i], nm)))
        x = '/tmp/_n.xml'
        open(x, 'w').write('<TextureAtlas>' + ''.join('<SubTexture %s/>' % ' '.join('%s="%s"' % kv for kv in d.items()) for d in tmp) + '</TextureAtlas>')
        r = atlas('notes/images/' + src, IMG + 'notes/' + k, xml=x, factor=1.0, budget=3); print('nota', k, r['size'], r['f'])
        NF[k] = r['f']
    # sıçrama efektleri
    for k, (src, pre) in {'splash-src': ('AllnoteSplashes', ['PurpC', 'BlueC', 'GreenC', 'RedC']), 'fx': ('AllnoteSplashes', ['CyanC', 'OrangeC']), 'fx-ink': ('sinSplashes', None), 'fx-parry': ('Parry_assets', None),
                          'fx-bounce': ('NOTE_bounce', ['NoteSplash']), 'fx-fire': ('NOTE_fire', ['oUCH'])}.items():
        r = atlas('notes/images/' + src, IMG + 'notes/' + k, pre, budget=4); NF[k] = r['f']
    for e in ('png', 'xml'): os.replace(IMG + 'notes/splash-src.' + e, IMG + 'notes/splash.' + e)
    t = open(IMG + 'notes/splash.xml').read().replace('splash-src', 'splash'); open(IMG + 'notes/splash.xml', 'w').write(t)
NF = {}

# ------------------------------------------------ ikonlar
def icons():
    from PIL import ImageDraw
    IC = {'sans': ('UI_assets', 'sans normal', 'sans lose'), 'sans-phase3': ('UI_assets', 'sans scared normal', 'sans scared lose'), 'bendy': ('NewIcons', 'Bendo instance 1', None), 'sammy': ('SammyIcon', 'black dude instance 1', None),
          'cuphead': ('NewIcons', 'C-Normal instance 1', 'C-lose instance 1'), 'cuphead-angry': ('NewIcons', 'C-Pissed instance 1', 'C-Dead instance 1'), 'cuphead-nightmare': ('NewIcons', 'C-Nightmare instance 1', None),
          'bendy-nightmare': ('UI_assets', 'nightmare bendy normal', None), 'sans-nightmare': ('UISansIcon_assets', 'normal', 'loss'), 'papyrus': ('Pee', 'Hehe boii instance 1', 'oh shit instance 1'),
          'papyrusandsans': ('UTbros', 'Bros instance 1', "Fuck sans we're losing instance 1"), 'devil': ('NewDevilIcon', 'Dev instance 1', 'Devilmad instance 1'),
          'gose': ('../../hiddenContent/images/goose_icons', 'gose', 'goose pissed'), 'saness': ('../../hiddenContent/images/FuckBoi', 'hehe funne sans instance 1', 'Bro wut instance 1')}
    os.makedirs(OUT + '/images/icons', exist_ok=True)
    def fit(c):
        bb = c.getchannel('A').getbbox(); c = c.crop(bb); m = 146; f = min(m / c.size[0], m / c.size[1], 1.35); c = premul_resize(c, (round(c.size[0] * f), round(c.size[1] * f)))
        o = Image.new('RGBA', (150, 150)); o.paste(c, ((150 - c.size[0]) // 2, (150 - c.size[1]) // 2)); return o
    for k, (src, a, b) in IC.items():
        im = Image.open(S + 'preload/images/' + src + '.png').convert('RGBA'); f = read_xml(S + 'preload/images/' + src + '.xml')
        def get(p):
            c = [x for x in f if re.fullmatch(re.escape(p) + r'\d*', x['name'])]; assert c, (k, p, sorted({x['name'] for x in f})[:9]); x = c[0]
            return fit(im.crop((int(x['x']), int(x['y']), int(x['x'] + x['width']), int(x['y'] + x['height']))))
        o = Image.new('RGBA', (300, 150)); o.paste(get(a), (0, 0)); o.paste(get(b or a), (150, 0)); o.save(OUT + '/images/icons/icon-indiecross-%s.png' % k)
    g = Image.open(S + 'preload/images/iconGrid.png').convert('RGBA'); g.crop((0, 0, 300, 150)).save(OUT + '/images/icons/icon-indiecross-bf.png')
    b = fit(Image.open(S + 'preload/images/BendyIcon.png').convert('RGBA')); o = Image.new('RGBA', (300, 150)); o.paste(b, (0, 0)); o.paste(b, (150, 0)); o.save(OUT + '/images/icons/icon-indiecross-bendy-machine.png')

# ------------------------------------------------ menü resimleri
def menus():
    from PIL import ImageDraw, ImageFont, ImageFilter
    os.makedirs(OUT + '/images/storymenu', exist_ok=True); os.makedirs(OUT + '/images/menubackgrounds', exist_ok=True)
    for f, t, font, col, size in (('ic1-cuphead', 'CUPHEAD', 'memphis.otf', (232, 60, 104), 92), ('ic2-sans', 'SANS', 'comic-sans-ut-font-rus-eng.ttf', (120, 214, 255), 84), ('ic3-bendy', 'BENDY', 'DK Black Bamboo.ttf', (255, 200, 60), 100)):
        fo = ImageFont.truetype(S + 'fonts/' + font, size); bb = fo.getbbox(t, stroke_width=7); w, h = bb[2] - bb[0] + 20, bb[3] - bb[1] + 20
        o = Image.new('RGBA', (w, h)); d = ImageDraw.Draw(o); d.text((10 - bb[0], 10 - bb[1]), t, font=fo, fill=col, stroke_width=7, stroke_fill=(0, 0, 0)); o.save(OUT + '/images/storymenu/%s.png' % f)
    def bg(name, *layers):
        o = Image.new('RGB', (1280, 386))
        for l, z, y in layers:
            im = Image.open(S + l).convert('RGBA'); k = 1280 / im.size[0] * z; im = im.resize((round(im.size[0] * k), round(im.size[1] * k)), Image.LANCZOS); o.paste(im, ((1280 - im.size[0]) // 2, round(-im.size[1] * y)), im)
        save(o, OUT + '/images/menubackgrounds/menu_%s.png' % name)
    bg('ic-cuphead', ('cup/images/BG-00.png', 1, .2), ('cup/images/BG-01.png', 1, .2), ('cup/images/Foreground.png', 1.1, .3)); bg('ic-sans', ('sans/images/hall.png', 1, .15)); bg('ic-bendy', ('bendy/images/postdemise.png', 1.2, .35)); bg('indiecross', ('preload/images/story mode/BG.png', 1, .3))

# ------------------------------------------------ sesler, videolar, yazı tipleri
def slim():
    # songs above 250 kbit/s (three of them were plain WAV data) -> Vorbis 160 kbit/s, same length
    import subprocess, glob
    for p in sorted(glob.glob(OUT + '/songs/*/*.ogg')):
        r = subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=bit_rate', '-of', 'csv=p=0', p], capture_output=True, text=True).stdout.strip()
        if int(r) < 250000: continue
        subprocess.check_call(['ffmpeg', '-v', 'error', '-y', '-i', p, '-vn', '-c:a', 'libvorbis', '-q:a', '5', p + '.ogg']); print(p[len(OUT):], r, os.path.getsize(p) // 1024, '->', os.path.getsize(p + '.ogg') // 1024); os.replace(p + '.ogg', p)

def silent(p):
    # these two run while the song plays
    import subprocess; subprocess.check_call(['ffmpeg', '-v', 'error', '-y', '-i', p, '-c', 'copy', '-an', p + '.mp4']); os.replace(p + '.mp4', p)

def media():
    P = 'indiecross/'
    for lib in ('cup', 'sans', 'bendy'):
        for r, _, fs in os.walk(S + lib + '/sounds'):
            for f in fs:
                if f.endswith('.ogg') and f not in ('parry_old.ogg', 'rimshot.ogg'): put(os.path.relpath(os.path.join(r, f), S), 'sounds/' + P + lib + '/' + os.path.relpath(os.path.join(r, f), S + lib + '/sounds').replace(' ', '-'))
        for f in os.listdir(S + lib + '/music'): put(lib + '/music/' + f, 'music/' + P + lib + '-' + f.replace('fuck you', 'laugh').replace(' ', '-'))
    for f in ('Lights_Turn_On', 'sammyAxeGround', 'sammyAxeThrow', 'scare_bendy'): put('shared/sounds/%s.ogg' % f, 'sounds/' + P + f + '.ogg')
    for f in ('GameOverSans', 'GameOverSansEnd', 'gameOver', 'gameOverEnd'): put('shared/music/%s.ogg' % f, 'music/' + P + f + '.ogg')
    for i in ('intro3', 'intro2', 'intro1'): put('sans/sounds/countdown.ogg', 'sounds/%s-icsans.ogg' % i)
    put('sans/sounds/countdown finish.ogg', 'sounds/introGo-icsans.ogg')
    for f in ('fnf_loss_sfx',): put('shared/sounds/%s.ogg' % f, 'sounds/' + P + f + '.ogg')
    bs = [f for f in os.listdir(S + 'preload/sounds')]; print('sesler', bs[:40])
    if os.path.exists(S + 'preload/sounds/burnSound.ogg'): put('preload/sounds/burnSound.ogg', 'sounds/' + P + 'burnSound.ogg')
    for v in ('cuphead/1', 'cuphead/2', 'cuphead/3', 'cuphead/4', 'sans/1', 'sans/2', 'sans/3', 'sans/3b', 'sans/4', 'sans/4b', 'bendy/1', 'bendy/1.5', 'bendy/2', 'bendy/3', 'bendy/4', 'bendy/4ez', 'bendy/5', 'bendy/bgscene'):
        put('videos/%s.mp4' % v, 'videos/indiecross-%s.mp4' % v.replace('/', '-').replace('.', '_'))
        if v in ('bendy/1.5', 'bendy/bgscene'): silent(OUT + '/videos/indiecross-%s.mp4' % v.replace('/', '-').replace('.', '_'))
    for a, b in (('Bronx.otf', 'ic-bronx.otf'), ('memphis.otf', 'ic-memphis.otf'), ('comic-sans-ut-font-rus-eng.ttf', 'ic-comic.ttf'), ('DK Black Bamboo.ttf', 'ic-bendy.ttf'), ('undertale-hud-font.ttf', 'ic-ut.ttf')): put('fonts/' + a, 'fonts/' + b)

if __name__ == '__main__':
    todo = sys.argv[1:] or ['chars', 'charts', 'weeks', 'effects', 'notes', 'icons', 'menus', 'media', 'slim']
    os.makedirs(OUT, exist_ok=True)
    if 'chars' in todo: json.dump(chars.build(OUT), open('chars.json', 'w'))
    for t in todo:
        if t != 'chars': globals()[t]()
        if t == 'notes': json.dump(NF, open('notescale.json', 'w'))
