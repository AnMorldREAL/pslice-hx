T0=$(date +%s); gec() { [ $(( $(date +%s) - T0 )) -gt ${1:-900} ]; }
okundu() { gec 1000 && return 1; for i in $(seq 1 25); do adb shell ls $F/cmd.txt > /dev/null 2>&1 || return 0; sleep 1; done; echo "TEST EMIR OKUNMADI $1"; shot okunmadi_$1; return 1; }
hazir() { sleep 2; for i in $(seq 1 14); do cmd "fps=1" 1; okundu "$1" || return 1; adb shell tail -n 1 $F/t.log | grep -q 'step [1-9]' && return 0; sleep 1; done; echo "TEST BASLAMADI $1"; }
tap 1245 655 9; tap 800 300 4; tap 800 300 7
tap 480 390 10; tap 1216 640 6; shot ayar; key 22 2; shot ayar2; key 4 4; key 4 7; shot geri
adb shell am force-stop $PKG; adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1; sleep 25; tap 1245 655 9; tap 800 300 4; tap 800 300 7
tap 480 85 7; tap 1376 655 18; cmd "practice=true|fps=1" 1; okundu ders
cmd "song=Sansational|diff=2" 1; okundu sans; hazir sans; cmd "bot=true|step=60" 3
tap 1376 64 4 180; shot sans_durak; tap 1376 655 4; shot sans_devam
cmd "song=Freaky Machine|diff=2" 1; okundu mak; hazir mak; cmd "bot=true|step=655" 16; shot film; tap 1376 64 4 180; shot filmdurak; tap 1376 655 5; shot film2
cmd "song=Despair|diff=2" 1; okundu des; hazir des; cmd "bot=true|step=500" 12; shot des; cmd "step=1350" 12; shot des2; alive des
cmd "song=Nightmare Run|diff=2" 1; okundu kos; hazir kos; cmd "bot=true|step=405" 14; shot kosu; cmd "step=1700" 8; shot kosu2; mem kosu
cmd "song=Burning In Hell|diff=2" 1; okundu bih; hazir bih; cmd "bot=true|step=400" 12; shot bih; cmd "fps=1" 1
