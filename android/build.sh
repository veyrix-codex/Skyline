#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
: "${KEYSTORE:?Provide a private PKCS12 keystore outside this repository}"
: "${KS_PASS:?Set KS_PASS to the keystore password}"
BT=${BUILD_TOOLS:-${ANDROID_HOME:-}/build-tools/35.0.0}
JAR=${ANDROID_JAR:-${ANDROID_HOME:-}/platforms/android-35/android.jar}
OUT=$(mktemp -d)
trap 'rm -rf "$OUT"' EXIT
mkdir -p "$OUT"/{assets,classes,dex} downloads
cp index.html ports.json geo.json e{0..17}.png "$OUT/assets/"
"$BT/aapt2" compile --dir android/res -o "$OUT/res.zip"
"$BT/aapt2" link -I "$JAR" --manifest android/AndroidManifest.xml -A "$OUT/assets" -o "$OUT/base.apk" "$OUT/res.zip"
compiler=(javac -source 8 -target 8)
if [[ -n ${ECJ:-} ]]; then compiler=(java -jar "$ECJ" -1.8 -proc:none); fi
"${compiler[@]}" -bootclasspath "$JAR:$BT/core-lambda-stubs.jar" -d "$OUT/classes" android/MainActivity.java
"$BT/d8" --min-api 26 --lib "$JAR" --output "$OUT/dex" "$OUT"/classes/io/github/veyrixcodex/skyline/*.class
zip -qj "$OUT/base.apk" "$OUT/dex/classes.dex"
"$BT/zipalign" -f -p 4 "$OUT/base.apk" "$OUT/aligned.apk"
"$BT/apksigner" sign --ks "$KEYSTORE" --ks-pass env:KS_PASS --v4-signing-enabled false --out downloads/Skyline.apk "$OUT/aligned.apk"
"$BT/apksigner" verify --verbose downloads/Skyline.apk
(cd downloads && sha256sum Skyline.apk > Skyline.apk.sha256)
