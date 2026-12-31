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
adb pull $F/editor/bopeebo.fnfc /tmp/deneme.fnfc > /dev/null; adb push /tmp/deneme.fnfc /sdcard/Download/deneme.fnfc > /dev/null 2>&1
adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Download/deneme.fnfc > /dev/null 2>&1; sleep 2
tap 32 18 2; tap 60 72 5; tap 800 330 7
tap 63 98 3; D=$(bul 'text="Downloads"'); tap $D 5; P=$(bul 'text="deneme.fnfc"'); echo "TEST SECICI $P"
parmak 1 $P $P; sleep 4
if odak documentsui; then echo "TEST PARMAK SECMEDI"; adb shell input keyevent KEYCODE_TAB; for i in 1 2 3 4 5 6; do adb shell input keyevent KEYCODE_DPAD_DOWN; done; adb shell input keyevent KEYCODE_ENTER; sleep 5; fi
if odak documentsui; then echo "TEST TUS DA SECMEDI"; shot secilemedi; for i in 1 2 3 4; do odak documentsui && adb shell input keyevent KEYCODE_BACK; sleep 2; done; tap 540 668 3; fi
sleep 12; shot secildi; alive secildi; adb shell ls -la $F/editor 2>&1 | grep fnfc | sed 's/^/TEST /'
parmak 12 760 560 760 260 860 560 860 260; shot ikiparmak
parmak 10 760 360 560 360 860 360 1060 360; shot buyut; tap 1508 116 1; tap 1508 116 2; shot buyut2
tap $R $(b 7) 22; shot test; adb shell input keyevent KEYCODE_BACK; sleep 4; shot durdur
tap 654 403 14; shot geridondu; alive geri
tap $R $(b 8) 6; shot cikis; alive cikis
