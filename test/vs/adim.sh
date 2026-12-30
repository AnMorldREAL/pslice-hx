row() { n=$1; [ $n -gt 9 ] && n=9; echo $(( (720-(54+58*n+16))/2+60+58*$2+26 )); }   # listede satırın yeri
tap 640 42; tap 640 $(row 2 1) 4; tap 640 $(row 40 0) 3
hold 640 300 700 340 0
tap 112 293 1.2; tap 640 $(row 3 0) 1.5; shot 9pozlar; tap 640 360 2; shot 9yeni
tap 112 421 2; shot 9kaydet
tap 112 357 1.2; shot 9kopya; tap 983 $(( (720-466)/2+142+248+30 )) 1.5; shot 9kopya2
tap 112 421 2; shot 9kaydet2; tap 112 37 14; shot 9menu
tap 640 42; tap 640 $(row 2 1) 4; tap 640 $(row 40 6) 5; shot k7
hold 640 600 640 200 0
tap 112 101 1.5; hold 640 600 640 150 0; hold 640 600 640 150 0; shot kliste; tap 640 $(row 40 3) 6; shot k8; tap 777 676; tap 777 676; shot k9; tap 112 293 1.2; tap 640 $(row 40 0) 1.5; shot atlasekle; tap 640 $(row 40 1) 2; shot atlasyeni
