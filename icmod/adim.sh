var() { adb shell pidof $PKG > /dev/null; }
okundu() { for i in $(seq 1 20); do adb shell ls $F/cmd.txt > /dev/null 2>&1 || return 0; sleep 1; done; echo "TEST EMIR OKUNMADI $1"; }
shot baslik; tap 1245 655 9; tap 800 300 4; tap 800 300 7; shot menu
sarkida() { cmd "fps=1" 3; ! adb shell ls $F/cmd.txt > /dev/null 2>&1; }
tap 480 85 7; shot hikaye; tap 1376 655 16; shot ders
sarkida || { tap 800 560 16; shot dersb; }
sarkida || { key 20 1; key 66 7; shot hikaye2; key 66 16; shot ders2; }
sarkida || { key 66 16; shot ders3; }
sarkida || { key 4 5; shot geri; tap 480 230 6; shot serbest; key 66 14; tap 1376 655 14; shot ders4; }
sarkida && echo TEST SARKIDA || echo TEST SARKI ACILMADI
cmd "song=Whoopee|diff=2|story=true|list=Whoopee,Sansational" 1; okundu 1; sleep 14; shot video; mem video; alive video
tap 1500 60 2; shot durdur; key 111 2; shot durdur2; sleep 25; shot videoson; sleep 10; shot yardim; tap 800 300 3; shot konus; for i in $(seq 1 14); do tap 800 300 0.4; tap 800 300 0.5; done; sleep 6; shot sarki; mem whoopee
cmd "practice=true" 1; cmd "step=26" 0.2; for i in 1 2 3 4 5 6 7 8 9 10 11 12; do adb shell input tap 800 660; done; shot kacis; cmd "fps=1|notes=1" 1
cmd "song=Knockout|diff=2" 1; okundu 2; sleep 14; shot nakavt; cmd "bot=true|step=100" 7; shot nakavt2; cmd "bot=false|practice=true|health=2|step=300" 2; adb shell input tap 400 660; sleep 0.4; shot vurus; cmd "fps=1" 1; mem nakavt
cmd "song=Imminent Demise|diff=2" 1; okundu 3; sleep 14; cmd "bot=true|step=930" 5; shot arafilm; sleep 4; shot arafilm2; cmd "step=1086" 3; shot arafilm3; alive demise
cmd "song=Freaky Machine|diff=2" 1; okundu 4; sleep 14; cmd "bot=true|step=700" 5; shot film; mem machine; alive machine
cmd "song=Nightmare Run|diff=2" 1; okundu 5; sleep 16; cmd "bot=true" 1; cmd "step=405" 4; shot kosu; mem run; cmd "fps=1" 1
cmd "song=Despair|diff=2" 1; okundu 6; sleep 16; cmd "bot=true" 1; cmd "step=1350" 6; shot despair; mem despair; cmd "fps=1" 1; alive despair
