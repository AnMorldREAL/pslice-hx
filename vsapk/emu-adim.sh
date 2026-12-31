bekle() { for i in $(seq 1 ${2:-60}); do timeout 20 adb logcat -d 2>/dev/null | grep -q "$1" && return; sleep 2; done; echo "TEST BEKLEME BITTI $1"; }
L=1464; R=1552; b() { echo $((165+54*$1)); }
dok() { adb shell uiautomator dump /sdcard/u.xml > /dev/null 2>&1; adb shell cat /sdcard/u.xml | tr '>' '\n'; }
bul() { dok | grep "$@" | grep -o 'bounds="\[[0-9]*,[0-9]*\]\[[0-9]*,[0-9]*\]"' | head -1 | tr -c '0-9' ' ' | awk '{print int(($1+$3)/2), int(($2+$4)/2)}'; }
odak() { adb shell dumpsys window | grep mCurrentFocus | grep -q "$1"; }
F=/data/media/0/Android/data/$PKG/files
bekle 'Opening Attract state'; for i in $(seq 1 12); do tap 800 400 3; timeout 20 adb logcat -d 2>/dev/null | grep -q 'EnteringMainMenu' && break; done; sleep 5
tap 130 40 3; tap 800 195 20
tap 850 277 15; tap 860 380 2; tap $L $(b 8) 8
adb pull $F/editor/bopeebo.fnfc /tmp/deneme.fnfc > /dev/null; adb push /tmp/deneme.fnfc /sdcard/Download/deneme.fnfc 2>&1 | tail -1 | sed 's/^/TEST /'
adb shell am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Download/deneme.fnfc > /dev/null 2>&1; sleep 3
adb shell content query --uri content://media/external/file --projection _display_name:mime_type:is_pending:_size:owner_package_name 2>&1 | grep fnfc | sed 's/^/TEST MEDYA /'
tap 32 18 2; tap 60 72 5; tap 800 330 8
M=$(bul 'Show roots'); tap $M 3; D=$(bul 'text="Downloads"'); tap $D 5
dok | grep -i 'fnfc\|item_root\|thumb' | cut -c1-330 | sed 's/^/TEST XML /'
P=$(bul 'text="deneme.fnfc"'); echo "TEST SECICI $P"; [ -n "$P" ] && tap $P 6
if odak documentsui; then echo "TEST DENEME1 OLMADI"; shot d1; set -- $P; tap 200 $(($2-150)) 6; fi
if odak documentsui; then echo "TEST DENEME2 OLMADI"; shot d2; adb shell input swipe $P $P 900; sleep 3; shot d3; S=$(bul -i 'text="\(open\|select\)"'); [ -z "$S" ] && S=$(bul 'action_menu_open\|action_menu_select'); echo "TEST AC $S"; [ -n "$S" ] && tap $S 6; fi
if odak documentsui; then echo "TEST DENEME3 OLMADI"; for i in 1 2 3 4; do odak documentsui && adb shell input keyevent KEYCODE_BACK; sleep 2; done; tap 540 668 3; fi
sleep 14; shot secildi; alive secildi; adb shell ls -la $F/editor 2>&1 | sed 's/^/TEST /'
timeout 60 adb logcat -d | grep -i 'documentsui\|EditorFiles\|Documents \|Documents:\|ActivityTaskManager\|SecurityException' | grep -v 'Matched roots\|chatty' | tail -25 | cut -c1-230 | sed 's/^/TEST GNL /'
tap $R $(b 7) 45; shot test; sleep 5; shot test2
tap 1550 50 5; shot durdur; alive durdur
adb shell input keyevent KEYCODE_BACK; sleep 5; shot geritusu
