import 'dart:io';
import 'package:clever_ads_solutions/clever_ads_solutions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages CAS.AI initialization, banner ads, and rewarded video unlocks
/// on iOS/Android. Safely no-ops on Web/Desktop/Test environments.
class AdService {
  AdService._();
  static final AdService instance = AdService._();

  // CAS ID matches your iOS bundle ID (`fpe.ocmaker`) or App Store ID (`6841668440`) in https://cas.ai
  static const String appStoreId = '6841668440';
  static const String _iosCasId = 'fpe.ocmaker';
  static const String _androidCasId = 'fpe.ocmaker';
  static const String _unlockedTemplatesKey = 'unlocked_templates_v1';
  static const String _unlockedStickersKey = 'unlocked_stickers_v1';

  bool _initialized = false;
  CASRewarded? _rewardedAd;

  bool get isSupported =>
      !kIsWeb && (Platform.isIOS || Platform.isAndroid);

  String get _activeCasId => Platform.isIOS ? _iosCasId : _androidCasId;

  Future<void> init() async {
    if (_initialized || !isSupported) return;
    _initialized = true;
    try {
      await CASMobileAds.initialize(
        casId: _activeCasId,
        showConsentFormIfRequired: true,
        forceTestAds: kDebugMode,
      );
      _loadRewardedAd();
    } catch (_) {
      // Do not block app startup if ad initialization fails
    }
  }

  void _loadRewardedAd() {
    if (!isSupported) return;
    _rewardedAd = CASRewarded.createAndLoad(
      casId: _activeCasId,
      autoReload: true,
      extraFillByInterstitialAd: true,
    );
  }

  /// Shows a CAS.AI Rewarded Video Ad and invokes [onRewarded] when earned.
  Future<void> showRewardedAd({
    required VoidCallback onRewarded,
    VoidCallback? onNotReady,
  }) async {
    if (!isSupported) {
      // On Web/Desktop debug preview, grant reward directly so UI can be tested.
      onRewarded();
      return;
    }

    final ad = _rewardedAd;
    if (ad == null || !(await ad.isLoaded())) {
      await ad?.load();
      onNotReady?.call();
      return;
    }

    var earned = false;
    ad.onUserEarnedReward = (_) {
      earned = true;
    };
    ad.onAdDismissed = (_) {
      if (earned) {
        onRewarded();
      }
    };
    ad.onAdFailedToShow = (_, _) {
      onNotReady?.call();
    };
    await ad.show();
  }

  Future<bool> isTemplateUnlocked(String templateId) async {
    // Template 1 is free by default; templates 2 & 3 unlock via rewarded ad.
    if (templateId == '1') return true;
    final prefs = await SharedPreferences.getInstance();
    final unlocked = prefs.getStringList(_unlockedTemplatesKey) ?? const [];
    return unlocked.contains(templateId);
  }

  Future<void> unlockTemplate(String templateId) async {
    final prefs = await SharedPreferences.getInstance();
    final unlocked =
        (prefs.getStringList(_unlockedTemplatesKey) ?? const []).toSet();
    unlocked.add(templateId);
    await prefs.setStringList(_unlockedTemplatesKey, unlocked.toList());
  }

  Future<bool> isStickerUnlocked(int stickerId, int vip) async {
    if (vip == 0) return true;
    final prefs = await SharedPreferences.getInstance();
    final unlocked = prefs.getStringList(_unlockedStickersKey) ?? const [];
    return unlocked.contains(stickerId.toString());
  }

  Future<void> unlockSticker(int stickerId) async {
    final prefs = await SharedPreferences.getInstance();
    final unlocked =
        (prefs.getStringList(_unlockedStickersKey) ?? const []).toSet();
    unlocked.add(stickerId.toString());
    await prefs.setStringList(_unlockedStickersKey, unlocked.toList());
  }
}

class CasBannerAdView extends StatelessWidget {
  const CasBannerAdView({super.key});

  @override
  Widget build(BuildContext context) {
    if (!AdService.instance.isSupported) {
      return const SizedBox.shrink();
    }
    return BannerWidget(
      casId: AdService.instance._activeCasId,
      size: AdSize.banner,
    );
  }
}
