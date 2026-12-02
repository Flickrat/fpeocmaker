import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import '../models/models.dart';

class StickerApiService {
  static const String _baseUrl = 'http://207.148.116.90';

  static Future<List<StickerModel>> fetchStickers({String type = 'sticker'}) async {
    try {
      final raw = await rootBundle.loadString('assets/remote/stickers.json');
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(StickerModel.fromJson)
            .toList();
      }
    } catch (_) {
      // Fallback to live API if local asset is unavailable
    }

    try {
      final uri = Uri.parse('$_baseUrl/api/ASA316_Digital/sticker?type=$type');
      final response = await http.get(uri).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) {
          return decoded
              .whereType<Map<String, dynamic>>()
              .map(StickerModel.fromJson)
              .toList();
        }
      }
    } catch (_) {}
    return const [];
  }
}
