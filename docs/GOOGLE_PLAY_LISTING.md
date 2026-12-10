# Google Play Store Listing — Apocalypsis Command

## App Identity
- **App Name:** Apocalypsis Command
- **Package ID:** `com.aaroncav2.apocalypsiscommand`
- **Category:** Games → Strategy
- **Support / Developer Email:** `aaroncavanaugh2@outlook.com`
- **Pricing:** Free (with AdMob Banner & Interstitial ads)

## Short Description (78 / 80 characters)
Grand strategy & 9x7 hex warfare across all 22 chapters of Revelation.

## Full Description
Command the **Heavenly Host** or the **Dragon's Legion** in **Apocalypsis Command**, a turn-based grand strategy and 9×7 tactical hex warfare game inspired by all 22 chapters of the Book of Revelation.

### Campaign & Strategic Map (18 Realms)
- Fight across five prophetic cycles—from the Seven Churches & Seals to the Seven Trumpets, War in Heaven, Bowls of Wrath, and Armageddon.
- Manage **Faith**, **Seal Power**, **Wrath**, and realm income across 18 interconnected territories including New Jerusalem, Mt. Zion, Patmos, Smyrna, Euphrates, Babylon, Armageddon, and The Abyss.
- Invoke **Prophetic Signs & Wonders** (Two Witnesses Fire, Millstone Into Sea, Seal the 144,000) and forge or break **Covenants & Truces**.

### 9×7 Tactical Hex Battles
- Command iconic Revelation figures—Son of Man, Archangel Michael, The Lamb, Two Witnesses, Seven-Crowned Red Dragon, Sea Beast, Four Horsemen, and Abyssal Locusts.
- Master terrain movement costs (Plains, Hills, Rifts, Wings Vision), combat previews, flanking bonuses, and quick auto-resolve options.

### Built for Instant Learning & Offline Play
- **Universal Long-Hold Explainers:** Press and hold any HUD chip, stat, sign, pact, or sky indicator for 0.5 seconds for instant tactical explanations.
- **3-State Guide Mode:** Choose Full Guide (live turn advisor with one-tap recommended moves), Partial Guide, or Off for veteran commanders.
- **Narrated Watch Demo & Field Manual:** Watch a narrated live demo or browse the built-in Field Manual anytime.
- **Dual Winner-Perspective Finales:** Unlock custom 3-Act epilogues and cinematic artwork for both factions.
- **100% Offline Auto-Save:** Progress saves automatically on your device with no account required.

Support: `aaroncavanaugh2@outlook.com`

## Store Graphics Included (`store/`)
- **App Icon (512×512 PNG):** `store/play_icon_512x512.png`
- **Feature Graphic (1024×500 PNG):** `store/feature_graphic_1024x500.png`
- **Phone Screenshots (1080×1920 PNG):**
  1. `store/screenshot_1_title.png`
  2. `store/screenshot_2_map.png`
  3. `store/screenshot_3_battle.png`
  4. `store/screenshot_4_finale.png`

## Google Play Data Safety Checklist (with AdMob)
- **Does your app collect or share any of the required user data types?** Yes (via Google AdMob SDK).
- **Data types collected/shared by AdMob:**
  - *Device or other IDs* (Android Advertising ID) — Advertising or marketing, Analytics, Fraud prevention
  - *Approximate location* (IP-based) — Advertising or marketing, Analytics
  - *App interactions / Diagnostics* — Analytics, Advertising or marketing
- **Is data encrypted in transit?** Yes (Google Mobile Ads SDK uses HTTPS).
- **Do you provide a way for users to request data deletion?** Not applicable for developer servers (no accounts/server storage; local saves cleared via uninstall).
- **Privacy Policy URL:** Host `docs/privacy-policy.html` on GitHub Pages and paste that URL in Play Console.

## Content Rating (IARC)
- Fantasy/mythic strategy conflict (abstract medallions & text battle reports, no graphic gore or blood). Expected rating: **Everyone 10+ / Teen (PEGI 7–12)**.

## Next Iteration: Production AdMob ID Swap
Once you provide your 3 production AdMob IDs:
1. `android.appId` (`ca-app-pub-XXXXXXXXXXXXXXXX~YYYYYYYYYY`)
2. `android.bannerId` (`ca-app-pub-XXXXXXXXXXXXXXXX/ZZZZZZZZZZ`)
3. `android.interstitialId` (`ca-app-pub-XXXXXXXXXXXXXXXX/WWWWWWWWWW`)

We will update `www/admob.config.json` (setting `"isTesting": false`), verify `scripts/patch-android.sh`, and rebuild your final production bundle.
