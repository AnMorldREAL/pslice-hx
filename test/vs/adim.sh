row() { n=$1; [ $n -gt 9 ] && n=9; echo $(( (720-(54+58*n+16))/2+60+58*$2+26 )); }   # listede satırın yeri
tap 640 42; tap 640 $(row 2 0) 4
tap 640 $(row 40 4) 4
tap 1213 587; tap 373 310; tap 433 310; tap 613 370; tap 98 421; hold 350 290 800 560 0.6; shot 1secim; tap 98 421
tap 98 229 1.2; tap 1031 290; tap 1031 290; shot 2ayar; tap 800 354 1; tap 640 162 1; tap 1160 162; shot 2bpmyok
xdotool mousemove 5 5; tap 1058 98; tap 1058 98; shot 2c
tap 98 485 1.2; shot 3tur; tap 640 $(row 9 1) 1
tap 98 293 2; shot 4kaydet
tap 1155 666 3; shot 5calma; tap 1155 666
tap 98 357 1.2; tap 640 $(row 4 2) 1; shot 6yukleme; sleep 14; shot 7oyun; sleep 6; shot 8oyun2
tap 110 38 6; shot 9donus
tap 98 37 1; shot 10cikis; tap 780 530 12; shot 11menu
