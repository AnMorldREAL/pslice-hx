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

# gerçek V-Slice scriptleri, adları deneme moduna uydurulmuş
import re, glob
R='preload/scripts'
def script(src, renames=()):
    t=open(f'{A}/{R}/{src}.hxc', encoding='utf-8').read()
    for a,b in renames: assert a in t,(src,a); t=t.replace(a,b)
    p=f'{M}/scripts/{src}.hxc'; os.makedirs(os.path.dirname(p), exist_ok=True); open(p,'w').write(t)
for c in ('bf','darnell','nene','pico-playable','gf','pico-pixel','nene-pixel','bf-pixel'):
    if not os.path.exists(f'{A}/{R}/characters/{c}.hxc'): continue
    t=open(f'{A}/{R}/characters/{c}.hxc').read()
    script(f'characters/{c}', [(f"super('{c}')", f"super('v{c}')")] if f"super('{c}')" in t else [(f'super("{c}")', f'super("v{c}")')] if f'super("{c}")' in t else [(f'characterId = "{c}"',f'characterId = "v{c}"')] if f'characterId = "{c}"' in t else [])
for c in ('mainStageErect','phillyStreets','school'): script(f'stages/{c}', [(f"super('{c}')", f"super('v{c}')")])
for f in glob.glob(f'{A}/{R}/stages/props/*.hxc')+glob.glob(f'{A}/{R}/notekinds/*.hxc')+glob.glob(f'{A}/{R}/shaders/*.hxc'):
    script(os.path.relpath(f, f'{A}/{R}')[:-4])
os.makedirs(f'{M}/scripts/modules', exist_ok=True)
open(f'{M}/scripts/modules/Deneme.hxc','w').write("""package funkin.modding.module;
import funkin.modding.module.Module;
import funkin.play.PlayState;
class DenemeModule extends Module
{
	var hits:Int = 0;
	var beats:Int = 0;
	static var shown:Bool = false;
	public function new() { super('deneme', 5); }
	override function onCreate(event:ScriptEvent):Void { super.onCreate(event); trace('TEST module create'); }
	override function onNoteHit(event:HitNoteScriptEvent):Void {
		super.onNoteHit(event);
		hits++;
		if (hits == 3) trace('TEST module hit ' + event.note.noteData.getDirection() + ' ' + event.judgement + ' ' + event.healthChange + ' combo ' + event.comboCount);
	}
	override function onBeatHit(event:SongTimeScriptEvent):Void {
		beats += 1;
		if (event.beat == 4) trace('TEST module beat ' + PlayState.instance.currentStage.getBoyfriend()?.characterId + ' ' + PlayState.instance.currentSong.id + ' ' + PlayState.instance.currentVariation + ' ' + [for (n in ['a', 'b']) n + '!'].join(','));
	}
	override function onSongEvent(event:SongEventScriptEvent):Void {
		if (!shown) trace('TEST module event ' + event.eventData.eventKind + ' ' + event.eventData.getInt('char'));
		shown = true;
	}
	override function onStateChangeEnd(event:StateChangeScriptEvent):Void { trace('TEST module state ' + Type.getClassName(Type.getClass(event.targetState))); }
}
""")
shutil.copytree(f'{A}/shared/images/characters/abot', f'{M}/shared/images/characters/abot', dirs_exist_ok=True)
# V-Slice'ın assets klasörü olduğu gibi
V=os.path.join(os.path.dirname(M),'V-Slice')
for a in os.listdir(f'{A}/preload'): shutil.copytree(f'{A}/preload/{a}', f'{V}/{a}', dirs_exist_ok=True) if os.path.isdir(f'{A}/preload/{a}') else shutil.copy(f'{A}/preload/{a}', V)
for a in ('sserafim','songs/spaghetti','shared/images/characters'):
    shutil.copytree(f'{A}/{a}', f'{V}/{a}', dirs_exist_ok=True)
print('V-Slice', sum(len(x) for _,_,x in os.walk(V)))

os.makedirs(f'{M}/data/songs/vbopeebo/subtitles', exist_ok=True)
open(f'{M}/data/songs/vbopeebo/subtitles/song-lyrics.srt','w').write("1\n00:00:01,000 --> 00:00:20,000\n{i}Deneme altyazi{/i}\nikinci satir\n\n2\n00:00:21,000 --> 00:00:22,000\nson\n")
f=f'{M}/data/songs/vbopeebo/vbopeebo-chart.json'; d=json.load(open(f))
d['events'] += [{'t':3000,'e':'SetHealthIcon','v':{'char':1,'id':'gf','scale':1.4}},{'t':3000,'e':'SetTargetBopSpeed','v':{'target':'girlfriend','rate':4}}]
json.dump(d,open(f,'w'))
