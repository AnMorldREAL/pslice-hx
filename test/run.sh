#!/bin/bash
# oyunu sanal ekranda çalıştırır, istenen anlarda ekran görüntüsünü günlüğe yazar
cd oyun
rm -rf mods; mkdir -p mods/source
python3 ../depo/test/mod.py ../assets mods/vslice-deneme $TEST_SONGS
sed "s/SONGS;/$TEST_LIST;/" ../depo/test/test.hx > mods/source/test.hx
export DISPLAY=:7 LIBGL_ALWAYS_SOFTWARE=1 ALSOFT_DRIVERS=null SDL_AUDIODRIVER=dummy
Xvfb :7 -screen 0 1280x720x24 +extension GLX > /dev/null 2>&1 & sleep 3
chmod +x PSliceEngine 2>/dev/null; rm -f latest.log modsList.txt; (timeout 420 ./PSliceEngine > /tmp/oyun.log 2>&1; echo "TEST exit $?" >> /tmp/oyun.log) &
N=0; for i in $(seq 1 415); do sleep 1
  C=$(cat latest.log 2>/dev/null | grep -c 'SHOT'); while [ $N -lt $C ]; do N=$((N+1)); import -window root /tmp/s$N.png; done
  if [ $((i % 90)) = 20 ] && [ $N = 0 ]; then import -window root /tmp/s_z$i.png; fi
  cat /tmp/oyun.log latest.log 2>/dev/null | grep -q 'TEST END\|TEST exit' && break; done
[ -f /tmp/s1.png ] || import -window root /tmp/s0.png
if ! grep -q "TEST END" latest.log; then sudo gdb -p $(pidof PSliceEngine) -batch -ex "bt 40" 2>/dev/null | grep "^#" | cut -c 1-220 > /tmp/yigin.txt; fi
echo "=== GUNLUK"; cat /tmp/oyun.log latest.log | grep -v 'assets loaded' | cut -c 1-300 | head -1500
ls; ls crash 2>/dev/null; cat crash/* 2>/dev/null | head -60; echo "OLAYDOSYA $(head -c 400 mods/vslice-deneme/data/vbopeebo/events.json)"; echo "=== YIGIN"; cat /tmp/yigin.txt; echo "=== RAPOR"; cat mods/vslice-deneme/_pslice_rapor.txt; echo; find mods/vslice-deneme -name '*.json' | grep -v '/images/\|/data/songs' | head -60; cat mods/vslice-deneme/_pslice_convert.json | head -c 3000; echo
for f in /tmp/s*.png; do convert $f -resize 960x -quality 70 /tmp/o.jpg; echo "=== RESIM $(basename $f)"; base64 -w 200 /tmp/o.jpg; echo "=== SON"; done
