row() { n=$1; [ $n -gt 9 ] && n=9; echo $(( (720-(54+58*n+16))/2+60+58*$2+26 )); }   # listede satırın yeri
tap 640 42; tap 640 $(row 2 0) 4
tap 640 $(row 40 4) 4; shot 1sarki
tap 1097 523; for k in 1 2; do tap 1213 587; done; shot 2ileri
tap 373 310; tap 433 310; tap 613 370; tap 673 430; hold 733 310 733 490 0.6; shot 3notalar
tap 53 549; tap 53 549; shot 4geri; tap 142 549; tap 142 549
tap 98 421; hold 350 290 800 560 0.6; shot 5secim
tap 1097 331; tap 1213 587; tap 1213 331; shot 6yapistir
tap 1097 267; tap 640 $(row 2 0); shot 7cevir
tap 98 421
tap 98 165 1; shot 8zorluk; tap 918 $(( $(row 4 0)-85+26 )) ; tap 918 120; tap 918 150; tap 918 180; tap 918 210
shot 8b
tap 98 485 1.2; shot 9tur
