L=1144; R=1232; b() { echo $((165+54*$1)); }   # sağdaki tuşların yeri
tap 640 35; tap 640 295 9; shot a_ilk
tap $R $(b 6) 2; shot a_offset; tap $R $(b 1) 1; tap $R $(b 1) 1; shot a_anim
tap $L $(b 5) 1; hold 640 360 700 400 0.3; shot a_surukle; tap $L $(b 0); tap $L $(b 2); tap $L $(b 0); shot a_ok
tap 1188 116; shot a_buyuk; tap 1188 116; tap 1188 116
tap 1245 116; shot a_sol; tap 164 116
tap $L $(b 7) 2; tap $R $(b 7) 4; shot a_cikis
tap 640 35; tap 640 395 9; shot s_ilk; tap 640 360 2; shot s_iki
tap 32 18 1.5; shot s_dosya; tap 900 600; tap $L $(b 3); shot s_mod
