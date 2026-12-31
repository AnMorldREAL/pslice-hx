bekle() { for i in $(seq 1 ${2:-60}); do timeout 20 adb logcat -d 2>/dev/null | grep -q "$1" && return; sleep 2; done; echo "TEST BEKLEME BITTI $1"; }
L=1464; R=1552; b() { echo $((165+54*$1)); }
bul() { adb shell uiautomator dump /sdcard/u.xml > /dev/null 2>&1; adb shell cat /sdcard/u.xml | tr '>' '\n' | grep "$1" | grep -o 'bounds="\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]"' | head -1 | tr -c '0-9' ' ' | awk '{print int(($1+$3)/2), int(($2+$4)/2)}'; }
F=/sdcard/Android/data/$PKG/files
bekle 'Opening Attract state'; for i in $(seq 1 12); do tap 800 400 3; timeout 20 adb logcat -d 2>/dev/null | grep -q 'EnteringMainMenu' && break; done; sleep 5; shot menu; tap 130 40 3; tap 800 195 20
tap 850 277 15; tap 860 380 2; tap $L $(b 8) 5
adb shell cp $F/editor/bopeebo.fnfc /sdcard/Download/deneme.fnfc; adb shell ls -la $F/editor /sdcard/Download | sed 's/^/TEST /'
adb shell content call --method scan_volume --uri content://media --arg external_primary > /dev/null 2>&1
tap 32 18 2; tap 60 72 5; tap 800 330 8; shot secici
P=$(bul 'deneme.fnfc'); echo "TEST SECICI $P"; [ -n "$P" ] && tap $P 15; shot secildi; alive secildi; adb shell ls -la $F/editor | sed 's/^/TEST /'
tap 338 18 2; shot pencere; tap 350 78 4; shot bilgi
adb shell input swipe 700 150 700 150 50; 
tap $R $(b 7) 40; shot test; sleep 6; shot test2
tap 1550 50 5; shot durdur; alive durdur
adb shell input keyevent KEYCODE_BACK; sleep 3; shot geritusu
