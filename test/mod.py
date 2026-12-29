# gerçek V-Slice dosyalarından deneme modu kurar (adlar değiştirilir ki oyunun kendi dosyalarıyla karışmasın)
import json, os, shutil, sys, subprocess
A, M = sys.argv[1], sys.argv[2]
def j(p): return json.loads(open(f'{A}/{p}', encoding='utf-8-sig').read())
def w(p, d):
    os.makedirs(os.path.dirname(f'{M}/{p}') or M, exist_ok=True); json.dump(d, open(f'{M}/{p}', 'w'))
def cp(a, b):
    a=f'{A}/{a}'; b=f'{M}/{b}'
    if not os.path.exists(a): print('yok', a); return
    os.makedirs(os.path.dirname(b), exist_ok=True)
    shutil.copytree(a, b, dirs_exist_ok=True) if os.path.isdir(a) else shutil.copy(a, b)
w('_polymod_meta.json', {'title': 'V-Slice Deneme', 'description': 'test', 'api_version': '0.8.0', 'mod_version': '1.0.0'})
chars = {}
def char(c):
    if not c: return c
    if c in chars: return chars[c]
    n = chars[c] = 'v' + c
    d = j(f'preload/data/characters/{c}.json')
    for x in [d] + d['animations']:
        if x.get('assetPath'):
            lib, p = x['assetPath'].split(':') if ':' in x['assetPath'] else ('preload', x['assetPath'])
            if lib == 'preload' and not os.path.exists(f'{A}/{lib}/images/{p}.png'): lib = 'shared'
            if 'atlas' in d.get('renderType', '') and x.get('renderType') != 'sparrow': cp(f'{lib}/images/{p}', f'shared/images/{p}')
            else:
                for e in ('png', 'xml', 'txt'):
                    if os.path.exists(f'{A}/{lib}/images/{p}.{e}'): cp(f'{lib}/images/{p}.{e}', f'shared/images/{p}.{e}')
    d.setdefault('healthIcon', {'id': c}); w(f'data/characters/{n}.json', d); return n
def stage(s):
    d = j(f'preload/data/stages/{s}.json'); lib = d.get('directory', 'shared')
    for p in d['props']:
        a = p['assetPath'].split(':')[-1]
        for l in (lib, 'shared', 'preload'):
            for e in ('png', 'xml', 'txt'):
                if os.path.exists(f'{A}/{l}/images/{a}.{e}') and not os.path.exists(f'{M}/shared/images/{a}.{e}'): cp(f'{l}/images/{a}.{e}', f'shared/images/{a}.{e}')
    d['directory'] = 'shared'; w(f'data/stages/v{s}.json', d); return 'v' + s
def song(s, stages=True):
    n = 'v' + s
    for f in os.listdir(f'{A}/preload/data/songs/{s}'):
        if not f.endswith('.json'): continue
        d = j(f'preload/data/songs/{s}/{f}')
        if '-metadata' in f:
            c = d['playData']['characters']
            for k in ('player', 'opponent', 'girlfriend'): c[k] = char(c.get(k, ''))
            d['playData']['stage'] = stage(d['playData']['stage']); d['songName'] = 'V' + d['songName']
        w(f'data/songs/{n}/{f.replace(s, n, 1)}', d)
    for f in os.listdir(f'{A}/songs/{s}'):
        if f.endswith('.ogg'): cp(f'songs/{s}/{f}', f'songs/{n}/{f}')
    return n
for s in sys.argv[3:]: song(s)
# karakter ve sahne getirmeyen, oyununkileri kullanan mod şarkısı
for s in ('cocoa',):
    for f in os.listdir(f'{A}/preload/data/songs/{s}'):
        if f.endswith('.json'): cp(f'preload/data/songs/{s}/{f}', f'data/songs/p{s}/p{f}')
    for f in os.listdir(f'{A}/songs/{s}'):
        if f.endswith('.ogg'): cp(f'songs/{s}/{f}', f'songs/p{s}/{f}')
l = j('preload/data/levels/week1.json'); l['songs'] = ['v' + sys.argv[3], 'pcocoa']; l['name'] = 'V DENEME'; w('data/levels/vweek.json', l)
cp('preload/images/storymenu/titles/week1.png', 'images/storymenu/titles/week1.png')
w('scripts/x.hxc', {})
