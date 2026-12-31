bekle() { for i in $(seq 1 ${2:-60}); do timeout 20 adb logcat -d 2>/dev/null | grep -q "$1" && return; sleep 2; done; echo "TEST BEKLEME BITTI $1"; }
L=1464; R=1552; b() { echo $((165+54*$1)); }
dok() { adb shell uiautomator dump /sdcard/u.xml > /dev/null 2>&1; adb shell cat /sdcard/u.xml | tr '>' '\n'; }
bul() { dok | grep "$1" | grep -o 'bounds="\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]"' | head -1 | tr -c '0-9' ' ' | awk '{print int(($1+$3)/2), int(($2+$4)/2)}'; }
odak() { adb shell dumpsys window | grep mCurrentFocus | grep -q "$1"; }
adb push $HERE/emu-parmak.sh /data/local/tmp/p.sh > /dev/null 2>&1
parmak() { adb shell sh /data/local/tmp/p.sh "$@" 2>&1 | sed 's/^/TEST PARMAK /'; sleep 2; }
F=/data/media/0/Android/data/$PKG/files
bekle 'Opening Attract state'; for i in $(seq 1 12); do tap 800 400 3; timeout 20 adb logcat -d 2>/dev/null | grep -q 'EnteringMainMenu' && break; done; sleep 5
tap 130 40 3; tap 800 395 16; tap 1051 412 45; shot sahne; alive sahne
tap $L $(b 9) 12; shot sahnekayit; tap $R $(b 9) 6; shot cikis; alive son
adb shell ls -la $F/editor 2>&1 | grep fn | sed 's/^/TEST /'
A=$(adb shell ls $F/editor | tr -d '\r' | grep fnfs | head -1); if [ -n "$A" ]; then adb exec-out cat "$F/editor/$A" > /tmp/s.fnfs; mkdir -p /tmp/s; unzip -o -q /tmp/s.fnfs -d /tmp/s; find /tmp/s -type f -exec ls -la {} + | sed 's/^/TEST ZIP /'
for f in $(find /tmp/s -name '*.png' | head -4); do N=$((N+1)); identify $f | sed 's/^/TEST RESIM /'; convert $f -background magenta -flatten -resize 960x432 -quality 75 /tmp/res/$(printf %02d $N)_dosya.jpg; done; fi
