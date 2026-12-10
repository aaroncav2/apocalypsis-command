#!/usr/bin/env bash
set -euo pipefail

echo "=== Patching Android project for Apocalypsis Command ==="

MANIFEST="android/app/src/main/AndroidManifest.xml"
BUILD_GRADLE="android/app/build.gradle"
RES_DIR="android/app/src/main/res"
MAIN_ACTIVITY=$(find android/app/src/main/java -name "MainActivity.java" | head -n 1 || true)

ADMOB_APP_ID=$(node -e "const c=require('./www/admob.config.json'); console.log(c.android.appId);")
echo "Using AdMob App ID: ${ADMOB_APP_ID}"

# 1. Patch AndroidManifest.xml (permissions + AdMob APPLICATION_ID)
python3 - <<PYEOF
import pathlib, re

manifest_path = pathlib.Path("${MANIFEST}")
txt = manifest_path.read_text(encoding="utf-8")
admob_id = "${ADMOB_APP_ID}"

perms = [
    'android.permission.INTERNET',
    'android.permission.ACCESS_NETWORK_STATE',
    'com.google.android.gms.permission.AD_ID',
]
for p in perms:
    if p not in txt:
        txt = txt.replace("<application", f'    <uses-permission android:name="{p}" />\n\n    <application', 1)

meta_tag = f'        <meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="{admob_id}" />'
if "com.google.android.gms.ads.APPLICATION_ID" in txt:
    txt = re.sub(
        r'<meta-data[^>]*com\.google\.android\.gms\.ads\.APPLICATION_ID[^>]*/>',
        meta_tag.strip(),
        txt
    )
else:
    txt = txt.replace("</application>", f"{meta_tag}\n    </application>", 1)

manifest_path.write_text(txt, encoding="utf-8")
print("Patched AndroidManifest.xml")
PYEOF

# 2. Patch MainActivity.java so WebView Audio (WebAudio SFX + Speech) never blocks in APK
if [ -n "${MAIN_ACTIVITY}" ] && [ -f "${MAIN_ACTIVITY}" ]; then
  python3 - <<PYEOF
import pathlib

p = pathlib.Path("${MAIN_ACTIVITY}")
txt = p.read_text(encoding="utf-8")

if "setMediaPlaybackRequiresUserGesture" not in txt:
    if "import android.os.Bundle;" not in txt:
        txt = txt.replace("import com.getcapacitor.BridgeActivity;", "import android.os.Bundle;\nimport com.getcapacitor.BridgeActivity;")
    override_block = '''
    @Override
    public void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        if (this.bridge != null && this.bridge.getWebView() != null) {
            this.bridge.getWebView().getSettings().setMediaPlaybackRequiresUserGesture(false);
        }
    }
'''
    idx = txt.rfind("}")
    txt = txt[:idx] + override_block + "\n}\n"
    p.write_text(txt, encoding="utf-8")
    print("Patched MainActivity.java for WebView audio playback")
else:
    print("MainActivity.java already patched for WebView audio")
PYEOF
fi

# 3. Copy generated launcher icons into android/app/src/main/res/
for density in mdpi hdpi xhdpi xxhdpi xxxhdpi; do
  if [ -d "android_icons/mipmap-${density}" ]; then
    mkdir -p "${RES_DIR}/mipmap-${density}"
    cp -f "android_icons/mipmap-${density}/"* "${RES_DIR}/mipmap-${density}/"
  fi
done

mkdir -p "${RES_DIR}/values"
cat > "${RES_DIR}/values/ic_launcher_background.xml" <<'XMLEOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#0B0E17</color>
</resources>
XMLEOF
echo "Copied Android launcher icons and background color"

# 4. Ensure versionCode and versionName are set in build.gradle
if [ -f "${BUILD_GRADLE}" ]; then
  python3 - <<PYEOF
import pathlib, re
p = pathlib.Path("${BUILD_GRADLE}")
txt = p.read_text(encoding="utf-8")
txt = re.sub(r'versionCode\s+\d+', 'versionCode 1', txt, count=1)
txt = re.sub(r'versionName\s+"[^"]+"', 'versionName "1.0.0"', txt, count=1)
p.write_text(txt, encoding="utf-8")
print("Verified versionCode=1, versionName=1.0.0 in build.gradle")
PYEOF
fi

echo "=== Android patch complete ==="
