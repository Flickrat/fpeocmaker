import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class CanvasExporter {
  static Future<String?> exportBoundaryToPng(
    GlobalKey boundaryKey, {
    String prefix = 'oc',
  }) async {
    final renderObject = boundaryKey.currentContext?.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) return null;

    final image = await renderObject.toImage(pixelRatio: kIsWeb ? 2.0 : 3.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) return null;

    final bytes = byteData.buffer.asUint8List();
    if (kIsWeb) {
      return 'data:image/png;base64,${base64Encode(bytes)}';
    }

    final dir = await getApplicationDocumentsDirectory();
    final outDir = Directory(p.join(dir.path, 'oc_creations'));
    if (!await outDir.exists()) {
      await outDir.create(recursive: true);
    }
    final fileName = '${prefix}_${DateTime.now().millisecondsSinceEpoch}.png';
    final file = File(p.join(outDir.path, fileName));
    await file.writeAsBytes(bytes);
    return file.path;
  }
}
