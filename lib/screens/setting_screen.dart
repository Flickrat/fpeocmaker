import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../l10n/app_localizations.dart';
import '../services/rating_service.dart';
import '../services/settings_service.dart';
import '../theme/app_theme.dart';

class SettingScreen extends StatefulWidget {
  const SettingScreen({super.key});

  @override
  State<SettingScreen> createState() => _SettingScreenState();
}

class _SettingScreenState extends State<SettingScreen> {
  final _settings = SettingsService.instance;

  void _pickLanguage() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: SettingsService.supportedLanguages.length,
        itemBuilder: (_, idx) {
          final lang = SettingsService.supportedLanguages[idx];
          final selected = lang.code == _settings.languageCode;
          return ListTile(
            leading: Text(lang.flagEmoji, style: const TextStyle(fontSize: 24)),
            title: Text(lang.name),
            trailing: selected
                ? const Icon(Icons.check_circle, color: AppColors.primaryOrange)
                : null,
            onTap: () async {
              await _settings.setLanguage(lang.code);
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) setState(() {});
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/bg_activity.png', fit: BoxFit.cover),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.textDark,
                        ),
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      Expanded(
                        child: Text(
                          context.l10n.settings,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.darkBorder, width: 1.5),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.asset(
                            'assets/images/logo.png',
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Avatar Creator: FPE OC Maker',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              'Version 1.0.1 • App ID 6841668440',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(color: AppColors.darkBorder, width: 1.5),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: SwitchListTile(
                      secondary: const Icon(
                        Icons.music_note_rounded,
                        color: AppColors.primaryOrange,
                      ),
                      title: Text(
                        context.l10n.bgMusic,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                      activeThumbColor: AppColors.primaryOrange,
                      value: _settings.soundEnabled,
                      onChanged: (v) async {
                        await _settings.setSoundEnabled(v);
                        if (mounted) setState(() {});
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Material(
                    color: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: const BorderSide(color: AppColors.darkBorder, width: 1.5),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(
                            Icons.language_rounded,
                            color: AppColors.primaryOrange,
                          ),
                          title: Text(
                            context.l10n.language,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _settings.currentLanguage.name,
                                style: const TextStyle(color: AppColors.textMuted),
                              ),
                              const Icon(Icons.chevron_right_rounded),
                            ],
                          ),
                          onTap: _pickLanguage,
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(
                            Icons.share_rounded,
                            color: AppColors.primaryOrange,
                          ),
                          title: Text(
                            context.l10n.shareApp,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => SharePlus.instance.share(
                            ShareParams(
                              text: 'Create your own OC Avatar with Avatar Creator: FPE OC Maker!\nhttps://apps.apple.com/app/id6841668440',
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(
                            Icons.star_rounded,
                            color: AppColors.primaryOrange,
                          ),
                          title: Text(
                            context.l10n.rateUs,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => RatingService.instance.openStoreReview(),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(
                            Icons.privacy_tip_rounded,
                            color: AppColors.primaryOrange,
                          ),
                          title: Text(
                            context.l10n.privacyPolicy,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: const Text('Privacy Policy'),
                              content: const Text(
                                'Your OC creations and favorites are stored locally on your device.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('OK'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
