shot baslik; key 66 4; key 66 6; shot menu; key 20 1; key 66 8; shot serbest; key 20 1; key 66 16; shot ders
cmd "song=Whoopee|diff=2|story=true|list=Whoopee,Sansational" 14; shot video; alive video; mem video
key 66 2; shot durdur; key 20 1; key 20 1; key 66 4; shot yardim; tap 800 300 3; shot konus; for i in $(seq 1 12); do tap 800 300 0.4; tap 800 300 0.5; done; sleep 6; shot sarki; mem whoopee
cmd "practice=true" 1; cmd "step=26" 0.2; for i in 1 2 3 4 5 6 7 8 9 10 11 12; do adb shell input tap 800 660; done; shot kacis; cmd "fps=1|notes=1" 1
cmd "song=Imminent Demise|diff=2" 14; cmd "bot=true|step=930" 5; shot arafilm; sleep 4; shot arafilm2; cmd "step=1086" 3; shot arafilm3; alive demise
cmd "song=Freaky Machine|diff=2" 14; cmd "bot=true|step=700" 5; shot film; mem machine; alive machine
cmd "song=Nightmare Run|diff=2" 16; cmd "bot=true" 1; cmd "step=405" 4; shot kosu; mem run; cmd "fps=1" 1
cmd "song=Despair|diff=2" 16; cmd "bot=true" 1; cmd "step=1350" 6; shot despair; mem despair; cmd "fps=1" 1; alive despair
