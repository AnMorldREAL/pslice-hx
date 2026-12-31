L=48; R=136; b() { echo $((165+54*$1)); }   # soldaki tuşların yeri
tap 640 35; tap 640 195 9
tap 690 277 6
tap 760 300; tap 700 380; hold 660 260 660 420 0.2
tap $R $(b 1); shot sagtik; tap 700 380 1.2; shot sagtikmenu; tap 1100 400
tap $L $(b 2); tap $L $(b 2); shot geri; tap $R $(b 2); shot ileri
hold $R $(b 5) $R $(b 5) 1; tap $L $(b 6); shot kaydir
tap $L $(b 7) 3; shot cal; tap $L $(b 7)
tap 700 300; tap $R 116; shot buyuk; tap 640 300; shot buyuknota; tap $R 116; shot buyuk2; tap $R 116; shot normal
tap 32 50 1.5; shot dosya; tap 1000 600
tap $R $(b 7) 14; shot test1; sleep 5; shot test2
