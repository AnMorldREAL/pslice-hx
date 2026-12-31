#!/bin/bash
# APK'yı derler. "funkin" klasörünün yanında çalıştırılır, sonuç apk/ klasörüne konur.
set -e
HERE=$(cd "$(dirname "$0")" && pwd); G="bash $HERE/gozcu.sh"
export JAVA_HOME="$JAVA_HOME_17_X64"
NDK=29.0.13113456
yes | "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" "platforms;android-35" "platforms;android-29" "build-tools;35.0.0" "ndk;$NDK" > /dev/null || true
test -d "$ANDROID_HOME/ndk/$NDK"
rm -rf /tmp/vscache/*/pch*   # başka bir makinede hazırlanmış başlıklar geçersiz
cd funkin
mkdir -p /tmp/vscache
# derleme aracının kendisi için Linux kütüphanesi
if [ ! -f .haxelib/lime/git/ndll/Linux64/lime.ndll ]; then
  sudo apt-get install -y -q libgl1-mesa-dev libasound2-dev libpulse-dev libx11-dev libxi-dev libxext-dev libxinerama-dev libxrandr-dev libxcursor-dev libxfixes-dev libxss-dev libxtst-dev libxkbcommon-dev libwayland-dev libwayland-bin wayland-protocols libdecor-0-dev libdrm-dev libgbm-dev libegl1-mesa-dev libgles2-mesa-dev libdbus-1-dev libibus-1.0-dev libudev-dev libusb-1.0-0-dev libpipewire-0.3-dev libsndio-dev libjack-dev cmake ninja-build pkg-config > /dev/null
  $G /tmp/lime0.log haxelib run lime rebuild linux -release -64
fi
for x in "ANDROID_SDK $ANDROID_HOME" "ANDROID_NDK_ROOT $ANDROID_HOME/ndk/$NDK" "JAVA_HOME $JAVA_HOME" "ANDROID_SETUP true"; do haxelib run lime config $x < /dev/null > /dev/null; done
# imza: anahtar depoda duruyorsa o, yoksa geçici bir deneme anahtarı
KEY="$HERE/imza.keystore"
[ -f "$KEY" ] || { KEY=/tmp/imza.keystore; [ -f $KEY ] || keytool -genkeypair -keystore $KEY -storepass editor123 -keypass editor123 -alias editor -keyalg RSA -keysize 2048 -validity 20000 -dname "CN=FNF Editor" 2>/dev/null; }
printf 'KEYSTORE_PATH=%s\nKEYSTORE_ALIAS=editor\nKEYSTORE_PASSWORD=editor123\n' "$KEY" > .env
mkdir -p /tmp/vscache
ls .haxelib/lime/git/ndll/Android 2>/dev/null | head
[ -f .haxelib/lime/git/ndll/Android/liblime-64.so ] || { $G /tmp/lime.log haxelib run lime rebuild android -release; ls .haxelib/lime/git/ndll/Android; }
$G ../derleme.log haxelib run lime build android -release -DEXCLUDE_ARMV7 \
  -DFEATURE_CHART_EDITOR -DFEATURE_ANIMATION_EDITOR -DFEATURE_STAGE_EDITOR -DFEATURE_DEBUG_MENU -DFEATURE_HAXEUI \
  -DNO_FEATURE_NEWGROUNDS -DNO_FEATURE_MOBILE_ADVERTISEMENTS -DNO_FEATURE_MOBILE_IAP -DNO_FEATURE_MOBILE_IAR \
  -DNO_FEATURE_MOBILE_WEBVIEW -DNO_FEATURE_MOBILE_AGESIGNALS
mkdir -p ../apk; find export -name '*.apk' -exec ls -la {} \; ; cp $(find export -name '*.apk' | grep release | head -1) ../apk/FNF-Editor.apk
