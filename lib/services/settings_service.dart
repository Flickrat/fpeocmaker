import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'audio_service.dart';

class LanguageOption {
  final String code;
  final String name;
  final String flagEmoji;

  const LanguageOption({
    required this.code,
    required this.name,
    required this.flagEmoji,
  });
}

class SettingsService extends ChangeNotifier {
  SettingsService._();
  static final SettingsService instance = SettingsService._();

  static const _keySound = 'sound_enabled';
  static const _keyLanguage = 'app_language';

  bool _soundEnabled = true;
  String _languageCode = 'en';

  bool get soundEnabled => _soundEnabled;
  String get languageCode => _languageCode;
  Locale get locale => Locale(_languageCode);

  static const List<LanguageOption> supportedLanguages = [
    LanguageOption(code: 'en', name: 'English', flagEmoji: '🇺🇸'),
    LanguageOption(code: 'es', name: 'Español (LatAm)', flagEmoji: '🇲🇽'),
    LanguageOption(code: 'pt', name: 'Português (Brasil)', flagEmoji: '🇧🇷'),
    LanguageOption(code: 'ar', name: 'العربية (MENA)', flagEmoji: '🇸🇦'),
    LanguageOption(code: 'tr', name: 'Türkçe', flagEmoji: '🇹🇷'),
    LanguageOption(code: 'id', name: 'Bahasa Indonesia', flagEmoji: '🇮🇩'),
    LanguageOption(code: 'vi', name: 'Tiếng Việt', flagEmoji: '🇻🇳'),
    LanguageOption(code: 'th', name: 'ไทย', flagEmoji: '🇹🇭'),
    LanguageOption(code: 'ms', name: 'Bahasa Melayu', flagEmoji: '🇲🇾'),
    LanguageOption(code: 'fil', name: 'Filipino', flagEmoji: '🇵🇭'),
    LanguageOption(code: 'fr', name: 'Français', flagEmoji: '🇫🇷'),
    LanguageOption(code: 'de', name: 'Deutsch', flagEmoji: '🇩🇪'),
    LanguageOption(code: 'ja', name: '日本語', flagEmoji: '🇯🇵'),
    LanguageOption(code: 'ko', name: '한국어', flagEmoji: '🇰🇷'),
    LanguageOption(code: 'zh', name: '中文', flagEmoji: '🇨🇳'),
    LanguageOption(code: 'hi', name: 'हिन्दी', flagEmoji: '🇮🇳'),
  ];

  LanguageOption get currentLanguage => supportedLanguages.firstWhere(
        (l) => l.code == _languageCode,
        orElse: () => supportedLanguages.first,
      );

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _soundEnabled = prefs.getBool(_keySound) ?? true;
    _languageCode = prefs.getString(_keyLanguage) ?? 'en';
    await AudioService.instance.init(_soundEnabled);
    notifyListeners();
  }

  Future<void> setSoundEnabled(bool value) async {
    _soundEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySound, value);
    await AudioService.instance.setSoundEnabled(value);
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    _languageCode = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, code);
    notifyListeners();
  }
}
