row() { n=$1; [ $n -gt 9 ] && n=9; echo $(( (720-(54+58*n+16))/2+60+58*$2+26 )); }   # listede satırın yeri
tap 640 42; tap 640 $(row 2 0) 4
tap 640 $(row 40 4) 4
tap 1213 587; tap 373 310; tap 433 310; tap 613 370
tap 98 229 1.2; tap 1031 290; tap 1031 290; tap 800 354 1; tap 590 356; shot 1klavye; tap 983 486 1; tap 936 608; shot 2sayfa; tap 936 608; tap 640 418 1; shot 3bpm; tap 640 $(row 2 1) 1; shot 3bpmform; tap 1058 98; tap 1058 98
shot 4bos
tap 98 485 1.2; shot 5tur; tap 640 $(row 9 1) 1; tap 733 430
tap 98 293 2; shot 6kaydet
tap 1155 666 3; shot 7calma; tap 1155 666
tap 98 357 1.2; tap 640 $(row 4 2) 1; shot 8yukleme; sleep 14; shot 9oyun; sleep 6; shot 9oyun2
tap 110 38 6; shot 9donus
tap 98 37 1; shot 9xcikis; tap 780 530 12; shot 9ymenu
