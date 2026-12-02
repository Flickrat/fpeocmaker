import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App Store-compliant rating helper using Apple's native SKStoreReviewController
/// (`in_app_review`). Never gates features, rewards, or pre-filters sentiment.
class RatingService {
  RatingService._();
  static final RatingService instance = RatingService._();

  static const String appStoreId = '6841668440';
  static const String _saveCountKey = 'oc_save_count';
  static const String _lastPromptMsKey = 'last_review_prompt_ms';

  /// Triggers the native OS in-app review dialog after a user saves an OC
  /// (starting from the 2nd save, throttled to at most once every 30 days).
  Future<void> maybePromptAfterSave() async {
    if (kIsWeb) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final saves = (prefs.getInt(_saveCountKey) ?? 0) + 1;
      await prefs.setInt(_saveCountKey, saves);
      if (saves < 2) return;

      final lastMs = prefs.getInt(_lastPromptMsKey) ?? 0;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      const thirtyDaysMs = 30 * 24 * 60 * 60 * 1000;
      if (nowMs - lastMs < thirtyDaysMs) return;

      final review = InAppReview.instance;
      if (await review.isAvailable()) {
        await prefs.setInt(_lastPromptMsKey, nowMs);
        await review.requestReview();
      }
    } catch (_) {}
  }

  /// Opens the App Store review page directly when the user taps "Rate Us".
  Future<void> openStoreReview() async {
    if (kIsWeb) return;
    try {
      await InAppReview.instance.openStoreListing(appStoreId: appStoreId);
    } catch (_) {}
  }
}
