import 'package:flutter/material.dart';
import '../data/character_data_service.dart';
import '../l10n/app_localizations.dart';
import '../services/ad_service.dart';
import '../theme/app_theme.dart';
import 'create_character_screen.dart';

class SelectCharacterScreen extends StatefulWidget {
  const SelectCharacterScreen({super.key});

  @override
  State<SelectCharacterScreen> createState() => _SelectCharacterScreenState();
}

class _SelectCharacterScreenState extends State<SelectCharacterScreen> {
  late final PageController _pageController;
  int _currentIndex = 0;
  final Map<String, bool> _unlocked = {'1': true};

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.78);
    _loadUnlockStatus();
  }

  Future<void> _loadUnlockStatus() async {
    for (final t in CharacterDataService.templates) {
      final ok = await AdService.instance.isTemplateUnlocked(t.id);
      if (mounted) {
        setState(() => _unlocked[t.id] = ok);
      }
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final templates = CharacterDataService.templates;
    final l10n = context.l10n;
    final currentTemplate = templates[_currentIndex];
    final currentUnlocked = _unlocked[currentTemplate.id] ?? false;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/bg_activity.png', fit: BoxFit.cover),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      _BackCircleButton(onTap: () => Navigator.pop(context)),
                      Expanded(
                        child: Text(
                          l10n.selectCharacter,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: 42),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: templates.length,
                    onPageChanged: (idx) => setState(() => _currentIndex = idx),
                    itemBuilder: (context, index) {
                      final template = templates[index];
                      final isSelected = index == _currentIndex;
                      final isUnlocked = _unlocked[template.id] ?? false;

                      return AnimatedScale(
                        scale: isSelected ? 1.0 : 0.88,
                        duration: const Duration(milliseconds: 220),
                        child: GestureDetector(
                          onTap: () {
                            if (!isSelected) {
                              _pageController.animateToPage(
                                index,
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.easeOut,
                              );
                            } else {
                              _handleTemplateTap(template.id);
                            }
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryOrange
                                    : AppColors.darkBorder,
                                width: isSelected ? 3 : 1.5,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: AppColors.darkBorder,
                                  offset: Offset(3, 4),
                                ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                Column(
                                  children: [
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: ColorFiltered(
                                          colorFilter: isUnlocked
                                              ? const ColorFilter.mode(
                                                  Colors.transparent,
                                                  BlendMode.dst,
                                                )
                                              : const ColorFilter.mode(
                                                  Colors.black26,
                                                  BlendMode.srcATop,
                                                ),
                                          child: Image.asset(
                                            template.imageAsset,
                                            fit: BoxFit.contain,
                                          ),
                                        ),
                                      ),
                                    ),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppColors.lightOrange
                                            : AppColors.bgCream,
                                        borderRadius:
                                            const BorderRadius.vertical(
                                          bottom: Radius.circular(21),
                                        ),
                                      ),
                                      child: Text(
                                        template.name,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (!isUnlocked)
                                  Positioned(
                                    right: 12,
                                    top: 12,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryOrange,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: AppColors.darkBorder,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.play_circle_filled_rounded,
                                            color: Colors.white,
                                            size: 16,
                                          ),
                                          SizedBox(width: 4),
                                          Text(
                                            'AD',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    templates.length,
                    (i) => Container(
                      width: i == _currentIndex ? 22 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: i == _currentIndex
                            ? AppColors.primaryOrange
                            : Colors.grey.shade400,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: CartoonButton(
                      label: currentUnlocked
                          ? l10n.useTemplate
                          : l10n.watchAdToUnlock,
                      leading: currentUnlocked
                          ? null
                          : const Icon(
                              Icons.play_circle_filled_rounded,
                              color: Colors.white,
                            ),
                      onTap: () => _handleTemplateTap(currentTemplate.id),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleTemplateTap(String templateId) async {
    if (_unlocked[templateId] ?? false) {
      _openCreator(templateId);
      return;
    }

    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.unlockCharacterTitle),
        content: Text(l10n.unlockCharacterDesc),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryOrange,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(l10n.watchAd),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await AdService.instance.showRewardedAd(
      onRewarded: () async {
        await AdService.instance.unlockTemplate(templateId);
        if (!mounted) return;
        setState(() => _unlocked[templateId] = true);
        _openCreator(templateId);
      },
      onNotReady: () {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.adNotReady)),
        );
      },
    );
  }

  void _openCreator(String templateId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateCharacterScreen(templateId: templateId),
      ),
    );
  }
}

class _BackCircleButton extends StatelessWidget {
  final VoidCallback onTap;
  const _BackCircleButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.darkBorder, width: 1.5),
          boxShadow: const [
            BoxShadow(color: AppColors.darkBorder, offset: Offset(1, 2)),
          ],
        ),
        child: const Icon(Icons.arrow_back_rounded, color: AppColors.textDark),
      ),
    );
  }
}
