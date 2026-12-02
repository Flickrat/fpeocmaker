import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:image_picker/image_picker.dart';
import '../data/character_data_service.dart';
import '../data/sticker_api_service.dart';
import '../models/models.dart';
import '../services/oc_database.dart';
import '../theme/app_theme.dart';
import '../utils/canvas_exporter.dart';
import '../widgets/exported_image.dart';
import '../widgets/network_image_fallback.dart';
import 'save_screen.dart';

enum _DecorTab { background, sticker, bubble, text }

enum _BubbleShape { oval, ovalRight, rect, thought, shout, heart }

class _OverlayItem {
  final String id;
  final bool isText;
  final String? stickerUrl;
  final String? stickerFallbackUrl;
  final _BubbleShape? bubbleShape;
  String text;
  String fontFamily;
  Color textColor;
  bool bold;
  bool italic;
  bool underline;
  TextAlign align;
  Offset offset;
  double scale;
  bool flipped;

  _OverlayItem({
    required this.id,
    this.isText = false,
    this.stickerUrl,
    this.stickerFallbackUrl,
    this.bubbleShape,
    this.text = '',
    this.textColor = AppColors.textDark,
  })  : fontFamily = 'PoppinsMedium',
        bold = false,
        italic = false,
        underline = false,
        align = TextAlign.center,
        offset = const Offset(110, 110),
        scale = 1.0,
        flipped = false;
}

class StickerScreen extends StatefulWidget {
  final String characterImagePath;
  final String templateId;

  const StickerScreen({
    super.key,
    required this.characterImagePath,
    required this.templateId,
  });

  @override
  State<StickerScreen> createState() => _StickerScreenState();
}

class _StickerScreenState extends State<StickerScreen> {
  static const List<String> _fontFamilies = [
    'PoppinsMedium',
    'Comic',
    'Alger',
    'BackToBlack',
    'Bauhs93',
    'Bernhc',
    'Blessd',
    'Britanic',
    'BrushScript',
    'Castelar',
    'Elephant',
    'Forte',
    'Freehand',
    'HandyQuomte',
    'HoboStd',
    'Showg',
    'Stencil',
    'PersonalUse',
  ];

  final GlobalKey _canvasKey = GlobalKey();
  _DecorTab _activeTab = _DecorTab.background;

  String? _bgUrl;
  String? _bgFallbackUrl;
  String? _bgLocalPath;
  Color _bgColor = Colors.white;

  List<StickerModel> _apiStickers = const [];
  bool _loadingStickers = true;

  final List<_OverlayItem> _overlays = [];
  String? _selectedOverlayId;
  bool _isSaving = false;

  late final List<(String, String?)> _bgUrls;

  @override
  void initState() {
    super.initState();
    _bgUrls = CharacterDataService.backgroundsFor(widget.templateId);
    _loadStickers();
  }

  Future<void> _loadStickers() async {
    final list = await StickerApiService.fetchStickers(type: 'sticker');
    if (!mounted) return;
    setState(() {
      _apiStickers = list;
      _loadingStickers = false;
    });
  }

  _OverlayItem? get _selectedOverlay {
    if (_selectedOverlayId == null) return null;
    for (final item in _overlays) {
      if (item.id == _selectedOverlayId) return item;
    }
    return null;
  }

  void _addSticker(StickerModel sticker) {
    final id = 'stk_${DateTime.now().microsecondsSinceEpoch}';
    setState(() {
      _overlays.add(
        _OverlayItem(
          id: id,
          stickerUrl: sticker.imageUrl,
          stickerFallbackUrl: sticker.avatarUrl,
        ),
      );
      _selectedOverlayId = id;
    });
  }

  void _addBubble(_BubbleShape shape) {
    final id = 'bbl_${DateTime.now().microsecondsSinceEpoch}';
    setState(() {
      _overlays.add(
        _OverlayItem(
          id: id,
          bubbleShape: shape,
          text: 'Hello!',
        ),
      );
      _selectedOverlayId = id;
    });
    _editOverlayText(_overlays.last);
  }

  void _addText() {
    final id = 'txt_${DateTime.now().microsecondsSinceEpoch}';
    final item = _OverlayItem(
      id: id,
      isText: true,
      text: 'My OC',
      textColor: AppColors.primaryOrange,
    );
    setState(() {
      _overlays.add(item);
      _selectedOverlayId = id;
    });
    _editOverlayText(item);
  }

