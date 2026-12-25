#!/usr/bin/env bash
# Linux ya da WSL (Ubuntu): sudo apt install default-jdk aapt apksigner zipalign dalvik-exchange libandroid-23-java
set -e
cd "$(dirname "$0")"
A=${ANDROID_JAR:-/usr/lib/android-sdk/platforms/android-23/android.jar}
U=uretilen; mkdir -p $U/obj
javac -nowarn -source 8 -target 8 -bootclasspath "$A" -d $U/obj kaynak/src/com/kuru/deneme/Ana.java
dalvik-exchange --dex --min-sdk-version=26 --output=$U/classes.dex $U/obj
aapt package -f -M kaynak/AndroidManifest.xml -S $U/res -A $U/assets -I "$A" -0 arsc -0 woff2 -F $U/o.apk
(cd $U && aapt add o.apk classes.dex >/dev/null)
# Deneme anahtarı depoya girmez. Anahtar değişirse eski sürüm silinmeden yenisi kurulmaz.
[ -f anahtar.jks ] || keytool -genkeypair -keystore anahtar.jks -storepass kurudeneme -keypass kurudeneme -alias k -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Kuru deneme"
zipalign -f 4 $U/o.apk $U/a.apk
apksigner sign --ks anahtar.jks --ks-pass pass:kurudeneme --min-sdk-version 26 --out kuru-deneme.apk $U/a.apk
rm -f kuru-deneme.apk.idsig
