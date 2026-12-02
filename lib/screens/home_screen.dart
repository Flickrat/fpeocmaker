import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import '../services/ad_service.dart';
import '../theme/app_theme.dart';
import 'challenge/challenge_list_screen.dart';
import 'my_oc_screen.dart';
import 'select_character_screen.dart';
import 'setting_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/bg_activity.png', fit: BoxFit.cover),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 6),
                  _HomeTitleBanner(),
                  const SizedBox(height: 16),
                  _HomeFeatureCard(
                    imageAsset: 'assets/images/img_home_1.png',
                    title: l10n.ocMaker,
                    titleAlignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 22),
                    fontSize: 21,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SelectCharacterScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _HomeFeatureCard(
                    imageAsset: 'assets/images/img_home_2.png',
                    title: l10n.challenge,
                    titleAlignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 26),
                    fontSize: 25,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ChallengeListScreen(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _HomeFeatureCard(
                          imageAsset: 'assets/images/img_home_3.png',
                          title: l10n.myOc,
                          titleAlignment: Alignment.bottomCenter,
                          padding: const EdgeInsets.only(bottom: 14),
                          fontSize: 20,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MyOcScreen(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _HomeFeatureCard(
                          imageAsset: 'assets/images/img_home_4.png',
                          title: l10n.setting,
                          titleAlignment: Alignment.bottomCenter,
                          padding: const EdgeInsets.only(bottom: 14),
                          fontSize: 20,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SettingScreen(),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Center(child: CasBannerAdView()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeTitleBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.lightOrange,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.darkBorder, width: 2),
        boxShadow: const [
          BoxShadow(color: AppColors.darkBorder, offset: Offset(3, 4)),
        ],
      ),
      child: const Column(
        children: [
          OutlinedStrokeText(
            text: 'AVATAR CREATOR',
            fontSize: 24,
            strokeWidth: 5,
          ),
          SizedBox(height: 2),
          OutlinedStrokeText(
            text: 'FPE OC MAKER',
            fontSize: 28,
            strokeWidth: 5.5,
          ),
        ],
      ),
    );
  }
}

class _HomeFeatureCard extends StatelessWidget {
  final String imageAsset;
  final String title;
  final Alignment titleAlignment;
  final EdgeInsetsGeometry padding;
  final double fontSize;
  final VoidCallback onTap;

  const _HomeFeatureCard({
    required this.imageAsset,
    required this.title,
    required this.titleAlignment,
    required this.padding,
    required this.fontSize,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        alignment: titleAlignment,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              imageAsset,
              width: double.infinity,
              fit: BoxFit.fitWidth,
            ),
          ),
          Padding(
            padding: padding,
            child: OutlinedStrokeText(
              text: title,
              fontSize: fontSize,
              strokeWidth: 4.5,
            ),
          ),
        ],
      ),
    );
  }
}
