L=48; R=136; b() { echo $((165+54*$1)); }   # soldaki tuşların yeri
tap 640 35; tap 640 195 9
tap 690 277 6
tap 760 300; tap 700 380; tap $L $(b 2); shot geri1; tap $R $(b 2); shot ileri1
tap $L $(b 0); tap 760 380; shot ctrlsec; tap $L $(b 0); tap $L $(b 3); hold $R $(b 6) $R $(b 6) 0.1; tap $R $(b 3); shot yapistir; tap $R $(b 4); shot sil
tap $R $(b 0); tap $R $(b 1); hold 700 340 700 340 0.4; shot shiftsag; tap $R $(b 0); tap 1100 400
tap 32 18 1.5; shot dosya; tap 1000 600
tap 340 18 1.5; shot pencere; tap 1000 600
tap $L $(b 8) 3; shot kaydet
tap $R $(b 8) 3; shot cikis; 
