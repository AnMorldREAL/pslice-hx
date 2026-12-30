#!/bin/bash
# oyunu açar, gerçek fare tıklamalarıyla editörleri dener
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
sudo apt-get install -y -q mesa-vulkan-drivers mesa-utils > /dev/null 2>&1; glxinfo -B | sed 's/^/TEST GLX /' | head -20
for v in LP_NATIVE_VECTOR_WIDTH=128 LP_NATIVE_VECTOR_WIDTH=256 GALLIUM_DRIVER=zink MESA_GL_VERSION_OVERRIDE=2.1 LP_NUM_THREADS=0 GALLIUM_OVERRIDE_CPU_CAPS=sse4.1 LP_PERF=no_tex; do echo "TEST ## $v"; env $v $EXE > /tmp/oyun.log 2>&1 & P=$!; sleep 1; waitfor 'TEST CHART bopeebo' 60; sleep 5; shot ${v//=/_}; convert mods/out.png -format 'TEST ORT %[fx:mean]\n' info:; pkill -9 -f Funkin; sleep 1; done; grep -i 'opengl\|renderer\|shader' /tmp/oyun.log | head -20 | sed 's/^/TEST GL /'
tail -5 /tmp/oyun.log | cut -c1-300 | sed 's/^/TEST SON /'
kill -9 $P; wait $P 2>/dev/null; for f in /tmp/[0-9][0-9]_*.jpg; do echo "=== RESIM $(basename $f)"; base64 -w 200 $f; echo "=== SON"; done
