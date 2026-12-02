import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../services/oc_database.dart';
import '../services/rating_service.dart';
import '../theme/app_theme.dart';
import '../widgets/exported_image.dart';
import 'home_screen.dart';
import 'my_oc_screen.dart';
import 'select_character_screen.dart';

class SaveScreen extends StatefulWidget {
  final int characterId;
  final String imagePath;

  const SaveScreen({
    super.key,
    required this.characterId,
    required this.imagePath,
  });

  @override
  State<SaveScreen> createState() => _SaveScreenState();
}

class _SaveScreenState extends State<SaveScreen> {
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _loadFavorite();
    RatingService.instance.maybePromptAfterSave();
  }

  Future<void> _loadFavorite() async {
    final char = await OcDatabase.instance.getById(widget.characterId);
    if (char != null && mounted) {
      setState(() => _isFavorite = char.isFavorite);
    }
  }

  Future<void> _toggleFavorite() async {
    final next = !_isFavorite;
    await OcDatabase.instance.toggleFavorite(widget.characterId, next);
    if (mounted) setState(() => _isFavorite = next);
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
                        onPressed: () => Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const HomeScreen()),
                          (_) => false,
                        ),
                        icon: const Icon(Icons.home_rounded),
                      ),
                      const Expanded(
                        child: Text(
                          'Saved Successfully!',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton.filled(
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.textDark,
                        ),
                        onPressed: () => SharePlus.instance.share(
                          ShareParams(
                            files: [XFile(widget.imagePath)],
                            text: 'Check out my OC Avatar!',
                          ),
                        ),
                        icon: const Icon(Icons.share_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Stack(
                      children: [
                        Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: AppColors.darkBorder,
                              width: 1.5,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: AppColors.darkBorder,
                                offset: Offset(3, 4),
                              ),
                            ],
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: ExportedImage(
                            path: widget.imagePath,
                            fit: BoxFit.contain,
                          ),
                        ),
                        Positioned(
                          right: 12,
                          top: 12,
                          child: GestureDetector(
                            onTap: _toggleFavorite,
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.darkBorder),
                              ),
                              child: Icon(
                                _isFavorite
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                color: _isFavorite
                                    ? AppColors.danger
                                    : AppColors.textDark,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: CartoonButton(
                          label: 'My Album',
                          backgroundColor: Colors.white,
                          textColor: AppColors.textDark,
                          onTap: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MyOcScreen(),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CartoonButton(
                          label: 'Create New',
                          onTap: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SelectCharacterScreen(),
                            ),
                          ),
                        ),
                      ),
                    ],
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
