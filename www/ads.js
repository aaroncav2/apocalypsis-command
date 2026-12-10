/* Apocalypsis Command — Capacitor AdMob Banner & Interstitial Controller */
(function () {
  'use strict';

  const DEFAULT_CONFIG = {
    isTesting: false,
    android: {
      appId: 'ca-app-pub-3803404376404349~1629120205',
      bannerId: 'ca-app-pub-3803404376404349/7040007796',
      interstitialId: 'ca-app-pub-3803404376404349/1787681113'
    },
    interstitial: {
      cooldownSeconds: 90,
      watchInterval: 4,
      showAfterBattle: true,
      showOnCampaignEnd: true
    }
  };

  let config = DEFAULT_CONFIG;
  let initialized = false;
  let interstitialReady = false;
  let interstitialLoading = false;
  let lastInterstitialAt = 0;

  function getAdMobPlugin() {
    if (window.Capacitor && window.Capacitor.isNativePlatform && window.Capacitor.isNativePlatform()) {
      return (window.Capacitor.Plugins && window.Capacitor.Plugins.AdMob) || null;
    }
    return null;
  }

  async function loadConfig() {
    try {
      const resp = await fetch('admob.config.json', { cache: 'no-store' });
      if (resp.ok) {
        const parsed = await resp.json();
        config = Object.assign({}, DEFAULT_CONFIG, parsed);
      }
    } catch (_) {
      config = DEFAULT_CONFIG;
    }
  }

  async function prepareInterstitial(AdMob) {
    if (!AdMob || interstitialLoading || interstitialReady) return;
    interstitialLoading = true;
    try {
      await AdMob.prepareInterstitial({
        adId: config.android.interstitialId,
        isTesting: Boolean(config.isTesting)
      });
      interstitialReady = true;
    } catch (_) {
      interstitialReady = false;
    } finally {
      interstitialLoading = false;
    }
  }

  async function showBanner(AdMob) {
    try {
      await AdMob.showBanner({
        adId: config.android.bannerId,
        adSize: 'ADAPTIVE_BANNER',
        position: 'BOTTOM_CENTER',
        margin: 0,
        isTesting: Boolean(config.isTesting)
      });
      document.body.classList.add('has-admob-banner');
    } catch (_) {
      document.body.classList.remove('has-admob-banner');
    }
  }

  async function maybeShowInterstitial(force) {
    const AdMob = getAdMobPlugin();
    if (!AdMob || !initialized) return false;
    const now = Date.now();
    const cooldownMs = (config.interstitial.cooldownSeconds || 90) * 1000;
    if (!force && now - lastInterstitialAt < cooldownMs) {
      return false;
    }
    if (!interstitialReady) {
      prepareInterstitial(AdMob);
      return false;
    }
    try {
      interstitialReady = false;
      lastInterstitialAt = now;
      await AdMob.showInterstitial();
      setTimeout(() => prepareInterstitial(AdMob), 1500);
      return true;
    } catch (_) {
      setTimeout(() => prepareInterstitial(AdMob), 5000);
      return false;
    }
  }

  async function init() {
    const AdMob = getAdMobPlugin();
    if (!AdMob) {
      return; // Running in regular web browser — no native AdMob
    }
    await loadConfig();
    try {
      await AdMob.initialize({
        initializeForTesting: Boolean(config.isTesting)
      });
      initialized = true;
      await showBanner(AdMob);
      await prepareInterstitial(AdMob);
    } catch (_) {
      initialized = false;
    }
  }

  window.ApocalypsisAds = {
    onBattleComplete: function () {
      if (config.interstitial && config.interstitial.showAfterBattle) {
        maybeShowInterstitial(false);
      }
    },
    onWatchComplete: function (watchNumber) {
      const interval = (config.interstitial && config.interstitial.watchInterval) || 4;
      if (watchNumber && watchNumber > 1 && watchNumber % interval === 0) {
        maybeShowInterstitial(false);
      }
    },
    onCampaignEnd: function () {
      if (config.interstitial && config.interstitial.showOnCampaignEnd) {
        maybeShowInterstitial(true);
      }
    }
  };

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init, { once: true });
  } else {
    init();
  }
})();
