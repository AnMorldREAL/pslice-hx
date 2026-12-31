bekle() { for i in $(seq 1 ${2:-60}); do timeout 20 adb logcat -d 2>/dev/null | grep -q "$1" && return; sleep 2; done; echo "TEST BEKLEME BITTI $1"; }
L=1464; R=1552; b() { echo $((165+54*$1)); }
bul() { adb shell uiautomator dump /sdcard/u.xml > /dev/null 2>&1; adb shell cat /sdcard/u.xml | tr '>' '\n' | grep "$1" | grep -o 'bounds="\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]"' | head -1 | tr -c '0-9' ' ' | awk '{print int(($1+$3)/2), int(($2+$4)/2)}'; }
F=/data/media/0/Android/data/$PKG/files
bekle 'Opening Attract state'; for i in $(seq 1 12); do tap 800 400 3; timeout 20 adb logcat -d 2>/dev/null | grep -q 'EnteringMainMenu' && break; done; sleep 5
tap 130 40 3; tap 800 195 20
tap 850 277 15; tap 860 380 2; tap $L $(b 8) 8
adb shell "ls -la $F/editor; cat $F/editor/bopeebo.fnfc > /sdcard/Download/deneme.fnfc; ls -la /sdcard/Download" 2>&1 | sed 's/^/TEST /'
adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Download/deneme.fnfc > /dev/null 2>&1
tap 32 18 2; tap 60 72 5; tap 800 330 8
P=$(bul 'text="deneme.fnfc"'); if [ -z "$P" ]; then M=$(bul 'Show roots'); echo "TEST KOKLER $M"; tap $M 3; D=$(bul 'text="Downloads"'); echo "TEST INDIRILENLER $D"; tap $D 5; P=$(bul 'text="deneme.fnfc"'); fi
shot secici; echo "TEST SECICI $P"; if [ -n "$P" ]; then tap $P 20; else adb shell input keyevent KEYCODE_BACK; sleep 3; adb shell input keyevent KEYCODE_BACK; sleep 3; tap 540 668 3; fi
shot secildi; alive secildi; adb shell ls -la $F/editor 2>&1 | sed 's/^/TEST /'
tap $R $(b 7) 45; shot test; sleep 5; shot test2
tap 1550 50 5; shot durdur; alive durdur
adb shell input keyevent KEYCODE_BACK; sleep 5; shot geritusu
