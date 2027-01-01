T0=$(date +%s); gec() { [ $(( $(date +%s) - T0 )) -gt ${1:-900} ]; }
okundu() { gec 1000 && return 1; for i in $(seq 1 25); do adb shell ls $F/cmd.txt > /dev/null 2>&1 || return 0; sleep 1; done; echo "TEST EMIR OKUNMADI $1"; shot okunmadi_$1; return 1; }
hazir() { sleep 2; for i in $(seq 1 14); do cmd "fps=1" 1; okundu "$1" || return 1; adb shell tail -n 1 $F/t.log | grep -q 'step [1-9]' && return 0; sleep 1; done; echo "TEST BASLAMADI $1"; }
bas() { adb shell input swipe $1 $2 $1 $2 ${3:-900} & sleep 0.45; shot $4; wait $!; sleep 0.5; }
tap 1245 655 9; tap 800 300 4; tap 800 300 7
tap 480 85 7; tap 1376 655 18; cmd "practice=true|fps=1" 1; okundu ders; shot ders
cmd "song=Sansational|diff=2" 1; okundu sans; hazir sans; cmd "bot=false|practice=true|step=60" 4; shot sans
bas 440 600 900 sol; bas 660 600 900 asagi; bas 940 600 900 yukari; bas 1160 600 900 sag; bas 700 250 900 ust
tap 234 430 0.3 200; shot vur; sleep 1; cmd "fps=1|notes=1" 1; cmd "step=168" 2.4; for i in 1 2 3 4 5 6; do adb shell input swipe 1366 430 1366 430 120; done; shot kac; cmd "fps=1" 1; mem sans
tap 1378 64 4 180; shot durak; tap 1376 655 4; shot devam
cmd "song=Knockout|diff=2" 1; okundu nak; hazir nak; cmd "bot=false|practice=true|step=300" 3; adb shell input swipe 234 430 234 430 200; shot nvur; sleep 1; cmd "bot=true|step=372" 5; shot nakavt; cmd "fps=1" 1
cmd "song=Burning In Hell|diff=2" 1; okundu bih; hazir bih; cmd "bot=true|step=395" 6; cmd "bot=false|practice=true" 0.5; bas 440 600 1500 ruh; shot ruh2
cmd "song=Nightmare Run|diff=2" 1; okundu kos; hazir kos; cmd "bot=true|step=405" 12; shot kosu
cmd "song=Whoopee|diff=2|story=true|list=Whoopee,Sansational" 1; okundu vid; sleep 20; tap 1378 64 3 180; shot viddurak; tap 1376 655 7; shot vidgec
cmd "song=Tutorial|diff=1" 1; sleep 12; cmd "bot=true|fps=1" 2; shot normal
