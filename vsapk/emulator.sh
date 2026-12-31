#!/bin/bash
# APK'yı Android öykünücüsünde açar ve gerçek dokunuşlarla dener
export JAVA_HOME="$JAVA_HOME_17_X64"; SM="$ANDROID_HOME/cmdline-tools/latest/bin"; IMG="system-images;android-30;google_apis;x86_64"
export PATH="$PATH:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator"
export ANDROID_AVD_HOME=$HOME/avd; mkdir -p $ANDROID_AVD_HOME
HERE=$(cd "$(dirname "$0")" && pwd); PKG=me.funkin.fnf.editor
echo 'KERNEL=="kvm", GROUP="kvm", MODE="0666", OPTIONS+="static_node=kvm"' | sudo tee /etc/udev/rules.d/99-kvm4all.rules > /dev/null; sudo udevadm control --reload-rules; sudo udevadm trigger --name-match=kvm; ls -la /dev/kvm
yes | $SM/sdkmanager "$IMG" emulator platform-tools > /dev/null 2>&1
echo no | $SM/avdmanager create avd -n t -k "$IMG" --force > /dev/null
C=$ANDROID_AVD_HOME/t.avd/config.ini; echo "AVD $C"
sed -i '/^hw.lcd\|^hw.ramSize\|^disk.dataPartition\|^hw.cpu.ncore\|^hw.keyboard/d' $C
printf 'hw.lcd.width=720\nhw.lcd.height=1600\nhw.lcd.density=280\nhw.ramSize=4096\ndisk.dataPartition.size=6G\nhw.cpu.ncore=4\nhw.keyboard=no\n' >> $C
emulator -avd t -no-window -no-audio -no-boot-anim -no-snapshot -gpu swiftshader_indirect -accel on > /tmp/emu.log 2>&1 & EP=$!
sleep 20; kill -0 $EP 2>/dev/null || { echo 'TEST ÖYKÜNÜCÜ AÇILMADI'; tail -30 /tmp/emu.log | sed 's/^/TEST /'; exit 0; }
timeout 300 adb wait-for-device; for i in $(seq 1 150); do [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ] && break; sleep 2; done
echo "=== GUNLUK"; echo "TEST ABI $(adb shell getprop ro.product.cpu.abilist)"
adb root > /dev/null 2>&1; sleep 4; timeout 60 adb wait-for-device; adb shell settings put global window_animation_scale 0; adb shell settings put secure immersive_mode_confirmations confirmed
tail -5 /tmp/emu.log | sed 's/^/TEST EMU /'; timeout 400 adb install -r apk/FNF-Editor.apk 2>&1 | sed 's/^/TEST KURULUM /'
N=0; mkdir -p /tmp/res
shot() { N=$((N+1)); timeout 30 adb exec-out screencap -p > /tmp/r.png; convert /tmp/r.png -resize 960x -quality 75 /tmp/res/$(printf %02d $N)_$1.jpg; }
tap() { timeout 30 adb shell input tap $1 $2; sleep ${3:-1.5}; }
drag() { timeout 30 adb shell input swipe $1 $2 $3 $4 ${5:-600}; sleep 1.5; }
alive() { adb shell pidof $PKG > /dev/null || echo "TEST KAPANDI $1"; }
adb logcat -c; adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1 > /dev/null 2>&1
. $HERE/emu-adim.sh
echo "TEST DOSYALAR"; adb shell "find /data/media/0/Android/data/$PKG/files -maxdepth 3 | head -12" | sed 's/^/TEST /'
timeout 60 adb logcat -d > /tmp/lc.txt; grep -i "FATAL\|SIGSEGV\|SIGABRT\|haxe\|EditorFiles\| E SDL\|funkin\|tombstone\|backtrace\| #[0-9][0-9] " /tmp/lc.txt | grep -v "loaded:\|Cached graphic" | cut -c1-240 | tail -${LOGN:-25} | sed "s/^/TEST LOG /"
for f in /tmp/res/*.jpg; do echo "=== RESIM $(basename $f)"; base64 -w 200 $f; echo "=== SON"; done
