T0=$(date +%s); gec() { [ $(( $(date +%s) - T0 )) -gt ${1:-900} ]; }
okundu() { gec 1000 && return 1; for i in $(seq 1 25); do adb shell ls $F/cmd.txt > /dev/null 2>&1 || return 0; sleep 1; done; echo "TEST EMIR OKUNMADI $1"; shot okunmadi_$1; return 1; }
hazir() { sleep 2; for i in $(seq 1 14); do cmd "fps=1" 1; okundu "$1" || return 1; adb shell tail -n 1 $F/t.log | grep -q 'step [1-9]' && return 0; sleep 1; done; echo "TEST BASLAMADI $1"; }
tap 1245 655 9; tap 800 300 4; tap 800 300 7
tap 480 85 7; tap 1376 655 18; cmd "practice=true|fps=1" 1; okundu ders
tap 1376 64 3 180; shot ders_durak; tap 1376 64 3 500; shot ders_durak2; key 4 3; shot ders_geri
cmd "song=Sansational|diff=2" 1; okundu sans; hazir sans; cmd "bot=true|step=60" 3
tap 1376 64 3 180; shot sans_durak; cmd "fps=1" 2; adb shell ls $F/cmd.txt > /dev/null 2>&1 && { echo TEST DURAKLADI; adb shell rm $F/cmd.txt; } || tap 1376 64 3 600; shot sans_durak2; key 4 3; shot sans_geri; key 66 5; shot sans_devam
adb shell am force-stop $PKG; adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1; sleep 25; tap 1245 655 9; tap 800 300 4; tap 800 300 7
tap 480 390 10; shot modlar; tap 480 200 3; shot modlar2; tap 1255 655 5; shot modlar3
adb shell am force-stop $PKG; adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1; sleep 25; tap 1245 655 9; tap 800 300 4; tap 800 300 7
tap 480 85 7; tap 1376 655 18; cmd "fps=1" 1; okundu ders
cmd "song=Whoopee|diff=2|story=true|list=Whoopee,Sansational" 1; okundu vid; sleep 20; shot vid; tap 1376 64 3 180; shot viddurak; alive vid; tap 1376 655 7; shot vidgec
cmd "song=Freaky Machine|diff=2" 1; okundu mak; hazir mak; cmd "bot=true|step=700" 14; shot film; sleep 5; shot film2; cmd "fps=1" 1
