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
klavye() { echo "TEST KLAVYE $1 $(adb shell dumpsys input_method | grep -o 'mInputShown=[a-z]*' | head -1)"; }
tap 338 18 3; tap 350 78 5; tap 1100 250 3; shot kutu; klavye once
for y in 440 465 490; do tap 330 $y 4; klavye y$y; adb shell dumpsys input_method | grep -q 'mInputShown=true' && break; done; shot yazi
adb shell input text "abc"; sleep 2; shot yazildi; adb shell input keyevent KEYCODE_BACK; sleep 3; klavye geri; shot yazi2; alive yazi
tap 1100 250 2; tap $R $(b 8) 4; tap 864 417 9; shot anamenu
tap 130 40 3; tap 800 295 35; tap $R $(b 6) 5; shot anim; tap $R $(b 1) 3; for i in 1 2 3 4 5 6; do tap $L $(b 2) 1; done; shot anim2; tap 150 170 4; shot animliste; tap 700 600 2; tap $R $(b 7) 10; shot animcikis; alive animcikis
tap 130 40 3; tap 800 395 16; tap 1051 219 14; shot sahne; alive sahne
tap 800 400 3; tap $R $(b 4) 2; tap $R $(b 4) 2; shot sahne2; tap $R $(b 9) 6; shot sahnecikis; alive son
