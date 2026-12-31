#!/bin/bash
# gozcu.sh günlük komut... : derleme aracı hata verince donuyor, hata satırı görününce durdurur
L=$1; shift
"$@" < /dev/null > $L 2>&1 & W=$!
while kill -0 $W 2>/dev/null; do sleep 5
  if grep -q ' error: \|Error: \|fatal error\| ERROR \|^ERROR' $L; then sleep 20; echo "HATA BULUNDU"; grep -n ' error: \|Error: \|fatal error\| ERROR \|^ERROR' -A8 $L | cut -c1-400 | head -120; tail -15 $L | cut -c1-300; pkill -9 neko; pkill -9 haxelib; exit 1; fi
done
wait $W || { tail -60 $L | cut -c1-400; exit 1; }
tail -5 $L | cut -c1-300
