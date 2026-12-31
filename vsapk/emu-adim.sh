bekle() { for i in $(seq 1 ${2:-60}); do timeout 20 adb logcat -d 2>/dev/null | grep -q "$1" && return; sleep 2; done; echo "TEST BEKLEME BITTI $1"; }
L=1464; R=1552; b() { echo $((165+54*$1)); }
dok() { adb shell uiautomator dump /sdcard/u.xml > /dev/null 2>&1; adb shell cat /sdcard/u.xml | tr '>' '\n'; }
bul() { dok | grep "$1" | grep -o 'bounds="\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]"' | head -1 | tr -c '0-9' ' ' | awk '{print int(($1+$3)/2), int(($2+$4)/2)}'; }
odak() { adb shell dumpsys window | grep mCurrentFocus | grep -q "$1"; }
adb push $HERE/emu-parmak.sh /data/local/tmp/p.sh > /dev/null 2>&1
parmak() { adb shell sh /data/local/tmp/p.sh "$@" 2>&1 | sed 's/^/TEST PARMAK /'; sleep 2; }
F=/data/media/0/Android/data/$PKG/files
bekle 'Opening Attract state'; for i in $(seq 1 12); do tap 800 400 3; timeout 20 adb logcat -d 2>/dev/null | grep -q 'EnteringMainMenu' && break; done; sleep 5
tap 130 40 3; tap 800 195 18
tap 850 277 14; tap 860 380 2; tap $L $(b 8) 7
parmak 12 760 560 760 260 860 560 860 260; shot ikiparmak
tap 338 18 3; shot pencere; tap 350 52 5; shot kutu
D=$(adb shell dumpsys input_method | grep -o 'mInputShown=[a-z]*' | head -1); echo "TEST KLAVYE once $D"
tap 1100 140 4; shot yazi; D=$(adb shell dumpsys input_method | grep -o 'mInputShown=[a-z]*' | head -1); echo "TEST KLAVYE sonra $D"
adb shell input keyevent KEYCODE_BACK; sleep 2; shot yazi2
tap $R $(b 8) 4; tap 864 417 9; shot anamenu; alive cikis
tap 130 40 3; tap 800 295 16; shot anim; alive anim
tap $R $(b 1) 3; shot anim2; tap $L $(b 6) 4; shot anim3; tap $R $(b 7) 10; shot animcikis; alive animcikis
tap 130 40 3; tap 800 395 16; shot sahne; alive sahne
tap 800 400 3; tap $R $(b 4) 2; tap $R $(b 4) 2; shot sahne2; tap $R $(b 9) 6; shot sahnecikis; alive son
