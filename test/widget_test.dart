import 'package:flutter_test/flutter_test.dart';
import 'package:oc_avatar_maker/data/character_data_service.dart';
import 'package:oc_avatar_maker/models/models.dart';

void main() {
  test('CharacterDataService generates valid template categories and items', () {
    for (final template in CharacterDataService.templates) {
      final categories = CharacterDataService.categoriesFor(template.id);
      expect(categories, isNotEmpty);

      final layers = CharacterDataService.layerOrder(template.id);
      expect(layers, isNotEmpty);

      final items = CharacterDataService.itemsFor(
        categories.first.type,
        template.id,
      );
      expect(items, isNotEmpty);
      expect(items.first.detailUrl, startsWith('http://139.180.209.70/'));
    }
  });

  test('StickerModel constructs avatar and data URLs', () {
    const sticker = StickerModel(
      id: 131,
      name: 'sticker_01',
      type: 'sticker',
    );
    expect(
      sticker.avatarUrl,
      'http://207.148.116.90/app/ASA316/avatar/sticker/sticker_01.png',
    );
    expect(
      sticker.imageUrl,
      'http://207.148.116.90/app/ASA316/data/sticker/sticker_01.png',
    );
  });
}
