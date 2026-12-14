#!/usr/bin/env bash
# 不依赖 Gradle / Android Studio 的打包脚本：aapt2 -> javac -> d8 -> zipalign -> apksigner
# 用法：ANDROID_HOME=/path/to/sdk ./build_apk.sh
set -euo pipefail

SDK="${ANDROID_HOME:-/root/android-sdk}"
BUILD_TOOLS="${BUILD_TOOLS:-$SDK/build-tools/35.0.0}"
PLATFORM="${PLATFORM:-$SDK/platforms/android-35/android.jar}"
ROOT="$(cd "$(dirname "$0")" && pwd)"
OUT="$ROOT/build-manual"
APP_ID="com.jingye.focus"
# 版本号以 app/build.gradle.kts 为唯一来源，避免两条构建链打出的包版本不一致
VERSION_CODE="$(sed -n 's/.*versionCode = \([0-9][0-9]*\).*/\1/p' "$ROOT/app/build.gradle.kts" | head -1)"
VERSION_NAME="$(sed -n 's/.*versionName = "\(.*\)".*/\1/p' "$ROOT/app/build.gradle.kts" | head -1)"
DIST_APK="$ROOT/dist/jingye-focus-${VERSION_NAME}.apk"
: "${VERSION_CODE:?读不到 versionCode，检查 app/build.gradle.kts}"
: "${VERSION_NAME:?读不到 versionName，检查 app/build.gradle.kts}"

echo "==> 打包 $APP_ID $VERSION_NAME ($VERSION_CODE)"
echo "==> 清理"
rm -rf "$OUT"
mkdir -p "$OUT/res" "$OUT/gen" "$OUT/classes" "$OUT/dex" "$OUT/manifest" "$ROOT/dist"

echo "==> 注入 package 的 manifest（Gradle 工程里由 namespace 提供）"
sed "s|<manifest xmlns:android=\"http://schemas.android.com/apk/res/android\">|<manifest xmlns:android=\"http://schemas.android.com/apk/res/android\" package=\"$APP_ID\">|" \
  "$ROOT/app/src/main/AndroidManifest.xml" > "$OUT/manifest/AndroidManifest.xml"

echo "==> 编译资源"
"$BUILD_TOOLS/aapt2" compile --dir "$ROOT/app/src/main/res" -o "$OUT/res/resources.zip"

echo "==> 链接资源"
"$BUILD_TOOLS/aapt2" link \
  -o "$OUT/base.apk" \
  -I "$PLATFORM" \
  --manifest "$OUT/manifest/AndroidManifest.xml" \
  -R "$OUT/res/resources.zip" \
  --java "$OUT/gen" \
  --min-sdk-version 29 \
  --target-sdk-version 34 \
  --version-code "$VERSION_CODE" \
  --version-name "$VERSION_NAME" \
  --auto-add-overlay

echo "==> 编译 Java"
find "$ROOT/app/src/main/java" "$OUT/gen" -name '*.java' > "$OUT/sources.txt"
javac -encoding UTF-8 -source 11 -target 11 -classpath "$PLATFORM" \
  -d "$OUT/classes" @"$OUT/sources.txt"

echo "==> dex"
find "$OUT/classes" -name '*.class' > "$OUT/classes.txt"
"$BUILD_TOOLS/d8" --lib "$PLATFORM" --min-api 29 --output "$OUT/dex" @"$OUT/classes.txt"

echo "==> 打包 dex"
cp "$OUT/base.apk" "$OUT/unsigned.apk"
(cd "$OUT/dex" && zip -q -X "$OUT/unsigned.apk" classes.dex)

echo "==> 对齐 + 签名"
"$BUILD_TOOLS/zipalign" -f 4 "$OUT/unsigned.apk" "$OUT/aligned.apk"
if [ ! -f "$ROOT/keystore.jks" ]; then
  echo "!! 没找到 keystore.jks，现场生成一份新证书——这样签出的包无法覆盖已装版本，只适合本地调试。"
  echo "!! 要给线上版本出升级包，请把正式密钥放到 $ROOT/keystore.jks（口令/别名见 README「签名」一节）。"
  keytool -genkeypair -keystore "$ROOT/keystore.jks" -alias focus \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass android -keypass android \
    -dname "CN=JingYe Focus, OU=Personal, O=JingYe, L=Shanghai, C=CN"
fi
"$BUILD_TOOLS/apksigner" sign \
  --ks "$ROOT/keystore.jks" --ks-pass pass:android --key-pass pass:android \
  --min-sdk-version 29 \
  --v1-signing-enabled true --v2-signing-enabled true --v3-signing-enabled true \
  --out "$DIST_APK" "$OUT/aligned.apk"

echo "==> 校验"
"$BUILD_TOOLS/apksigner" verify --print-certs "$DIST_APK" | head -4
ls -lh "$DIST_APK"
