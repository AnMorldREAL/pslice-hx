#!/bin/bash
export JAVA_HOME="$JAVA_HOME_17_X64"; SM="$ANDROID_HOME/cmdline-tools/latest/bin"; IMG="system-images;android-30;google_apis;x86_64"
export PATH="$PATH:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator"
export ANDROID_AVD_HOME=$HOME/avd; mkdir -p $ANDROID_AVD_HOME
HERE=$(cd "$(dirname "$0")" && pwd); PKG=com.mikolka9144.pslice; APK=$(find /tmp/apk -name '*.apk' | head -1)
echo 'KERNEL=="kvm", GROUP="kvm", MODE="0666", OPTIONS+="static_node=kvm"' | sudo tee /etc/udev/rules.d/99-kvm4all.rules > /dev/null; sudo udevadm control --reload-rules; sudo udevadm trigger --name-match=kvm
yes | $SM/sdkmanager "$IMG" emulator platform-tools > /dev/null 2>&1
echo no | $SM/avdmanager create avd -n t -k "$IMG" --force > /dev/null
C=$ANDROID_AVD_HOME/t.avd/config.ini
sed -i '/^hw.lcd\|^hw.ramSize\|^disk.dataPartition\|^hw.cpu.ncore\|^hw.keyboard/d' $C
printf 'hw.lcd.width=720\nhw.lcd.height=1600\nhw.lcd.density=280\nhw.ramSize=6144\ndisk.dataPartition.size=8G\nhw.cpu.ncore=4\nhw.keyboard=no\n' >> $C
emulator -avd t -no-window -no-audio -no-boot-anim -no-snapshot -gpu swiftshader_indirect -accel on > /tmp/emu.log 2>&1 & EP=$!
sleep 20; kill -0 $EP 2>/dev/null || { echo 'TEST ÖYKÜNÜCÜ AÇILMADI'; tail -30 /tmp/emu.log | sed 's/^/TEST /'; exit 0; }
timeout 300 adb wait-for-device; for i in $(seq 1 150); do [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ] && break; sleep 2; done
echo "=== GUNLUK"; echo "TEST ABI $(adb shell getprop ro.product.cpu.abilist)"
adb root > /dev/null 2>&1; sleep 4; timeout 60 adb wait-for-device; adb shell settings put global window_animation_scale 0; adb shell settings put secure immersive_mode_confirmations confirmed
unzip -l $APK | grep -o 'lib/[^ ]*/liblime.so\|lib/[^ /]*/' | sort | uniq -c | sed 's/^/TEST LIB /'
timeout 400 adb install -r --abi arm64-v8a $APK 2>&1 | sed 's/^/TEST KURULUM /'; PKG=$(adb shell pm list packages | tr -d '\r' | grep -i pslice | head -1 | cut -d: -f2); echo "TEST PAKET $PKG"
F=/data/icx; N=0; adb shell setenforce 0; adb shell chmod 777 /data; adb shell getenforce | sed 's/^/TEST SELINUX /'; adb shell appops set $PKG MANAGE_EXTERNAL_STORAGE allow; for p in READ WRITE; do adb shell pm grant $PKG android.permission.${p}_EXTERNAL_STORAGE; done; adb shell mkdir -p $F; mkdir -p /tmp/res
shot() { N=$((N+1)); timeout 30 adb exec-out screencap -p > /tmp/r.png; convert /tmp/r.png -resize 800x -quality 70 /tmp/res/$(printf %02d $N)_$1.jpg; }
tap() { timeout 30 adb shell input swipe $1 $2 $1 $2 ${4:-180}; sleep ${3:-1.5}; }
key() { timeout 30 adb shell input keyevent $1; sleep ${2:-1}; }
cmd() { echo -n "$1" > /tmp/c; adb push /tmp/c $F/cmdx > /dev/null 2>&1; adb shell "chmod 666 $F/cmdx; mv $F/cmdx $F/cmd.txt"; sleep ${2:-1}; }
alive() { adb shell pidof $PKG > /dev/null || echo "TEST KAPANDI $1"; }
mem() { adb shell dumpsys meminfo $PKG | grep -m1 "TOTAL" | sed "s/^/TEST BELLEK $1 /"; }
adb logcat -c; adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1; sleep 6; shot ilk0; sleep 8; shot ilk; adb logcat -d | grep -v 'SurfaceFlinger\|chatty\|GmsCore\|Finsky' | grep " $(adb logcat -d | grep -o 'Start proc [0-9]*:com.mikolka' | tail -1 | grep -o '[0-9]*' | head -1) " | grep 'trace\|HXCPP\|Exception' | cut -c1-260 | grep -v openal | tail -60 | sed 's/^/TEST LC /'; adb shell am force-stop $PKG; adb shell "ls -laR $F | head -60; cat $F/crash/* | head -60" | sed 's/^/TEST DOSYA /'
adb shell "find $F -maxdepth 2 | head -20" | sed 's/^/TEST /'
adb push /home/claude/icport/mod "/data/Indie Cross" 2>&1 | tail -1 | sed 's/^/TEST KOPYA /'; adb push $HERE/testmod /data/zz-test > /dev/null 2>&1
printf 'Indie Cross|1\nzz-test|1\n' > /tmp/m; adb push /tmp/m /data/mlx.txt > /dev/null 2>&1
adb shell "chmod -R 777 $F /data/zz-test /data/mlx.txt \"/data/Indie Cross\""
adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1; sleep 25
adb shell ls -l /proc/$(adb shell pidof $PKG | tr -d '\r')/cwd | sed 's/^/TEST CWD /'; adb shell which strace | sed 's/^/TEST IZ /'; timeout 12 adb shell "strace -f -e trace=file -p $(adb shell pidof $PKG | tr -d '\r')" > /tmp/iz.txt 2>&1 & 
if adb shell pidof $PKG > /dev/null; then . $HERE/adim.sh; else shot kapali; echo TEST OYUN KAPALI; fi
alive son; grep -v 'proc/\|/apex\|/dev' /tmp/iz.txt | cut -c1-200 | sort | uniq -c | sort -rn | head -40 | sed 's/^/TEST IZLE /'; adb shell cat /data/mlx.txt | head -40 | tr "\n" " " | sed "s/^/TEST LISTE /"; echo; for f in t.log err.log; do echo "TEST == $f"; adb shell cat $F/$f 2>/dev/null | tail -30 | sed 's/^/TEST /'; done
timeout 60 adb logcat -d > /tmp/lc.txt; grep -i "FATAL\|SIGSEGV\|SIGABRT\|haxe\| E SDL\|pslice\|tombstone\|backtrace\| #[0-9][0-9] " /tmp/lc.txt | grep -v "loaded:\|Cached graphic" | cut -c1-240 | tail -${LOGN:-25} | sed "s/^/TEST LOG /"
for f in /tmp/res/*.jpg; do echo "=== RESIM $(basename $f)"; base64 -w 200 $f; echo "=== SON"; done
