import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
import 'screens/splash_screen.dart';
import 'services/ad_service.dart';
import 'services/settings_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SettingsService.instance.load();
  AdService.instance.init();
  runApp(const OcAvatarMakerApp());
}

class OcAvatarMakerApp extends StatelessWidget {
  const OcAvatarMakerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: SettingsService.instance,
      builder: (_, _) => MaterialApp(
        title: 'Avatar Creator: FPE OC Maker',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        locale: SettingsService.instance.locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const SplashScreen(),
      ),
    );
  }
}
