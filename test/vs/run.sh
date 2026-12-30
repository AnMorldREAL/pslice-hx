#!/bin/bash
# oyunu açar, gerçek fare tıklamalarıyla editörleri dener
if [ -z "$KUTU" ]; then
  docker run --rm -e KUTU=1 -v $PWD:/w -w /w debian:trixie bash -c 'apt-get update -q >/dev/null; DEBIAN_FRONTEND=noninteractive apt-get install -y -q xvfb xdotool imagemagick libgl1 libgl1-mesa-dri libglx-mesa0 libegl1 libasound2 libpulse0 libx11-6 libxi6 libxext6 libxinerama1 libxrandr2 libxcursor1 libxss1 libxtst6 libxkbcommon0 libwayland-client0 libwayland-cursor0 libwayland-egl1 libdecor-0-0 libvlc5 libudev1 procps mesa-utils libatomic1 libgtk-3-0 > /tmp/a.log 2>&1 || tail -5 /tmp/a.log; bash depo/test/vs/run.sh'; exit; fi
cd vsoyun; ROOT=$PWD; D=$ROOT/../depo/test/vs
rm -rf mods; mkdir -p mods; cp -r $D/mod/* mods/; cp -r $D/zz_Test mods/
export DISPLAY=:7 LIBGL_ALWAYS_SOFTWARE=1 ALSOFT_DRIVERS=null SDL_AUDIODRIVER=dummy
Xvfb :7 -screen 0 1280x720x24 +extension GLX  > /dev/null 2>&1 & sleep 3
chmod +x Funkin* 2>/dev/null; EXE=$(find . -maxdepth 1 -type f -iname 'funkin*' ! -name '*.*' | head -1); echo "=== GUNLUK"; echo "TEST EXE $EXE"; ls -a
N=0
shot() { N=$((N+1)); rm -f mods/out.png mods/tamam; touch mods/cek; for i in $(seq 1 40); do [ -f mods/tamam ] && break; sleep 0.2; done; convert mods/out.png -alpha off -resize 960x -quality 75 /tmp/$(printf %02d $N)_$1.jpg 2>/dev/null || echo "TEST RESIM YOK $1"; }
tap() { xdotool mousemove $1 $2; sleep 0.25; xdotool mousedown 1; sleep 0.12; xdotool mouseup 1; sleep ${3:-0.7}; }
hold() { xdotool mousemove $1 $2; sleep 0.25; xdotool mousedown 1; sleep $5; for k in 1 2 3 4 5 6; do xdotool mousemove $(($1+($3-$1)*k/6)) $(($2+($4-$2)*k/6)); sleep 0.1; done; sleep 0.2; xdotool mouseup 1; sleep 0.7; }
start() { rm -f /tmp/oyun.log; $EXE > /tmp/oyun.log 2>&1 & P=$!; }
waitfor() { for i in $(seq 1 ${2:-90}); do grep -q "$1" /tmp/oyun.log && return 0; kill -0 $P 2>/dev/null || { echo "TEST COKTU ($1 beklerken)"; shot coktu; return 1; }; sleep 1; done; echo "TEST ZAMAN ASIMI $1"; shot asim; }
logs() { grep -v 'loaded:\|Compiling' /tmp/oyun.log | grep -i 'TEST \|error\|exception\|could not\|EditorUI\|TouchCh\|EditorModule\|EditorFiles\|Null \|hscript' | awk '!a[$0]++' | cut -c1-400 | head -${1:-80} | sed 's/^/TEST LOG /'; }
glxinfo -B | grep 'Device\|Version:' | sed 's/^/TEST GLX /'; ldd $EXE | grep 'not found' | sed 's/^/TEST EKSIK /'
start; waitfor 'TEST CHART bopeebo'; sleep 5
[ -n "$ATLA" ] || . $D/adim.sh
logs
echo "TEST DOSYALAR"; find mods/zz_EditorSaves -type f | xargs -r ls -l | sed 's/^/TEST /'
tail -5 /tmp/oyun.log | cut -c1-300 | sed 's/^/TEST SON /'
kill -9 $P; wait $P 2>/dev/null; for f in /tmp/[0-9][0-9]_*.jpg; do echo "=== RESIM $(basename $f)"; base64 -w 200 $f; echo "=== SON"; done
