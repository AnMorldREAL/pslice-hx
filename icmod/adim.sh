T0=$(date +%s); gec() { [ $(( $(date +%s) - T0 )) -gt ${1:-900} ]; }
okundu() { gec 1000 && return 1; for i in $(seq 1 25); do adb shell ls $F/cmd.txt > /dev/null 2>&1 || return 0; sleep 1; done; echo "TEST EMIR OKUNMADI $1"; shot okunmadi_$1; return 1; }
hazir() { sleep 2; for i in $(seq 1 14); do cmd "fps=1" 1; okundu "$1" || return 1; adb shell tail -n 1 $F/t.log | grep -q 'step [1-9]' && return 0; sleep 1; done; echo "TEST BASLAMADI $1"; }
bas() { adb shell input swipe $1 $2 $1 $2 ${3:-900} & sleep 0.45; shot $4; wait $!; sleep 0.5; }
bas() { adb shell input swipe $1 $2 $1 $2 ${3:-900} & sleep 0.45; shot $4; wait $!; sleep 0.5; }
tap 1245 655 9; tap 800 300 4; tap 800 300 7
tap 480 85 7; tap 1376 655 18; cmd "practice=true|fps=1" 1; okundu ders
cmd "song=Sansational|diff=2" 1; okundu sans; hazir sans; cmd "bot=false|practice=true|step=60" 4
tap 234 430 0.3 200; shot vur; sleep 1; shot vur2; cmd "fps=1" 1; cmd "step=168" 1.6; for i in 1 2 3 4 5 6 7; do adb shell input swipe 1366 430 1366 430 120; done; shot kac; cmd "fps=1" 1; okundu kac
tap 1378 64 4 180; shot durak; tap 1376 655 4; shot devam
cmd "song=Knockout|diff=2" 1; okundu nak; hazir nak; cmd "bot=false|practice=true|step=300" 6; adb shell input swipe 234 430 234 430 200; shot nvur; sleep 0.5; shot nvur2
cmd "song=Last Reel|diff=2" 1; okundu reel; hazir reel; cmd "bot=false|practice=true|step=300" 5; tap 234 430 0.3 200; shot rvur; tap 1366 430 0.3 200; shot rkac
cmd "song=Bonedoggle|diff=2" 1; okundu bon; hazir bon; cmd "bot=true|step=300" 8; shot bon
cmd "song=Whoopee|diff=2|story=true|list=Whoopee,Sansational" 1; okundu vid; sleep 20; shot vid; tap 1378 64 3 180; shot viddurak; tap 1376 655 4; shot viddevam
tap 1378 64 3 180; tap 234 655 1.5; tap 234 655 1.5; shot vidsec; tap 1376 655 7; shot vidgec; tap 800 300 3; shot vidgec2
cmd "song=Tutorial|diff=1" 1; okundu ders2; hazir ders2; cmd "bot=true|fps=1" 2; shot normal
