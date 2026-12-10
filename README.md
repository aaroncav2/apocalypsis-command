# Apocalypsis Command — Google Play Publishing Bundle

Complete **Capacitor + GitHub Actions (Node 22+)** Android publishing project for **Apocalypsis Command** (`com.aaroncav2.apocalypsiscommand`), designed to build APKs and Google Play AABs in the cloud with **no Android Studio required**.

- **Developer Contact:** `aaroncavanaugh2@outlook.com`
- **AdMob Integration:** `@capacitor-community/admob` (Bottom Adaptive Banner + Cooldown-Controlled Interstitials)
- **Android APK Audio:** Upgraded WebAudio unlock + async context resume + `MainActivity.java` WebView `setMediaPlaybackRequiresUserGesture(false)` patch.

## Folder Structure
- `www/index.html` — Full game with Android WebView audio fix and AdMob hooks
- `www/ads.js` — Native Capacitor AdMob Banner & Interstitial controller
- `www/admob.config.json` — AdMob IDs (currently Google official Android Test IDs)
- `scripts/patch-android.sh` — Patches `AndroidManifest.xml`, `MainActivity.java` audio settings, launcher icons, and versioning
- `.github/workflows/build.yml` — Automated GitHub Actions build (Node 22 + Java 17) producing Debug APK and Signed Release AAB
- `store/` — Ready-to-upload Play Store Icon (`512×512`), Feature Graphic (`1024×500`), and 4 Phone Screenshots (`1080×1920`)
- `android_icons/` — Android `mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}` launcher icons
- `docs/` — `PRIVACY_POLICY.md`, `privacy-policy.html`, and `GOOGLE_PLAY_LISTING.md`

## Building Your APK & AAB on GitHub
1. Create a new GitHub repository and push the contents of this folder to `main`.
2. Open the **Actions** tab → **Build Android APK & AAB** automatically builds `apocalypsis-command-debug-apk`.
3. For a signed Google Play **Release AAB**, add these 4 repository secrets under **Settings → Secrets and variables → Actions**:
   - `ANDROID_KEYSTORE_BASE64`
   - `ANDROID_KEYSTORE_PASSWORD`
   - `ANDROID_KEY_ALIAS`
   - `ANDROID_KEY_PASSWORD`
4. Host `docs/privacy-policy.html` using **GitHub Pages** for your Google Play Privacy Policy URL.
