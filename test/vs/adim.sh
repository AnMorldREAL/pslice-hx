row() { n=$1; [ $n -gt 9 ] && n=9; echo $(( (720-(54+58*n+16))/2+60+58*$2+26 )); }   # listede satırın yeri
OK=$(( (720-466)/2+142+248+30 ))
tap 640 42; tap 640 $(row 2 0) 4; 
tap 640 $(row 40 0) 1; tap 211 420; tap 983 $OK 2
tap 1058 98; tap 640 300; tap 580 360; hold 700 300 700 500 0.6; tap 98 293 2; shot c_yenikayit
tap 98 37 18; shot c_freeplay
