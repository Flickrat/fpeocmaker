import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../models/models.dart';
import '../../services/oc_database.dart';
import '../../theme/app_theme.dart';
import '../../widgets/exported_image.dart';
import '../home_screen.dart';
import 'challenge_list_screen.dart';

class ChallengeResultScreen extends StatefulWidget {
  final ChallengeModel challenge;
  final String imagePath;
  final int elapsedSeconds;

  const ChallengeResultScreen({
    super.key,
    required this.challenge,
    required this.imagePath,
    required this.elapsedSeconds,
  });

  @override
  State<ChallengeResultScreen> createState() => _ChallengeResultScreenState();
}

class _ChallengeResultScreenState extends State<ChallengeResultScreen> {
  bool _saved = false;

  int get _score {
    final ratio = 1.0 -
        (widget.elapsedSeconds / widget.challenge.timeLimitSeconds)
            .clamp(0.0, 1.0);
    return (70 + (ratio * 30)).round().clamp(60, 100);
  }

  Future<void> _saveToAlbum() async {
    if (_saved) return;
    await OcDatabase.instance.insertCharacter(
      OcCharacter(
        imagePath: widget.imagePath,
        isFavorite: false,
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    if (!mounted) return;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saved to My OC Album!')),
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
                        onPressed: () => Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (_) => const HomeScreen()),
                          (_) => false,
                        ),
                        icon: const Icon(Icons.home_rounded),
                      ),
                      const Expanded(
                        child: Text(
                          'Challenge Complete!',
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
                            text: 'I scored $_score% in the ${widget.challenge.name} OC Challenge!',
                          ),
                        ),
                        icon: const Icon(Icons.share_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.lightOrange,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.darkBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Text(
                          'Score: $_score%',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryOrange,
                          ),
                        ),
                        Text(
                          'Time: ${widget.elapsedSeconds}s',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.darkBorder,
                          width: 1.5,
                        ),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: ExportedImage(
                        path: widget.imagePath,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: CartoonButton(
                          label: _saved ? 'Saved' : 'Save OC',
                          backgroundColor:
                              _saved ? Colors.grey.shade300 : Colors.white,
                          textColor: AppColors.textDark,
                          onTap: _saved ? null : _saveToAlbum,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: CartoonButton(
                          label: 'New Challenge',
                          onTap: () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ChallengeListScreen(),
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
