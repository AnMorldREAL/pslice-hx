row() { n=$1; [ $n -gt 9 ] && n=9; echo $(( (720-(54+58*n+16))/2+60+58*$2+26 )); }   # listede satırın yeri
tap 640 42; tap 640 $(row 2 1) 4; tap 640 $(row 40 0) 3
tap 1153 165 1; tap 640 $(row 40 1) 2; shot 1golge
tap 777 676; tap 777 676; shot 2anim; hold 640 300 700 340 0; tap 1153 530; tap 1233 604; shot 3surukle
tap 1153 37 1; shot 4modlar; tap 640 $(row 4 2) 1; hold 640 300 740 250 0; shot 5kamera
tap 112 165 1.2; shot 6ayar; tap 1031 226; tap 1031 226;  tap 1058 98 1; shot 7buyuk
tap 112 229 1.2; shot 8anim; tap 1058 98
tap 112 293 1.2; shot 9ekle; tap 640 $(row 40 0) 1.5; shot 9pozlar; tap 640 $(row 40 2) 2; shot 9yeni
tap 112 357 1.2; shot 9kopya; tap 983 $(( (720-466)/2+142+248+30 )) 1.5; shot 9kopya2
tap 112 421 2; shot 9kaydet; tap 112 37 14; shot 9menu
tap 640 42; tap 640 $(row 2 1) 4; tap 640 $(row 40 7) 4; shot atlas; tap 777 676; tap 777 676; tap 112 293 1.2; tap 640 $(row 40 0) 1.5; shot atlasekle; tap 640 $(row 40 1) 2; shot atlasyeni
