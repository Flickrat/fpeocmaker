import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Displays an exported image from either a local file path (mobile/desktop)
/// or a `data:image/...;base64,...` URI (Flutter Web).
class ExportedImage extends StatelessWidget {
  final String path;
  final BoxFit fit;

  const ExportedImage({
    super.key,
    required this.path,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    if (path.startsWith('data:image/')) {
      final commaIdx = path.indexOf(',');
      if (commaIdx != -1) {
        final bytes = base64Decode(path.substring(commaIdx + 1));
        return Image.memory(bytes, fit: fit);
      }
    }
    if (kIsWeb) {
      return Image.network(path, fit: fit);
    }
    final file = File(path);
    if (!file.existsSync()) {
      return const Center(child: Icon(Icons.broken_image_rounded));
    }
    return Image.file(file, fit: fit);
  }
}
