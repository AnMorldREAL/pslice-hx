#!/bin/bash
# only for the emulator: its Java bridge fails in the storage permission question, so the default storage place is set to the app's own folder
export JAVA_HOME="$JAVA_HOME_17_X64" PATH="$JAVA_HOME_17_X64/bin:$PATH"; BT=$(ls -d $ANDROID_HOME/build-tools/* | sort -V | tail -1); A=$(find /tmp/apk -name '*.apk' | head -1)
mkdir -p /tmp/ap/lib/arm64-v8a; cd /tmp/ap; unzip -q -o "$A" 'lib/arm64-v8a/*' -d /tmp/ap; ls -la lib/arm64-v8a | sed 's/^/TEST SO /'
python3 - <<'P'
import glob
for p in glob.glob('/tmp/ap/lib/arm64-v8a/libApplicationMain.so'):
    b=open(p,'rb').read(); n=b.count(b'\0EXTERNAL\0'); print('TEST YAMA', p, n); open(p,'wb').write(b.replace(b'\0EXTERNAL\0', b'\0INTERNAL\0'))
P
cp "$A" /tmp/ap/x.apk; zip -q -d x.apk 'META-INF/*' 'lib/x86*' 'lib/armeabi-v7a/*' > /dev/null; zip -q -0 x.apk lib/arm64-v8a/libApplicationMain.so
$BT/zipalign -p -f 4 x.apk y.apk; keytool -genkeypair -keystore k.jks -storepass android -keypass android -alias a -keyalg RSA -validity 3650 -dname CN=t > /dev/null 2>&1
$BT/apksigner sign --ks k.jks --ks-pass pass:android y.apk && rm -f "$A" && mv y.apk "$A"; ls -la "$A" | sed 's/^/TEST APK /'
