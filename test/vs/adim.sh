row() { n=$1; [ $n -gt 9 ] && n=9; echo $(( (720-(54+58*n+16))/2+60+58*$2+26 )); }   # listede satırın yeri
tap 640 42; tap 640 $(row 2 0) 4
tap 640 $(row 40 4) 4; tap 433 310
tap 98 357 1.2; tap 640 $(row 4 2) 1; sleep 10; shot 9oyun
tap 110 38 6; shot 9donus
tap 98 293 2; tap 98 37 14; shot menu; tap 640 42; tap 640 $(row 2 1) 4; shot karakterler
tap 640 $(row 40 2) 3; shot k1
