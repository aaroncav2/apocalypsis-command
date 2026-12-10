#!/usr/bin/env bash
set -euo pipefail

echo "=== Patching Android project for Apocalypsis Command ==="

MANIFEST="android/app/src/main/AndroidManifest.xml"
BUILD_GRADLE="android/app/build.gradle"
VARS_GRADLE="android/variables.gradle"
GRADLE_PROPS="android/gradle.properties"
RES_DIR="android/app/src/main/res"
MAIN_ACTIVITY=$(find android/app/src/main/java -name "MainActivity.java" | head -n 1 || true)

ADMOB_APP_ID=$(node -e "const c=require('./www/admob.config.json'); console.log(c.android.appId);")
echo "Using AdMob App ID: ${ADMOB_APP_ID}"

# 1. Patch AndroidManifest.xml (permissions + Android 11+ TTS_SERVICE query + AdMob APPLICATION_ID)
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

if "android.intent.action.TTS_SERVICE" not in txt:
    tts_query = '''    <queries>
        <intent>
            <action android:name="android.intent.action.TTS_SERVICE" />
        </intent>
    </queries>\n\n    <application'''
    txt = txt.replace("<application", tts_query, 1)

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
print("Patched AndroidManifest.xml (AdMob + TTS_SERVICE query)")
PYEOF

# 2. Patch MainActivity.java for WebView Audio + Native Android TextToSpeech Bridge (window.AndroidTTS)
if [ -n "${MAIN_ACTIVITY}" ] && [ -f "${MAIN_ACTIVITY}" ]; then
  python3 - <<PYEOF
import pathlib, re

p = pathlib.Path("${MAIN_ACTIVITY}")
orig = p.read_text(encoding="utf-8")
m = re.search(r'^\s*package\s+([^;]+);', orig, re.MULTILINE)
pkg_name = m.group(1).strip() if m else "com.aaroncav2.apocalypsiscommand"

java_src = f'''package {pkg_name};

import android.os.Bundle;
import android.speech.tts.TextToSpeech;
import android.webkit.JavascriptInterface;
import android.webkit.WebView;
import com.getcapacitor.BridgeActivity;
import java.util.Locale;

public class MainActivity extends BridgeActivity {{
    private TextToSpeech tts;
    private volatile boolean ttsReady = false;
    private volatile String pendingText = null;

    @Override
    public void onCreate(Bundle savedInstanceState) {{
        super.onCreate(savedInstanceState);

        tts = new TextToSpeech(this, status -> {{
            if (status == TextToSpeech.SUCCESS) {{
                int res = tts.setLanguage(Locale.US);
                if (res == TextToSpeech.LANG_MISSING_DATA || res == TextToSpeech.LANG_NOT_SUPPORTED) {{
                    tts.setLanguage(Locale.getDefault());
                }}
                tts.setSpeechRate(0.95f);
                tts.setPitch(1.0f);
                ttsReady = true;
                String queued = pendingText;
                pendingText = null;
                if (queued != null && !queued.isEmpty()) {{
                    tts.speak(queued, TextToSpeech.QUEUE_FLUSH, null, "demo_" + System.currentTimeMillis());
                }}
            }}
        }});

        if (this.bridge != null && this.bridge.getWebView() != null) {{
            WebView wv = this.bridge.getWebView();
            wv.getSettings().setMediaPlaybackRequiresUserGesture(false);
            wv.addJavascriptInterface(new NativeTTSBridge(), "AndroidTTS");
        }}
    }}

    @Override
    public void onDestroy() {{
        if (tts != null) {{
            tts.stop();
            tts.shutdown();
            tts = null;
        }}
        super.onDestroy();
    }}

    private class NativeTTSBridge {{
        @JavascriptInterface
        public void speak(String text) {{
            if (text == null || text.trim().isEmpty()) return;
            runOnUiThread(() -> {{
                if (tts != null && ttsReady) {{
                    tts.speak(text, TextToSpeech.QUEUE_FLUSH, null, "demo_" + System.currentTimeMillis());
                }} else {{
                    pendingText = text;
                }}
            }});
        }}

        @JavascriptInterface
        public void stop() {{
            pendingText = null;
            runOnUiThread(() -> {{
                if (tts != null) {{
                    tts.stop();
                }}
            }});
        }}

        @JavascriptInterface
        public boolean isSpeaking() {{
            return tts != null && ttsReady && tts.isSpeaking();
        }}
    }}
}}
'''
p.write_text(java_src, encoding="utf-8")
print(f"Patched {p} with WebView audio + Native AndroidTTS bridge")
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

# 4. Set minSdkVersion=24, compileSdkVersion=36, targetSdkVersion=36, and versionCode=3
if [ -f "${VARS_GRADLE}" ]; then
  python3 - <<PYEOF
import pathlib, re
p = pathlib.Path("${VARS_GRADLE}")
txt = p.read_text(encoding="utf-8")
txt = re.sub(r'minSdkVersion\s*=\s*\d+', 'minSdkVersion = 24', txt)
txt = re.sub(r'compileSdkVersion\s*=\s*\d+', 'compileSdkVersion = 36', txt)
txt = re.sub(r'targetSdkVersion\s*=\s*\d+', 'targetSdkVersion = 36', txt)
p.write_text(txt, encoding="utf-8")
print("Updated android/variables.gradle (minSdk=24, compileSdk=36, targetSdk=36)")
PYEOF
fi

if [ -f "${BUILD_GRADLE}" ]; then
  python3 - <<PYEOF
import pathlib, re
p = pathlib.Path("${BUILD_GRADLE}")
txt = p.read_text(encoding="utf-8")
txt = re.sub(r'minSdkVersion\s+\d+', 'minSdkVersion 24', txt)
txt = re.sub(r'compileSdkVersion\s+\d+', 'compileSdkVersion 36', txt)
txt = re.sub(r'targetSdkVersion\s+\d+', 'targetSdkVersion 36', txt)
txt = re.sub(r'versionCode\s+\d+', 'versionCode 3', txt, count=1)
txt = re.sub(r'versionName\s+"[^"]+"', 'versionName "1.0.0"', txt, count=1)
p.write_text(txt, encoding="utf-8")
print("Verified build.gradle (minSdk=24, compileSdk=36, targetSdk=36, versionCode=3)")
PYEOF
fi

if [ -f "${GRADLE_PROPS}" ]; then
  grep -q "android.suppressUnsupportedCompileSdk" "${GRADLE_PROPS}" || echo "android.suppressUnsupportedCompileSdk=36" >> "${GRADLE_PROPS}"
fi

echo "=== Android patch complete ==="
