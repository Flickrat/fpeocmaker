import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../data/character_data_service.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/canvas_exporter.dart';
import '../widgets/character_canvas.dart';
import '../widgets/network_image_fallback.dart';
import 'sticker_screen.dart';

class CreateCharacterScreen extends StatefulWidget {
  final String templateId;
  final ChallengeModel? challenge;
  final void Function(String imagePath, int elapsedSeconds)? onChallengeComplete;

  const CreateCharacterScreen({
    super.key,
    required this.templateId,
    this.challenge,
    this.onChallengeComplete,
  });

  @override
  State<CreateCharacterScreen> createState() => _CreateCharacterScreenState();
}

class _CreateCharacterScreenState extends State<CreateCharacterScreen> {
  final GlobalKey _canvasKey = GlobalKey();
  late final List<BodyCategory> _categories;
  late BodyCategory _selectedCategory;

  Map<BodyPartType, BodyItem?> _selectedParts = {};
  final Map<BodyPartType, int> _selectedColorIndex = {};
  final Map<BodyPartType, Color?> _customTints = {};

  final List<Map<BodyPartType, BodyItem?>> _undoStack = [];
  final List<Map<BodyPartType, BodyItem?>> _redoStack = [];

  bool _isFlipped = false;
  bool _isPreviewMode = false;
  bool _isExporting = false;

  // Challenge timer state
  Timer? _timer;
  int _remainingSeconds = 120;

