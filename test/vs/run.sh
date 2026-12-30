#!/bin/bash
# oyunu açar, gerçek fare tıklamalarıyla editörleri dener
cd vsoyun; ROOT=$PWD; D=$ROOT/../depo/test/vs
rm -rf mods; mkdir -p mods; cp -r $D/mod/* mods/; cp -r $D/zz_Test mods/
export DISPLAY=:7 LIBGL_ALWAYS_SOFTWARE=1 ALSOFT_DRIVERS=null SDL_AUDIODRIVER=dummy
Xvfb :7 -screen 0 1280x720x24 +extension GLX +render -noreset > /dev/null 2>&1 & sleep 3
chmod +x Funkin* 2>/dev/null; EXE=$(find . -maxdepth 1 -type f -iname 'funkin*' ! -name '*.*' | head -1); echo "=== GUNLUK"; echo "TEST EXE $EXE"; ls -a
N=0
shot() { N=$((N+1)); import -window root -resize 960x -quality 75 /tmp/$(printf %02d $N)_$1.jpg; }
tap() { xdotool mousemove $1 $2; sleep 0.25; xdotool mousedown 1; sleep 0.12; xdotool mouseup 1; sleep ${3:-0.7}; }
hold() { xdotool mousemove $1 $2; sleep 0.25; xdotool mousedown 1; sleep $5; for k in 1 2 3 4 5 6; do xdotool mousemove $(($1+($3-$1)*k/6)) $(($2+($4-$2)*k/6)); sleep 0.1; done; sleep 0.2; xdotool mouseup 1; sleep 0.7; }
start() { rm -f /tmp/oyun.log; $EXE > /tmp/oyun.log 2>&1 & P=$!; }
waitfor() { for i in $(seq 1 ${2:-90}); do grep -q "$1" /tmp/oyun.log && return 0; kill -0 $P 2>/dev/null || { echo "TEST COKTU ($1 beklerken)"; shot coktu; return 1; }; sleep 1; done; echo "TEST ZAMAN ASIMI $1"; shot asim; }
logs() { grep -v 'loaded:\|Compiling' /tmp/oyun.log | grep -i 'TEST \|error\|exception\|could not\|EditorUI\|TouchCh\|EditorModule\|EditorFiles\|Null \|hscript' | awk '!a[$0]++' | cut -c1-400 | head -${1:-80} | sed 's/^/TEST LOG /'; }
start; waitfor 'TEST CHART bopeebo'; sleep 5
W=$(xdotool search --onlyvisible --name '.*' | tail -1); echo "TEST PENCERE $W"; xwininfo -id $W | grep -i 'depth\|geometry\|class' | sed 's/^/TEST /'
import -window $W -resize 960x /tmp/90_id.jpg; xwd -silent -id $W -out /tmp/w.xwd && convert xwd:/tmp/w.xwd -resize 960x /tmp/91_xwd.jpg; ffmpeg -loglevel error -y -f x11grab -video_size 1280x720 -i :7 -frames:v 1 /tmp/92_grab.jpg
xdotool key F3; sleep 3; find . -name '*.png' -newer /tmp/oyun.log | grep -i screen | head -3; F=$(find . -path '*screenshots*' -name '*.png' | head -1); [ -n "$F" ] && convert "$F" -resize 960x /tmp/93_f3.jpg
kill -9 $P; for v in LIBGL_DRI3_DISABLE=1 SDL_VIDEO_X11_FORCE_EGL=1 SDL_VIDEO_FORCE_EGL=1 LIBGL_ALWAYS_INDIRECT=1 GALLIUM_DRIVER=softpipe; do env $v $EXE > /tmp/oyun.log 2>&1 & P=$!; waitfor 'TEST CHART bopeebo' 60; sleep 4; import -window root -resize 960x /tmp/94_${v%=*}.jpg; kill -9 $P; sleep 1; done
start; waitfor 'TEST CHART bopeebo'; sleep 5
[ -n "$ATLA" ] || . $D/adim.sh
logs
echo "TEST DOSYALAR"; find mods/zz_EditorSaves -type f | xargs -r ls -l | sed 's/^/TEST /'
tail -5 /tmp/oyun.log | cut -c1-300 | sed 's/^/TEST SON /'
kill -9 $P; for f in /tmp/[0-9][0-9]_*.jpg; do echo "=== RESIM $(basename $f)"; base64 -w 200 $f; echo "=== SON"; done
