import 'package:flutter/material.dart';
import '../data/character_data_service.dart';
import '../models/models.dart';
import 'network_image_fallback.dart';

class CharacterCanvas extends StatelessWidget {
  final String templateId;
  final Map<BodyPartType, BodyItem?> selectedParts;
  final Map<BodyPartType, Color?> colorTints;
  final bool isFlipped;
  final GlobalKey? repaintKey;

  const CharacterCanvas({
    super.key,
    required this.templateId,
    required this.selectedParts,
    this.colorTints = const {},
    this.isFlipped = false,
    this.repaintKey,
  });

  @override
  Widget build(BuildContext context) {
    final layers = CharacterDataService.layerOrder(templateId);

    Widget stack = Stack(
      fit: StackFit.expand,
      children: [
        for (final part in layers)
          if (selectedParts[part] != null)
            _buildLayer(part, selectedParts[part]!),
      ],
    );

    if (isFlipped) {
      stack = Transform.flip(flipX: true, child: stack);
    }

    if (repaintKey != null) {
      return RepaintBoundary(
        key: repaintKey,
        child: Container(
          color: Colors.transparent,
          child: stack,
        ),
      );
    }
    return stack;
  }

  Widget _buildLayer(BodyPartType part, BodyItem item) {
    final tint = colorTints[part];
    Widget img = NetworkImageWithFallback(
      primaryUrl: item.detailUrl,
      fallbackUrl: item.fallbackDetailUrl,
      fit: BoxFit.contain,
    );
    if (tint != null) {
      img = ColorFiltered(
        colorFilter: ColorFilter.mode(tint, BlendMode.modulate),
        child: img,
      );
    }
    return Positioned.fill(child: img);
  }
}