  Future<void> _editOverlayText(_OverlayItem item) async {
    final controller = TextEditingController(text: item.text);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Text'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Enter text...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Done'),
          ),
        ],
      ),
    );
    if (result != null && mounted) {
      setState(() => item.text = result);
    }
  }

  Future<void> _pickGalleryBg() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;
    setState(() {
      _bgLocalPath = picked.path;
      _bgUrl = null;
      _bgFallbackUrl = null;
    });
  }

  void _pickBgColor() {
    Color picked = _bgColor;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Background Color'),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: picked,
            onColorChanged: (c) => picked = c,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _bgColor = picked;
                _bgLocalPath = null;
                _bgUrl = null;
                _bgFallbackUrl = null;
              });
              Navigator.pop(ctx);
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveFinal() async {
    if (_isSaving) return;
    setState(() {
      _selectedOverlayId = null;
      _isSaving = true;
    });
    await Future.delayed(const Duration(milliseconds: 50));

    try {
      final path = await CanvasExporter.exportBoundaryToPng(
        _canvasKey,
        prefix: 'oc_final',
      );
      if (!mounted || path == null) return;
      final id = await OcDatabase.instance.insertCharacter(
        OcCharacter(
          imagePath: path,
          isFavorite: false,
          createdAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => SaveScreen(characterId: id, imagePath: path),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selectedOverlay;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/images/bg_activity.png', fit: BoxFit.cover),
          SafeArea(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedOverlayId = null),
                        child: Container(
                          margin: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: AppColors.darkBorder,
                              width: 1.5,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: RepaintBoundary(
                            key: _canvasKey,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                _buildBackgroundLayer(),
                                ExportedImage(
                                  path: widget.characterImagePath,
                                  fit: BoxFit.contain,
                                ),
                                for (final item in _overlays)
                                  _buildOverlayWidget(item),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                if (selected != null) _buildSelectedToolbar(selected),
                _buildTabBar(),
                _buildTabContent(),
              ],
            ),
          ),
          if (_isSaving)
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
          IconButton.filled(
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.textDark,
            ),
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const Expanded(
            child: Text(
              'Decorate OC',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
            ),
          ),
          CartoonButton(
            label: 'Save',
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            onTap: _saveFinal,
          ),
        ],
      ),
    );
  }

  Widget _buildBackgroundLayer() {
    if (_bgLocalPath != null) {
      return ExportedImage(path: _bgLocalPath!, fit: BoxFit.cover);
    }
    if (_bgUrl != null) {
      return NetworkImageWithFallback(
        primaryUrl: _bgUrl!,
        fallbackUrl: _bgFallbackUrl,
        fit: BoxFit.cover,
      );
    }
    return Container(color: _bgColor);
  }

  Widget _buildOverlayWidget(_OverlayItem item) {
    final isSelected = item.id == _selectedOverlayId;
    Widget content;
    if (item.isText) {
      content = Padding(
        padding: const EdgeInsets.all(8),
        child: Text(
          item.text,
          textAlign: item.align,
          style: TextStyle(
            fontFamily: item.fontFamily,
            fontSize: 26 * item.scale,
            color: item.textColor,
            fontWeight: item.bold ? FontWeight.bold : FontWeight.normal,
            fontStyle: item.italic ? FontStyle.italic : FontStyle.normal,
            decoration:
                item.underline ? TextDecoration.underline : TextDecoration.none,
          ),
        ),
      );
    } else if (item.bubbleShape != null) {
      content = SizedBox(
        width: 140 * item.scale,
        height: 100 * item.scale,
        child: CustomPaint(
          painter: _BubblePainter(item.bubbleShape!),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                item.text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: item.fontFamily,
                  fontSize: 15 * item.scale,
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      content = SizedBox(
        width: 100 * item.scale,
        height: 100 * item.scale,
        child: NetworkImageWithFallback(
          primaryUrl: item.stickerUrl ?? '',
          fallbackUrl: item.stickerFallbackUrl,
          fit: BoxFit.contain,
        ),
      );
    }

    if (item.flipped) {
      content = Transform.flip(flipX: true, child: content);
    }

    return Positioned(
      left: item.offset.dx,
      top: item.offset.dy,
      child: GestureDetector(
        onTap: () => setState(() => _selectedOverlayId = item.id),
        onDoubleTap: () {
          if (item.isText || item.bubbleShape != null) {
            _editOverlayText(item);
          }
        },
        onPanUpdate: (details) {
          setState(() {
            _selectedOverlayId = item.id;
            item.offset += details.delta;
          });
        },
        child: Container(
          decoration: isSelected
              ? BoxDecoration(
                  border: Border.all(
                    color: AppColors.primaryOrange,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(10),
                )
              : null,
          child: content,
        ),
      ),
    );
  }

  Widget _buildSelectedToolbar(_OverlayItem item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.darkBorder),
      ),
      child: Row(
        children: [
          const Text('Size', style: TextStyle(fontSize: 12)),
          Expanded(
            child: Slider(
              value: item.scale,
              min: 0.5,
              max: 2.2,
              activeColor: AppColors.primaryOrange,
              onChanged: (v) => setState(() => item.scale = v),
            ),
          ),
          if (item.isText || item.bubbleShape != null)
            IconButton(
              icon: const Icon(Icons.edit_rounded, size: 20),
              onPressed: () => _editOverlayText(item),
            ),
          IconButton(
            icon: const Icon(Icons.flip_rounded, size: 20),
            onPressed: () => setState(() => item.flipped = !item.flipped),
          ),
          IconButton(
            icon: const Icon(Icons.delete_rounded, color: AppColors.danger, size: 20),
            onPressed: () => setState(() {
              _overlays.removeWhere((e) => e.id == item.id);
              _selectedOverlayId = null;
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _tabBtn(_DecorTab.background, Icons.wallpaper_rounded, 'Bg'),
          _tabBtn(_DecorTab.sticker, Icons.emoji_emotions_rounded, 'Sticker'),
          _tabBtn(_DecorTab.bubble, Icons.chat_bubble_outline_rounded, 'Bubble'),
          _tabBtn(_DecorTab.text, Icons.text_fields_rounded, 'Text'),
        ],
      ),
    );
  }

  Widget _tabBtn(_DecorTab tab, IconData icon, String label) {
    final active = _activeTab == tab;
    return GestureDetector(
      onTap: () => setState(() => _activeTab = tab),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.primaryOrange : AppColors.bgCream,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? AppColors.darkBorder : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: active ? Colors.white : AppColors.textDark,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: active ? Colors.white : AppColors.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_activeTab) {
      case _DecorTab.background:
        return Container(
          height: 170,
          color: Colors.white,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  children: [
                    _BgActionChip(
                      icon: Icons.block_rounded,
                      label: 'None',
                      onTap: () => setState(() {
                        _bgUrl = null;
                        _bgFallbackUrl = null;
                        _bgLocalPath = null;
                        _bgColor = Colors.white;
                      }),
                    ),
                    const SizedBox(width: 8),
                    _BgActionChip(
                      icon: Icons.color_lens_rounded,
                      label: 'Color',
                      onTap: _pickBgColor,
                    ),
                    const SizedBox(width: 8),
                    _BgActionChip(
                      icon: Icons.casino_rounded,
                      label: 'Random',
                      onTap: () {
                        if (_bgUrls.isEmpty) return;
                        final pick = _bgUrls[Random().nextInt(_bgUrls.length)];
                        setState(() {
                          _bgLocalPath = null;
                          _bgUrl = pick.$1;
                          _bgFallbackUrl = pick.$2;
                        });
                      },
                    ),
                    const SizedBox(width: 8),
                    _BgActionChip(
                      icon: Icons.photo_library_rounded,
                      label: 'Photo',
                      onTap: _pickGalleryBg,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemCount: _bgUrls.length,
                  itemBuilder: (_, idx) {
                    final (url, fb) = _bgUrls[idx];
                    final selected = _bgUrl == url;
                    return GestureDetector(
                      onTap: () => setState(() {
                        _bgLocalPath = null;
                        _bgUrl = url;
                        _bgFallbackUrl = fb;
                      }),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected
                                ? AppColors.primaryOrange
                                : Colors.grey.shade300,
                            width: selected ? 2.5 : 1,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: NetworkImageWithFallback(
                          primaryUrl: url,
                          fallbackUrl: fb,
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );

      case _DecorTab.sticker:
        return Container(
          height: 170,
          color: Colors.white,
          child: _loadingStickers
              ? const Center(
                  child: CircularProgressIndicator(color: AppColors.primaryOrange),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                  ),
                  itemCount: _apiStickers.length,
                  itemBuilder: (_, idx) {
                    final s = _apiStickers[idx];
                    return GestureDetector(
                      onTap: () => _addSticker(s),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.bgCream,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: NetworkImageWithFallback(
                          primaryUrl: s.avatarUrl,
                          fallbackUrl: s.imageUrl,
                          fit: BoxFit.contain,
                        ),
                      ),
                    );
                  },
                ),
        );

      case _DecorTab.bubble:
        final shapes = [
          (_BubbleShape.oval, 'Oval'),
          (_BubbleShape.ovalRight, 'Right'),
          (_BubbleShape.rect, 'Box'),
          (_BubbleShape.thought, 'Thought'),
          (_BubbleShape.shout, 'Shout'),
          (_BubbleShape.heart, 'Heart'),
        ];
        return Container(
          height: 170,
          color: Colors.white,
          padding: const EdgeInsets.all(12),
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.5,
            ),
            itemCount: shapes.length,
            itemBuilder: (_, idx) {
              final (shape, label) = shapes[idx];
              return GestureDetector(
                onTap: () => _addBubble(shape),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.bgCream,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: CustomPaint(
                    painter: _BubblePainter(shape),
                    child: Center(
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );

      case _DecorTab.text:
        final selected = _selectedOverlay;
        return Container(
          height: 170,
          color: Colors.white,
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Row(
                children: [
                  CartoonButton(
                    label: '+ Add Text',
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    onTap: _addText,
                  ),
                  const SizedBox(width: 8),
                  if (selected != null && selected.isText) ...[
                    IconButton(
                      icon: Icon(
                        Icons.format_bold_rounded,
                        color: selected.bold
                            ? AppColors.primaryOrange
                            : AppColors.textDark,
                      ),
                      onPressed: () =>
                          setState(() => selected.bold = !selected.bold),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.format_italic_rounded,
                        color: selected.italic
                            ? AppColors.primaryOrange
                            : AppColors.textDark,
                      ),
                      onPressed: () =>
                          setState(() => selected.italic = !selected.italic),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.format_underline_rounded,
                        color: selected.underline
                            ? AppColors.primaryOrange
                            : AppColors.textDark,
                      ),
                      onPressed: () => setState(
                          () => selected.underline = !selected.underline),
                    ),
                    IconButton(
                      icon: const Icon(Icons.color_lens_rounded),
                      onPressed: () {
                        Color c = selected.textColor;
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Text Color'),
                            content: SingleChildScrollView(
                              child: ColorPicker(
                                pickerColor: c,
                                onColorChanged: (v) => c = v,
                              ),
                            ),
                            actions: [
                              ElevatedButton(
                                onPressed: () {
                                  setState(() => selected.textColor = c);
                                  Navigator.pop(ctx);
                                },
                                child: const Text('Apply'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _fontFamilies.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final font = _fontFamilies[idx];
                    final isUsed = selected?.fontFamily == font;
                    return GestureDetector(
                      onTap: () {
                        if (selected != null) {
                          setState(() => selected.fontFamily = font);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isUsed
                              ? AppColors.lightOrange
                              : AppColors.bgCream,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isUsed
                                ? AppColors.primaryOrange
                                : Colors.grey.shade300,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'Abc',
                            style: TextStyle(fontFamily: font, fontSize: 18),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
    }
  }
}

class _BgActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _BgActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.bgCream,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(icon, size: 16, color: AppColors.primaryOrange),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  final _BubbleShape shape;
  _BubblePainter(this.shape);

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = AppColors.darkBorder
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    final rect = Rect.fromLTWH(4, 4, size.width - 8, size.height - 16);
    if (shape == _BubbleShape.rect) {
      final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(10));
      canvas.drawRRect(rrect, fill);
      canvas.drawRRect(rrect, stroke);
    } else {
      canvas.drawOval(rect, fill);
      canvas.drawOval(rect, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _BubblePainter oldDelegate) =>
      oldDelegate.shape != shape;
}
