T0=$(date +%s); gec() { [ $(( $(date +%s) - T0 )) -gt ${1:-900} ]; }
okundu() { gec 1000 && return 1; for i in $(seq 1 25); do adb shell ls $F/cmd.txt > /dev/null 2>&1 || return 0; sleep 1; done; echo "TEST EMIR OKUNMADI $1"; shot okunmadi_$1; return 1; }
hazir() { sleep 2; for i in $(seq 1 14); do cmd "fps=1" 1; okundu "$1" || return 1; adb shell tail -n 1 $F/t.log | grep -q 'step [1-9]' && return 0; sleep 1; done; echo "TEST BASLAMADI $1"; }
shot baslik; tap 1245 655 9; tap 800 300 4; tap 800 300 7
tap 480 85 7; tap 1376 655 18; cmd "fps=1" 1; okundu ders
cmd "song=Sansational|diff=2" 1; okundu sans; hazir sans; cmd "bot=false|practice=true|step=100" 3; shot sans; for i in 1 2 3; do tap 500 716 0.2 250; shot vur$i; sleep 1; cmd "fps=1" 0.5; done; tap 1100 716 0.1 200; shot kac; mem sans
tap 1384 68 4; shot durak; tap 1376 655 5; shot durak2
cmd "song=Freaky Machine|diff=2" 1; okundu mak; hazir mak; cmd "bot=true|step=700" 9; shot film; sleep 4; shot film2; mem makine; alive makine
cmd "song=Nightmare Run|diff=2" 1; okundu kos; hazir kos; cmd "bot=true|step=405" 9; shot kosu; mem kosu
cmd "song=Despair|diff=2" 1; okundu des; hazir des; cmd "bot=true|step=500" 8; shot des; cmd "step=1350" 9; shot des2; mem despair; alive despair
cmd "song=Bonedoggle|diff=2" 1; okundu bon; hazir bon; cmd "bot=true|step=300" 8; shot bon; mem bon; cmd "fps=1" 1
cmd "song=Whoopee|diff=2|story=true|list=Whoopee,Sansational" 1; okundu vid; sleep 12; tap 1384 68 5; shot viddurak; alive vid; tap 1376 655 6; shot vidgec
adb shell am force-stop $PKG; adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1; sleep 25; tap 1245 655 9; tap 800 300 4; tap 800 300 7; shot anamenu
tap 480 85 7; for i in 1 2 3 4 5 6 7 8 9; do tap 330 705 0.8; done; shot hikaye; key 4 6; tap 480 390 9; shot modlar; tap 480 200 3; shot modlar2; tap 1255 655 5; shot modlar3
