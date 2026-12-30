row() { n=$1; [ $n -gt 9 ] && n=9; echo $(( (720-(54+58*n+16))/2+60+58*$2+26 )); }   # listede satırın yeri
OK=$(( (720-466)/2+142+248+30 ))
tap 640 42; tap 640 $(row 2 0) 4; tap 640 $(row 40 4) 4; tap 853 185 1.5; shot c_olaylar; tap 640 $(row 2 0) 1.5; shot c_olayform; tap 1058 98
tap 98 101 1; tap 640 $(row 40 0) 1; tap 211 396; tap 1068 396; tap 983 $OK 1.5; shot c_yok
tap 98 101 1; tap 640 $(row 40 0) 1; tap 211 458; tap 983 $OK 2; tap 795 441 2; shot c_yeni; tap 1058 98; tap 640 300; tap 580 360; tap 98 293 2; shot c_yenikayit
tap 98 357 1; tap 640 $(row 4 2) 9; shot c_yenioyun; xdotool key Return; sleep 2; shot c_durdur; xdotool key Up; sleep 0.5; xdotool key Return; sleep 5; shot c_durdurdon
tap 1213 523; tap 1097 587; tap 98 357 1; tap 640 $(row 4 3) 16; shot c_son
tap 98 37 14; shot c_menu
