#!/bin/bash
# her durum için oyunu ayrı ayrı açar; biri çökerse diğerleri etkilenmez
cd oyun; rm -rf mods crash logs; mkdir -p mods/source
python3 ../depo/test/mod.py ../assets mods/vslice-deneme $TEST_SONGS
M=mods/vslice-deneme; D=$(find ./assets -type d -name darnellBlazin | head -1); echo "ESKI $D"; mkdir -p $M/images/characters $M/characters; cp -r "$D" $M/images/characters/eskiatlas
python3 - "$M" <<'P'
import json,sys
m=sys.argv[1]; p=m+'/images/characters/eskiatlas/Animation.json'
d=json.loads(open(p,encoding='utf-8-sig').read())
an=d.get('AN') or d.get('ANIMATION'); tl=an.get('TL') or an['TIMELINE']
lab=[]
for l in (tl.get('L') or tl['LAYERS']):
    for f in (l.get('FR') or l['Frames']):
        n=f.get('N') or f.get('name')
        if n: lab.append(n)
syms=[s.get('SN') or s.get('SYMBOL_name') for s in ((d.get('SD') or d.get('SYMBOL_DICTIONARY') or {}).get('S') or [])]
print('ETIKET',lab[:20],'SEMBOL',syms[:10])
pick=lab[0] if lab else syms[0]
for n,new in (('eski',False),('yeni',True)):
    json.dump({'animations':[{'anim':a,'name':pick,'fps':24,'loop':True,'indices':[],'offsets':[0,0]} for a in ('idle','singLEFT','singDOWN','singUP','singRIGHT')],'image':'characters/eskiatlas','scale':1,'sing_duration':6,'healthicon':'dad','position':[0,0],'camera_position':[0,0],'flip_x':False,'no_antialiasing':False,'healthbar_colors':[200,0,0],'new_atlas':new},open(f'{m}/characters/{n}.json','w'))
P
mkdir -p $M/shaders $M/data/vbopeebo
printf '#pragma header\nuniform float iTime;\nvoid main() { vec2 uv = openfl_TextureCoordv; uv.x += sin(uv.y * 25.0 + iTime * 4.0) * 0.03; gl_FragColor = flixel_texture2D(bitmap, uv); }' > $M/shaders/dalga.frag
printf 'function onSongStart()\n initLuaShader("dalga")\n setSpriteShader("boyfriend", "dalga")\nend\nfunction onUpdate()\n if curStep > 0 then setShaderFloat("boyfriend", "iTime", os.clock()) end\nend\n' > $M/data/vbopeebo/script.lua
export DISPLAY=:7 LIBGL_ALWAYS_SOFTWARE=1 ALSOFT_DRIVERS=null SDL_AUDIODRIVER=dummy
Xvfb :7 -screen 0 1280x720x24 +extension GLX > /dev/null 2>&1 & sleep 3
mkdir -p test_shaders; cp -r ../depo/test/eski ../depo/test/yeni test_shaders/; chmod +x PSliceEngine; echo "=== GUNLUK"; I=0
while IFS='|' read -r sh fix h s b c; do I=$((I+1))
  sed "s/SCENARIO;/{id: $I, sh: '$sh', h: $h, s: $s, b: $b, c: $c};/" ../depo/test/isik.hx > mods/source/test.hx
  rm -rf crash latest.log modsList.txt; echo "TEST ##### $I shader=$sh fix=$fix"; rm -f mods/source/ShaderFix.hx; [ $fix = 1 ] && cp ../depo/test/ShaderFix.hx mods/source/
  ./PSliceEngine > /tmp/oyun.log 2>&1 & P=$!
  R=zaman; for i in $(seq 1 ${LIMIT:-100}); do sleep 1
    grep -q SHOT latest.log 2>/dev/null && [ ! -f /tmp/s$I.png ] && import -window root /tmp/s$I.png
    grep -q SHOT2 latest.log 2>/dev/null && [ ! -f /tmp/s${I}b.png ] && import -window root /tmp/s${I}b.png
    grep -q 'TEST END' latest.log 2>/dev/null && { R=tamam; break; }
    { ls crash/* > /dev/null 2>&1 || grep -q CrashState latest.log 2>/dev/null; } && { R=COKTU; sleep 2; break; }
    kill -0 $P 2>/dev/null || { R=COKTU; break; }; done
  [ -f /tmp/s$I.png ] || import -window root /tmp/s$I.png
  echo "TEST SONUC $I $R ${i}s"; cat /tmp/oyun.log latest.log 2>/dev/null | grep 'TEST\|HATA\|rror\|Null\|xception' | grep -v 'assets loaded\|TEST module create' | awk '!a[$0]++' | cut -c 1-300 | head -25
  [ $R = tamam ] || { cat crash/* 2>/dev/null | head -30 | sed 's/^/TEST CRASH /'; tail -4 /tmp/oyun.log | sed 's/^/TEST SONLOG /' | cut -c 1-200; }
  kill -9 $P 2>/dev/null; wait $P 2>/dev/null
done < ../depo/test/isik.txt
python3 - <<'P'
import subprocess,glob
for i in range(1,20):
    try:
        for q in (f'/tmp/s{i}.png',f'/tmp/s{i}b.png'): subprocess.run(['convert',q,'-fill','black','-draw','rectangle 0,0 260,90',q])
        r=subprocess.run(['compare','-metric','AE','-fuzz','4%',f'/tmp/s{i}.png',f'/tmp/s{i}b.png',f'/tmp/d{i}.png'],capture_output=True,text=True)
        r2=subprocess.run(['compare','-metric','PAE',f'/tmp/s{i}.png',f'/tmp/s{i}b.png','null:'],capture_output=True,text=True)
        if 'unable' not in r.stderr: print('TEST FARK',i,'%4ten fazla farkli piksel',r.stderr,'en buyuk',r2.stderr)
    except Exception as e: print('TEST FARK',i,e)
P
for f in $(ls -v /tmp/s*.png); do convert $f -resize 960x -quality 70 /tmp/o.jpg; echo "=== RESIM $(basename $f)"; base64 -w 200 /tmp/o.jpg; echo "=== SON"; done
