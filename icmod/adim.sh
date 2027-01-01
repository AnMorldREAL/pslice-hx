T0=$(date +%s); gec() { [ $(( $(date +%s) - T0 )) -gt ${1:-900} ]; }
okundu() { gec 1000 && return 1; for i in $(seq 1 25); do adb shell ls $F/cmd.txt > /dev/null 2>&1 || return 0; sleep 1; done; echo "TEST EMIR OKUNMADI $1"; shot okunmadi_$1; return 1; }
hazir() { sleep 2; for i in $(seq 1 14); do cmd "fps=1" 1; okundu "$1" || return 1; adb shell tail -n 1 $F/t.log | grep -q 'step [1-9]' && return 0; sleep 1; done; echo "TEST BASLAMADI $1"; }
bas() { adb shell input swipe $1 $2 $1 $2 ${3:-900} & sleep 0.45; shot $4; wait $!; sleep 0.5; }
bas() { adb shell input swipe $1 $2 $1 $2 ${3:-900} & sleep 0.45; shot $4; wait $!; sleep 0.5; }
tap 1245 655 9; tap 800 300 4; tap 800 300 7
tap 480 85 7; tap 1376 655 18; cmd "practice=true|fps=1" 1; okundu ders
cmd "song=Whoopee|diff=2|story=true|list=Whoopee,Sansational" 1; okundu vid; sleep 20; tap 1378 64 3 180; shot viddurak; tap 1376 655 4; shot viddevam
tap 1378 64 3 180; shot viddurak2; tap 220 655 1.5; tap 220 655 1.5; shot vidsec; tap 1376 655 7; shot vidgec; tap 800 300 3; shot vidgec2; tap 800 300 1; tap 800 300 1; shot vidgec3
cmd "song=Sansational|diff=2" 1; okundu sans; hazir sans; cmd "bot=true|step=60" 4; for i in 1 2 3; do tap 1378 64 3 180; shot durak$i; tap 1376 655 4; shot devam$i; done
cmd "song=Despair|diff=2" 1; okundu des; hazir des; cmd "bot=true|step=1350" 8; cmd "bot=false|practice=true" 0.5; tap 234 430 0.3 200; shot desvur; tap 1366 430 0.3 200; shot deskac
cmd "fps=1" 1
