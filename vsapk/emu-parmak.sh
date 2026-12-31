# telefonda çalışır: bir ya da iki parmakla gerçek dokunuş. kullanım: adım x1 y1 X1 Y1 [x2 y2 X2 Y2]
D=/dev/input/$(getevent -p 2>/dev/null | grep -B1 'virtio_input_multi_touch_1"' | grep -o 'event[0-9]*' | head -1)
O=0
if dumpsys window displays | grep -m1 -q 'cur=1600x720'; then O=1; dumpsys window displays | grep -m1 -q 'ROTATION_270\|mRotation=3\|mCurrentRotation=3' && O=3; fi
N=$1; shift
nokta() { # yatay ekran konumu -> panelin kendi konumu
  case "$O" in 1) PX=$((720-$2)); PY=$1;; 3) PX=$2; PY=$((1600-$1));; *) PX=$1; PY=$2;; esac
  PX=$((PX*32767/720)); PY=$((PY*32767/1600)); }
koy() { sendevent $D 3 47 $1; [ -n "$4" ] && sendevent $D 3 57 $4 && sendevent $D 3 58 80; nokta $2 $3; sendevent $D 3 53 $PX; sendevent $D 3 54 $PY; }
koy 0 $1 $2 10; sendevent $D 1 330 1; sendevent $D 0 0 0
if [ -n "$5" ]; then koy 1 $5 $6 11; sendevent $D 0 0 0; fi
i=1; while [ $i -le $N ]; do
  koy 0 $(($1+($3-$1)*i/N)) $(($2+($4-$2)*i/N)); [ -n "$5" ] && koy 1 $(($5+($7-$5)*i/N)) $(($6+($8-$6)*i/N)); sendevent $D 0 0 0; i=$((i+1)); done
[ $N -lt 3 ] && sleep 0.1
if [ -n "$5" ]; then sendevent $D 3 47 1; sendevent $D 3 57 -1; sendevent $D 0 0 0; fi
sendevent $D 3 47 0; sendevent $D 3 57 -1; sendevent $D 1 330 0; sendevent $D 0 0 0
echo "$D yon=$O"
