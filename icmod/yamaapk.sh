#!/bin/bash
# only for the emulator: its Java bridge fails in the storage permission question, so the default storage place is set to the app's own folder
export JAVA_HOME="$JAVA_HOME_17_X64" PATH="$JAVA_HOME_17_X64/bin:$PATH"; BT=$(ls -d $ANDROID_HOME/build-tools/* | sort -V | tail -1); A=$(find /tmp/apk -name '*.apk' | head -1)
mkdir -p /tmp/ap/lib/arm64-v8a; cd /tmp/ap; unzip -q -o "$A" 'lib/arm64-v8a/*' -d /tmp/ap; ls -la lib/arm64-v8a | sed 's/^/TEST SO /'
python3 - <<'P'
import glob
for p in glob.glob('/tmp/ap/lib/arm64-v8a/libApplicationMain.so'):
    import re
    b=open(p,'rb').read(); r=re.compile(rb'(?<![A-Z_])EXTERNAL\0'); print('TEST YAMA', p, len(r.findall(b)), [b[m.start()-12:m.end()] for m in r.finditer(b)][:6]); b=r.sub(b'INTERNAL\\0', b); m=re.compile(rb'(?<=\x10\x80)mods(?=[/\0])'); l=re.compile(rb'(?<=\x10\x80)modsList\.txt\0'); k=re.compile(rb'(?<=\x10\x80)[^\0]{0,3}mods[^\0]{0,12}\0'); print('TEST YOL', len(m.findall(b)), len(l.findall(b)), sorted(set(k.findall(b)))); open(p,'wb').write(l.sub(b'data/mlx.txt\\0', m.sub(b'data', b)))
P
mkdir -p /tmp/ap/assets/x; cp "$A" /tmp/ap/x.apk; zip -q -d x.apk 'META-INF/*' 'lib/x86*' 'lib/armeabi-v7a/*' > /dev/null; zip -q -0 x.apk lib/arm64-v8a/libApplicationMain.so
$BT/zipalign -p -f 4 x.apk y.apk; keytool -genkeypair -keystore k.jks -storepass android -keypass android -alias a -keyalg RSA -validity 3650 -dname CN=t > /dev/null 2>&1
$BT/apksigner sign --ks k.jks --ks-pass pass:android y.apk && rm -f "$A" && mv y.apk "$A"; ls -la "$A" | sed 's/^/TEST APK /'