  @override
  void initState() {
    super.initState();
    _categories = CharacterDataService.categoriesFor(widget.templateId);
    _selectedCategory = _categories.first;
    _initDefaults();

    if (widget.challenge != null) {
      _remainingSeconds = widget.challenge!.timeLimitSeconds;
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        if (_remainingSeconds <= 1) {
          t.cancel();
          setState(() => _remainingSeconds = 0);
          _finishChallenge();
        } else {
          setState(() => _remainingSeconds--);
        }
      });
    }
  }

  void _initDefaults() {
    final defaults = <BodyPartType, BodyItem?>{};
    // Select base body/face by default so the canvas starts with a character
    if (widget.templateId == '1') {
      defaults[BodyPartType.FACE] =
          CharacterDataService.itemsFor(BodyPartType.FACE, '1').firstOrNull;
      defaults[BodyPartType.EYEBROWS] =
          CharacterDataService.itemsFor(BodyPartType.EYEBROWS, '1').firstOrNull;
      defaults[BodyPartType.MOUTH] =
          CharacterDataService.itemsFor(BodyPartType.MOUTH, '1').firstOrNull;
      defaults[BodyPartType.EYE_LEFT_IRIS] =
          CharacterDataService.itemsFor(BodyPartType.EYE_LEFT_IRIS, '1').firstOrNull;
      defaults[BodyPartType.EYE_RIGHT_IRIS] =
          CharacterDataService.itemsFor(BodyPartType.EYE_RIGHT_IRIS, '1').firstOrNull;
      defaults[BodyPartType.HAIR_FRONT] =
          CharacterDataService.itemsFor(BodyPartType.HAIR_FRONT, '1').firstOrNull;
      defaults[BodyPartType.SHIRT] =
          CharacterDataService.itemsFor(BodyPartType.SHIRT, '1').firstOrNull;
    } else if (widget.templateId == '2') {
      defaults[BodyPartType.BODY] =
          CharacterDataService.itemsFor(BodyPartType.BODY, '2').firstOrNull;
      defaults[BodyPartType.EYE] =
          CharacterDataService.itemsFor(BodyPartType.EYE, '2').firstOrNull;
      defaults[BodyPartType.MOUTH] =
          CharacterDataService.itemsFor(BodyPartType.MOUTH, '2').firstOrNull;
      defaults[BodyPartType.HAIR_1] =
          CharacterDataService.itemsFor(BodyPartType.HAIR_1, '2').firstOrNull;
      defaults[BodyPartType.TOPS] =
          CharacterDataService.itemsFor(BodyPartType.TOPS, '2').firstOrNull;
    } else {
      defaults[BodyPartType.BODY] =
          CharacterDataService.itemsFor(BodyPartType.BODY, '3').firstOrNull;
      defaults[BodyPartType.HEAD_CAT] =
          CharacterDataService.itemsFor(BodyPartType.HEAD_CAT, '3').firstOrNull;
      defaults[BodyPartType.SHIRT] =
          CharacterDataService.itemsFor(BodyPartType.SHIRT, '3').firstOrNull;
    }
    _selectedParts = defaults;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _pushUndo() {
    _undoStack.add(Map<BodyPartType, BodyItem?>.from(_selectedParts));
    _redoStack.clear();
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    setState(() {
      _redoStack.add(Map<BodyPartType, BodyItem?>.from(_selectedParts));
      _selectedParts = _undoStack.removeLast();
    });
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    setState(() {
      _undoStack.add(Map<BodyPartType, BodyItem?>.from(_selectedParts));
      _selectedParts = _redoStack.removeLast();
    });
  }

  int get _currentHandIndex =>
      _selectedParts[BodyPartType.HAND]?.typeIndex ?? 1;

  void _selectItem(BodyItem item) {
    _pushUndo();
    final part = item.categoryType;
    final colorIdx = _selectedColorIndex[part] ?? 1;
    final (detail, fallback) = CharacterDataService.detailUrls(
      part,
      widget.templateId,
      item.typeIndex,
      colorIndex: colorIdx,
      handIndex: part == BodyPartType.HAND ? item.typeIndex : _currentHandIndex,
    );
    final updated = item.copyWithDetail(
      detailUrl: detail,
      fallbackDetailUrl: fallback,
    );

    setState(() {
      if (widget.templateId == '3' &&
          CharacterDataService.exclusiveHeadParts.contains(part)) {
        for (final h in CharacterDataService.exclusiveHeadParts) {
          if (h != part) _selectedParts[h] = null;
        }
      }
      _selectedParts[part] = updated;

      // Update hand items if hand changed in template 3
      if (widget.templateId == '3' && part == BodyPartType.HAND) {
        for (final handItemPart in [
          BodyPartType.HAND_ITEM,
          BodyPartType.HAND_ITEM_2,
        ]) {
          final existing = _selectedParts[handItemPart];
          if (existing != null) {
            final (hd, hfb) = CharacterDataService.detailUrls(
              handItemPart,
              '3',
              existing.typeIndex,
              handIndex: item.typeIndex,
            );
            _selectedParts[handItemPart] =
                existing.copyWithDetail(detailUrl: hd, fallbackDetailUrl: hfb);
          }
        }
      }
    });
  }

  void _clearCurrentCategory() {
    final part = _selectedCategory.type;
    if (_selectedParts[part] == null) return;
    _pushUndo();
    setState(() => _selectedParts[part] = null);
  }

  void _selectColorIndex(int colorIndex) {
    final part = _selectedCategory.type;
    setState(() {
      _selectedColorIndex[part] = colorIndex;
      _customTints[part] = null;
      final existing = _selectedParts[part];
      if (existing != null) {
        final (detail, fallback) = CharacterDataService.detailUrls(
          part,
          widget.templateId,
          existing.typeIndex,
          colorIndex: colorIndex,
          handIndex: _currentHandIndex,
        );
        _selectedParts[part] =
            existing.copyWithDetail(detailUrl: detail, fallbackDetailUrl: fallback);
      }
    });
  }

  void _randomizeCategory() {
    final part = _selectedCategory.type;
    final colorIdx = _selectedColorIndex[part] ?? 1;
    final items = CharacterDataService.itemsFor(
      part,
      widget.templateId,
      colorIndex: colorIdx,
      handIndex: _currentHandIndex,
    );
    if (items.isEmpty) return;
    _selectItem(items[Random().nextInt(items.length)]);
  }

  void _randomizeAll() {
    _pushUndo();
    final rng = Random();
    final next = <BodyPartType, BodyItem?>{};
    for (final cat in _categories) {
      if (cat.type == BodyPartType.BACKGROUND) continue;
      if (widget.templateId == '3' &&
          CharacterDataService.exclusiveHeadParts.contains(cat.type) &&
          cat.type != BodyPartType.HEAD_CAT) {
        continue;
      }
      final items = CharacterDataService.itemsFor(
        cat.type,
        widget.templateId,
        colorIndex: _selectedColorIndex[cat.type] ?? 1,
      );
      if (items.isNotEmpty) {
        next[cat.type] = items[rng.nextInt(items.length)];
      }
    }
    setState(() => _selectedParts = next);
  }

  void _resetAll() {
    _pushUndo();
    setState(() {
      _selectedParts = {};
      _customTints.clear();
      _isFlipped = false;
      _initDefaults();
    });
  }

  void _openColorPickerDialog() {
    final part = _selectedCategory.type;
    Color pickerColor = _customTints[part] ?? AppColors.primaryOrange;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tint Color'),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: pickerColor,
            onColorChanged: (c) => pickerColor = c,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() => _customTints[part] = null);
              Navigator.pop(ctx);
            },
            child: const Text('Clear'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() => _customTints[part] = pickerColor);
              Navigator.pop(ctx);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _showTargetDialog() {
    final challenge = widget.challenge;
    if (challenge == null) return;
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Target: ${challenge.name}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(challenge.imageAsset, height: 280),
              ),
              const SizedBox(height: 12),
              CartoonButton(
                label: 'Got it!',
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _goNext() async {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    try {
      final path = await CanvasExporter.exportBoundaryToPng(
        _canvasKey,
        prefix: 'char_${widget.templateId}',
      );
      if (!mounted || path == null) return;
      if (widget.challenge != null && widget.onChallengeComplete != null) {
        _timer?.cancel();
        final elapsed = widget.challenge!.timeLimitSeconds - _remainingSeconds;
        widget.onChallengeComplete!(path, elapsed);
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => StickerScreen(
              characterImagePath: path,
              templateId: widget.templateId,
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _finishChallenge() => _goNext();

  @override
  Widget build(BuildContext context) {
    final activePart = _selectedCategory.type;
    final activeColorIdx = _selectedColorIndex[activePart] ?? 1;
    final items = CharacterDataService.itemsFor(
      activePart,
      widget.templateId,
      colorIndex: activeColorIdx,
      handIndex: _currentHandIndex,
    );
    final colors = CharacterDataService.colorsFor(activePart, widget.templateId);
    final selectedItemId = _selectedParts[activePart]?.id;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/bg_activity.png', fit: BoxFit.cover),
          SafeArea(
            child: Column(
              children: [
                if (!_isPreviewMode) _buildTopBar(),
                Expanded(
                  child: Stack(
                    children: [
                      Center(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: Container(
                            margin: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.75),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: AppColors.darkBorder,
                                width: 1.5,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: CharacterCanvas(
                              templateId: widget.templateId,
                              selectedParts: _selectedParts,
                              colorTints: _customTints,
                              isFlipped: _isFlipped,
                              repaintKey: _canvasKey,
                            ),
                          ),
                        ),
                      ),
                      if (!_isPreviewMode)
                        Positioned(
                          right: 16,
                          top: 16,
                          child: Column(
                            children: [
                              _ToolIconBtn(
                                icon: Icons.flip_rounded,
                                tooltip: 'Flip',
                                onTap: () =>
                                    setState(() => _isFlipped = !_isFlipped),
                              ),
                              const SizedBox(height: 8),
                              _ToolIconBtn(
                                icon: Icons.casino_rounded,
                                tooltip: 'Random All',
                                onTap: _randomizeAll,
                              ),
                              const SizedBox(height: 8),
                              _ToolIconBtn(
                                icon: Icons.refresh_rounded,
                                tooltip: 'Reset',
                                onTap: _resetAll,
                              ),
                              const SizedBox(height: 8),
                              _ToolIconBtn(
                                icon: Icons.visibility_rounded,
                                tooltip: 'Preview',
                                onTap: () =>
                                    setState(() => _isPreviewMode = true),
                              ),
                              if (widget.challenge != null) ...[
                                const SizedBox(height: 8),
                                _ToolIconBtn(
                                  icon: Icons.image_search_rounded,
                                  tooltip: 'View Target',
                                  onTap: _showTargetDialog,
                                ),
                              ],
                            ],
                          ),
                        ),
                      if (_isPreviewMode)
                        Positioned(
                          right: 16,
                          top: 16,
                          child: _ToolIconBtn(
                            icon: Icons.close_rounded,
                            tooltip: 'Exit Preview',
                            onTap: () => setState(() => _isPreviewMode = false),
                          ),
                        ),
                    ],
                  ),
                ),
                if (!_isPreviewMode) ...[
                  if (colors.isNotEmpty) _buildColorBar(colors, activeColorIdx),
                  _buildToolsAndCategoriesBar(),
                  _buildItemGrid(items, selectedItemId),
                ],
              ],
            ),
          ),
          if (_isExporting)
            Container(
              color: Colors.black38,
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.primaryOrange),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          _ToolIconBtn(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Back',
            onTap: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          _ToolIconBtn(
            icon: Icons.undo_rounded,
            tooltip: 'Undo',
            enabled: _undoStack.isNotEmpty,
            onTap: _undo,
          ),
          const SizedBox(width: 6),
          _ToolIconBtn(
            icon: Icons.redo_rounded,
            tooltip: 'Redo',
            enabled: _redoStack.isNotEmpty,
            onTap: _redo,
          ),
          const Spacer(),
          if (widget.challenge != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: _remainingSeconds <= 15
                    ? AppColors.danger
                    : AppColors.darkBorder,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.timer_rounded, color: Colors.white, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    '${_remainingSeconds}s',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
          ],
          CartoonButton(
            label: widget.challenge != null ? 'Finished' : 'Next',
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            onTap: _goNext,
          ),
        ],
      ),
    );
  }

  Widget _buildColorBar(List<ColorOption> colors, int activeColorIdx) {
    return Container(
      height: 48,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.darkBorder, width: 1.2),
      ),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: colors.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (_, idx) {
          final c = colors[idx];
          final selected = c.index == activeColorIdx;
          return GestureDetector(
            onTap: () => _selectColorIndex(c.index),
            child: Container(
              width: 34,
              height: 34,
              margin: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.primaryOrange : AppColors.darkBorder,
                  width: selected ? 3 : 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: NetworkImageWithFallback(
                primaryUrl: c.swatchUrl,
                fit: BoxFit.cover,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildToolsAndCategoriesBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          SizedBox(
            height: 54,
            child: Row(
              children: [
                const SizedBox(width: 8),
                _ToolIconBtn(
                  icon: Icons.block_rounded,
                  tooltip: 'None',
                  onTap: _clearCurrentCategory,
                ),
                const SizedBox(width: 6),
                _ToolIconBtn(
                  icon: Icons.shuffle_rounded,
                  tooltip: 'Random Category',
                  onTap: _randomizeCategory,
                ),
                const SizedBox(width: 6),
                _ToolIconBtn(
                  icon: Icons.palette_rounded,
                  tooltip: 'Tint Color',
                  onTap: _openColorPickerDialog,
                ),
                const VerticalDivider(width: 16),
                Expanded(
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, idx) {
                      final cat = _categories[idx];
                      final isSelected = cat.id == _selectedCategory.id;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategory = cat),
                        child: Container(
                          width: 52,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppColors.lightOrange
                                : AppColors.bgCream,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primaryOrange
                                  : Colors.grey.shade300,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: NetworkImageWithFallback(
                            primaryUrl: cat.iconUrl,
                            fit: BoxFit.contain,
                            errorWidget: Center(
                              child: Text(
                                cat.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 9),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemGrid(List<BodyItem> items, String? selectedItemId) {
    return Container(
      height: 190,
      color: Colors.white,
      child: GridView.builder(
        padding: const EdgeInsets.all(10),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: items.length,
        itemBuilder: (_, idx) {
          final item = items[idx];
          final isSelected = item.id == selectedItemId;
          return GestureDetector(
            onTap: () => _selectItem(item),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.lightOrange : AppColors.bgCream,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryOrange
                      : Colors.grey.shade300,
                  width: isSelected ? 2.5 : 1,
                ),
              ),
              child: NetworkImageWithFallback(
                primaryUrl: item.thumbnailUrl,
                fallbackUrl: item.fallbackThumbnailUrl,
                fit: BoxFit.contain,
                placeholder: const Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ToolIconBtn extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool enabled;

  const _ToolIconBtn({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: Opacity(
          opacity: enabled ? 1.0 : 0.4,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.darkBorder, width: 1.4),
              boxShadow: const [
                BoxShadow(color: AppColors.darkBorder, offset: Offset(1, 2)),
              ],
            ),
            child: Icon(icon, size: 20, color: AppColors.textDark),
          ),
        ),
      ),
    );
  }
}
