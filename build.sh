#!/usr/bin/env bash
# Builds both installers into dist/ from a checkout of the game.
#   ./build.sh path/to/game
# Needs Node 18+, JDK 17+, zip, and ANDROID_HOME with platforms;android-34 and build-tools;35.0.0. and makensis (NSIS).
# Set KEYSTORE and KEYSTORE_PASS to sign the APK with your own key (needed to update an installed app).
set -euo pipefail
game=$(cd "${1:?usage: ./build.sh path/to/game}" && pwd)
cd "$(dirname "$0")"
root=$PWD
rm -rf build dist windows/game
mkdir -p build/assets build/classes dist
(cd "$game" && cp -r index.html style.css serve.mjs relay.mjs src assets vendor "$root/build/assets/")

# Windows
cp -r build/assets windows/game
(cd windows && npm install --no-audit --no-fund && npx electron-builder --win --publish never)
makensis -V2 windows/installer.nsi

# Android
tools=$ANDROID_HOME/build-tools/35.0.0
jar=$ANDROID_HOME/platforms/android-34/android.jar
rm build/assets/serve.mjs build/assets/relay.mjs
"$tools/aapt2" compile --dir android/res -o build/res.zip
"$tools/aapt2" link -o build/app.apk -I "$jar" --manifest android/AndroidManifest.xml -A build/assets build/res.zip
javac --release 11 -classpath "$jar" -d build/classes android/java/io/github/kithwild/Main.java
"$tools/d8" --release --min-api 30 --lib "$jar" --output build $(find build/classes -name '*.class')
(cd build && zip -q app.apk classes.dex)
"$tools/zipalign" -f 4 build/app.apk build/aligned.apk
if [ -z "${KEYSTORE:-}" ]; then
  echo "No KEYSTORE set: signing with a throwaway key."
  KEYSTORE=build/throwaway.p12 KEYSTORE_PASS=throwaway
  keytool -genkeypair -keystore "$KEYSTORE" -storepass "$KEYSTORE_PASS" -alias kithwild -keyalg RSA -keysize 2048 -validity 10000 -dname CN=Kithwild
fi
export KEYSTORE_PASS
"$tools/apksigner" sign --ks "$KEYSTORE" --ks-pass env:KEYSTORE_PASS --ks-key-alias kithwild --v4-signing-enabled false --out dist/Kithwild-0.1.1.apk build/aligned.apk
"$tools/apksigner" verify dist/Kithwild-0.1.1.apk
ls -l dist
