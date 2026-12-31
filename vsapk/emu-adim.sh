bekle() { for i in $(seq 1 ${2:-60}); do timeout 20 adb logcat -d 2>/dev/null | grep -q "$1" && return; sleep 2; done; echo "TEST BEKLEME BITTI $1"; }
L=1464; R=1552; b() { echo $((165+54*$1)); }
bekle 'Opening Attract state'; sleep 2
tap 800 400 2; tap 800 400 6; shot menu; alive menu
tap 800 35 3; shot editorler; tap 800 195 20; shot chart; alive chart
tap 850 277 15; shot bopeebo
tap 920 300 2; tap 860 380 2; drag 820 260 820 420 900; shot notalar
tap $L $(b 2) 2; shot geri; tap $R $(b 1) 1; tap 860 380 2; shot sagtik
tap 1508 116 2; shot buyuk; tap 1508 116 2; tap 1508 116 2
tap $L $(b 8) 5; shot kaydet; alive kaydet
tap 32 18 2; shot dosyamenu; tap 60 65 6; shot dosyasec; alive dosyasec
adb shell input keyevent KEYCODE_BACK; sleep 3; shot secimsonrasi
tap $R $(b 7) 40; shot test; alive test; sleep 8; shot test2
tap 1550 50 4; shot durdur
