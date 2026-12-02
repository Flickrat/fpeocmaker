import '../models/models.dart';

class CharacterDataService {
  static const String _baseUrl =
      'http://139.180.209.70/app/APP74_OC_Creator/data';

  static const List<CharacterTemplate> templates = [
    CharacterTemplate(
      id: '1',
      name: 'Winged Angel',
      imageAsset: 'assets/images/img_character_1.png',
    ),
    CharacterTemplate(
      id: '2',
      name: 'Anime Hero',
      imageAsset: 'assets/images/img_character_2.png',
    ),
    CharacterTemplate(
      id: '3',
      name: 'Cyberpunk Idol',
      imageAsset: 'assets/images/img_character_3.png',
    ),
  ];

  static const List<ChallengeModel> challenges = [
    ChallengeModel(
      id: '1',
      name: 'Winged Angel',
      imageAsset: 'assets/images/img_character_1.png',
      timeLimitSeconds: 120,
      targetTemplateId: '1',
    ),
    ChallengeModel(
      id: '2',
      name: 'Anime Hero',
      imageAsset: 'assets/images/img_character_2.png',
      timeLimitSeconds: 120,
      targetTemplateId: '2',
    ),
    ChallengeModel(
      id: '3',
      name: 'Cyberpunk Idol',
      imageAsset: 'assets/images/img_character_3.png',
      timeLimitSeconds: 120,
      targetTemplateId: '3',
    ),
  ];

  static const Set<BodyPartType> exclusiveHeadParts = {
    BodyPartType.HEAD_BIRD,
    BodyPartType.HEAD_BUG,
    BodyPartType.HEAD_CAT,
    BodyPartType.HEAD_DOG,
    BodyPartType.HEAD_DRAGON,
    BodyPartType.HEAD_MESSI,
    BodyPartType.HEAD_OTHER,
    BodyPartType.HEAD_RAY,
    BodyPartType.HEAD_SNAKE,
  };

  static String folderName(String templateId) {
    if (templateId.trim().isEmpty || templateId == '0') {
      return 'CHARACTOR_1';
    }
    return 'CHARACTOR_$templateId';
  }

  static String thumbnailUrl(BodyPartType part, String folder) {
    return '$_baseUrl/$folder/${part.name}/thumbnail.png';
  }

  static String _pad2(int value) => value.toString().padLeft(2, '0');

  /// Exact layer stacking order from `layout_character*_canvas.xml` (bottom to top).
  static List<BodyPartType> layerOrder(String templateId) {
    if (templateId == '2') {
      return const [
        BodyPartType.BACKGROUND,
        BodyPartType.HAIR_2,
        BodyPartType.BODY,
        BodyPartType.TOPS,
        BodyPartType.TRUNK,
        BodyPartType.NOISE,
        BodyPartType.HAIR_1,
        BodyPartType.MOUTH,
        BodyPartType.AHOGE,
        BodyPartType.OTHER,
        BodyPartType.EYEBLOWS,
        BodyPartType.EYE,
        BodyPartType.GLOVES,
      ];
    }
    if (templateId == '3') {
      return const [
        BodyPartType.BACKGROUND,
        BodyPartType.BODY,
        BodyPartType.SHIRT,
        BodyPartType.HAIR,
        BodyPartType.HAIR_BACK_LEFT,
        BodyPartType.HAIR_BACK_RIGHT,
        BodyPartType.CAP,
        BodyPartType.HEAD_DOG,
        BodyPartType.HEAD_CAT,
        BodyPartType.HEAD_BIRD,
        BodyPartType.HEAD_BUG,
        BodyPartType.HEAD_DRAGON,
        BodyPartType.HEAD_MESSI,
        BodyPartType.HEAD_RAY,
        BodyPartType.HEAD_SNAKE,
        BodyPartType.HEAD_OTHER,
        BodyPartType.NECKLACE_2,
        BodyPartType.NECKLACE,
        BodyPartType.HAIR_ABOVE,
        BodyPartType.HAIR_BACK,
        BodyPartType.HAIR_FRONT,
        BodyPartType.HAND,
        BodyPartType.HAND_ITEM_2,
        BodyPartType.HAND_ITEM,
        BodyPartType.ITEM_2,
        BodyPartType.ITEM,
      ];
    }
    return const [
      BodyPartType.BACKGROUND,
      BodyPartType.FACE,
      BodyPartType.EYE_RIGHT_IRIS,
      BodyPartType.EYE_RIGHT_PUPIL,
      BodyPartType.EYE_RIGHT_CATCHING_LIGHT,
      BodyPartType.EYE_LEFT_IRIS,
      BodyPartType.EYE_LEFT_PUPIL,
      BodyPartType.EYE_LEFT_CATCHING_LIGHT,
      BodyPartType.EYEBROWS,
      BodyPartType.MOUTH,
      BodyPartType.HAIR_BACK_RIGHT,
      BodyPartType.HAIR_BACK_LEFT,
      BodyPartType.HAIR_BACK_SUB,
      BodyPartType.HAIR_BACK,
      BodyPartType.EARS_HEADBAND,
      BodyPartType.ANIMAL_HAIR_STICK,
      BodyPartType.COLLAR,
      BodyPartType.SHIRT,
      BodyPartType.COLLAR_SUB,
      BodyPartType.BOW,
      BodyPartType.FACE_ITEM,
      BodyPartType.HAIR_FRONT,
      BodyPartType.HAIR_STRAND_RIGHT,
      BodyPartType.HAIR_STICK,
      BodyPartType.LEFT_HAND,
      BodyPartType.RIGHT_HAND,
      BodyPartType.ITEM,
      BodyPartType.EARRING,
    ];
  }

  /// Categories displayed in the bottom category bar (from `yv.c()`).
  static List<BodyCategory> categoriesFor(String templateId) {
    final g = folderName(templateId);
    BodyCategory cat(String id, String name, BodyPartType type) =>
        BodyCategory(id: id, name: name, type: type, iconUrl: thumbnailUrl(type, g));

    if (templateId == '3') {
      return [
        cat('1', 'Body', BodyPartType.BODY),
        cat('2', 'Cat Head', BodyPartType.HEAD_CAT),
        cat('3', 'Dog Head', BodyPartType.HEAD_DOG),
        cat('4', 'Bird Head', BodyPartType.HEAD_BIRD),
        cat('5', 'Bug Head', BodyPartType.HEAD_BUG),
        cat('6', 'Dragon Head', BodyPartType.HEAD_DRAGON),
        cat('7', 'Messi Head', BodyPartType.HEAD_MESSI),
        cat('8', 'Other Head', BodyPartType.HEAD_OTHER),
        cat('9', 'Ray Head', BodyPartType.HEAD_RAY),
        cat('10', 'Snake Head', BodyPartType.HEAD_SNAKE),
        cat('11', 'Shirt', BodyPartType.SHIRT),
        cat('12', 'Necklace', BodyPartType.NECKLACE),
        cat('13', 'Necklace 2', BodyPartType.NECKLACE_2),
        cat('14', 'Cap', BodyPartType.CAP),
        cat('15', 'Hair', BodyPartType.HAIR),
        cat('16', 'Hair Front', BodyPartType.HAIR_FRONT),
        cat('17', 'Hair Above', BodyPartType.HAIR_ABOVE),
        cat('18', 'Hair Back', BodyPartType.HAIR_BACK),
        cat('19', 'Hair B-Left', BodyPartType.HAIR_BACK_LEFT),
        cat('20', 'Hair B-Right', BodyPartType.HAIR_BACK_RIGHT),
        cat('21', 'Hand', BodyPartType.HAND),
        cat('22', 'Hand Item', BodyPartType.HAND_ITEM),
        cat('23', 'Hand Item 2', BodyPartType.HAND_ITEM_2),
        cat('24', 'Item', BodyPartType.ITEM),
        cat('25', 'Item 2', BodyPartType.ITEM_2),
        cat('26', 'Background', BodyPartType.BACKGROUND),
      ];
    }
    if (templateId == '2') {
      return [
        cat('1', 'Body', BodyPartType.BODY),
        cat('2', 'Eye', BodyPartType.EYE),
        cat('3', 'Eyebrows', BodyPartType.EYEBLOWS),
        cat('4', 'Nose', BodyPartType.NOISE),
        cat('5', 'Mouth', BodyPartType.MOUTH),
        cat('6', 'Other', BodyPartType.OTHER),
        cat('7', 'Hair 1', BodyPartType.HAIR_1),
        cat('8', 'Hair 2', BodyPartType.HAIR_2),
        cat('9', 'Ahoge', BodyPartType.AHOGE),
        cat('10', 'Tops', BodyPartType.TOPS),
        cat('11', 'Trunk', BodyPartType.TRUNK),
        cat('12', 'Gloves', BodyPartType.GLOVES),
        cat('13', 'Background', BodyPartType.BACKGROUND),
      ];
    }
    return [
      cat('1', 'Face', BodyPartType.FACE),
      cat('2', 'Face Item', BodyPartType.FACE_ITEM),
      cat('3', 'Eyebrows', BodyPartType.EYEBROWS),
      cat('4', 'Mouth', BodyPartType.MOUTH),
      cat('5', 'L-Iris', BodyPartType.EYE_LEFT_IRIS),
      cat('6', 'L-Pupil', BodyPartType.EYE_LEFT_PUPIL),
      cat('7', 'L-Light', BodyPartType.EYE_LEFT_CATCHING_LIGHT),
      cat('8', 'R-Iris', BodyPartType.EYE_RIGHT_IRIS),
      cat('9', 'R-Pupil', BodyPartType.EYE_RIGHT_PUPIL),
      cat('10', 'R-Light', BodyPartType.EYE_RIGHT_CATCHING_LIGHT),
      cat('11', 'Hair Front', BodyPartType.HAIR_FRONT),
      cat('12', 'Hair Back', BodyPartType.HAIR_BACK),
      cat('13', 'Hair B-Left', BodyPartType.HAIR_BACK_LEFT),
      cat('14', 'Hair B-Right', BodyPartType.HAIR_BACK_RIGHT),
      cat('15', 'Hair B-Sub', BodyPartType.HAIR_BACK_SUB),
      cat('16', 'Hair Strand', BodyPartType.HAIR_STRAND_RIGHT),
      cat('17', 'Headband', BodyPartType.EARS_HEADBAND),
      cat('18', 'Hair Stick', BodyPartType.HAIR_STICK),
      cat('19', 'Animal Stick', BodyPartType.ANIMAL_HAIR_STICK),
      cat('20', 'Shirt', BodyPartType.SHIRT),
      cat('21', 'Collar', BodyPartType.COLLAR),
      cat('22', 'Collar Sub', BodyPartType.COLLAR_SUB),
      cat('23', 'Bow', BodyPartType.BOW),
      cat('24', 'Earring', BodyPartType.EARRING),
      cat('25', 'L-Hand', BodyPartType.LEFT_HAND),
      cat('26', 'R-Hand', BodyPartType.RIGHT_HAND),
      cat('27', 'Item', BodyPartType.ITEM),
      cat('28', 'Background', BodyPartType.BACKGROUND),
    ];
  }

  static ItemSpec specFor(BodyPartType part, String templateId) {
    if (templateId == '3') {
      switch (part) {
        case BodyPartType.BACKGROUND:
          return const ItemSpec(count: 80, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: true);
        case BodyPartType.HAIR_BACK:
          return const ItemSpec(count: 11, detailPattern: DetailPattern.typeColor, isTypePadded: true, isDetailPadded: false);
        case BodyPartType.HAIR_BACK_LEFT:
          return const ItemSpec(count: 7, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: true);
        case BodyPartType.HAIR_BACK_RIGHT:
          return const ItemSpec(count: 7, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: true);
        case BodyPartType.SHIRT:
          return const ItemSpec(count: 21, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: true);
        case BodyPartType.HAIR_FRONT:
          return const ItemSpec(count: 7, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: true);
        case BodyPartType.ITEM:
          return const ItemSpec(count: 21, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: true);
        case BodyPartType.BODY:
          return const ItemSpec(count: 19, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: true);
        case BodyPartType.CAP:
          return const ItemSpec(count: 4, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: true);
        case BodyPartType.HAIR:
          return const ItemSpec(count: 10, detailPattern: DetailPattern.typeColor, isTypePadded: true, isDetailPadded: false);
        case BodyPartType.HAIR_ABOVE:
          return const ItemSpec(count: 2, detailPattern: DetailPattern.colorType, isTypePadded: true, isDetailPadded: false);
        case BodyPartType.HAND:
          return const ItemSpec(count: 5, detailPattern: DetailPattern.typeColor, isTypePadded: true, isDetailPadded: false);
        case BodyPartType.HAND_ITEM:
        case BodyPartType.HAND_ITEM_2:
          return const ItemSpec(count: 12, detailPattern: DetailPattern.handItem, isTypePadded: false, isDetailPadded: false);
        case BodyPartType.HEAD_BIRD:
          return const ItemSpec(count: 5, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: true);
        case BodyPartType.HEAD_BUG:
          return const ItemSpec(count: 2, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: false);
        case BodyPartType.HEAD_CAT:
          return const ItemSpec(count: 17, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: true);
        case BodyPartType.HEAD_DOG:
          return const ItemSpec(count: 27, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: true);
        case BodyPartType.HEAD_DRAGON:
          return const ItemSpec(count: 2, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: false);
        case BodyPartType.HEAD_MESSI:
          return const ItemSpec(count: 12, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: true);
        case BodyPartType.HEAD_OTHER:
          return const ItemSpec(count: 15, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: true);
        case BodyPartType.HEAD_RAY:
          return const ItemSpec(count: 3, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: true);
        case BodyPartType.HEAD_SNAKE:
          return const ItemSpec(count: 2, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: true);
        case BodyPartType.ITEM_2:
          return const ItemSpec(count: 21, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: true);
        case BodyPartType.NECKLACE:
        case BodyPartType.NECKLACE_2:
          return const ItemSpec(count: 14, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: true);
        default:
          return const ItemSpec(count: 0, detailPattern: DetailPattern.simple, isTypePadded: false, isDetailPadded: false);
      }
    }
    if (templateId == '2') {
      switch (part) {
        case BodyPartType.BACKGROUND:
          return const ItemSpec(count: 10, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: false);
        case BodyPartType.MOUTH:
          return const ItemSpec(count: 7, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: false);
        case BodyPartType.BODY:
          return const ItemSpec(count: 2, detailPattern: DetailPattern.typeOnly, isTypePadded: false, isDetailPadded: false);
        case BodyPartType.EYE:
          return const ItemSpec(count: 11, detailPattern: DetailPattern.lowercaseType, isTypePadded: true, isDetailPadded: false);
        case BodyPartType.EYEBLOWS:
          return const ItemSpec(count: 3, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: false);
        case BodyPartType.NOISE:
          return const ItemSpec(count: 1, detailPattern: DetailPattern.simple, isTypePadded: false, isDetailPadded: false);
        case BodyPartType.OTHER:
          return const ItemSpec(count: 1, detailPattern: DetailPattern.simple, isTypePadded: true, isDetailPadded: false);
        case BodyPartType.HAIR_1:
          return const ItemSpec(count: 24, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: false);
        case BodyPartType.HAIR_2:
          return const ItemSpec(count: 8, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: false);
        case BodyPartType.AHOGE:
          return const ItemSpec(count: 4, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: false);
        case BodyPartType.TOPS:
          return const ItemSpec(count: 16, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: false);
        case BodyPartType.TRUNK:
          return const ItemSpec(count: 5, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: false);
        case BodyPartType.GLOVES:
          return const ItemSpec(count: 15, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: false);
        default:
          return const ItemSpec(count: 0, detailPattern: DetailPattern.simple, isTypePadded: false, isDetailPadded: false);
      }
    }
    switch (part) {
      case BodyPartType.BACKGROUND:
        return const ItemSpec(count: 11, detailPattern: DetailPattern.typeColor, isTypePadded: true, isDetailPadded: false);
      case BodyPartType.HAIR_BACK:
        return const ItemSpec(count: 27, detailPattern: DetailPattern.typeColor, isTypePadded: true, isDetailPadded: false);
      case BodyPartType.HAIR_BACK_LEFT:
        return const ItemSpec(count: 11, detailPattern: DetailPattern.typeColor, isTypePadded: true, isDetailPadded: false);
      case BodyPartType.HAIR_BACK_RIGHT:
        return const ItemSpec(count: 10, detailPattern: DetailPattern.typeColor, isTypePadded: true, isDetailPadded: false);
      case BodyPartType.HAIR_BACK_SUB:
        return const ItemSpec(count: 27, detailPattern: DetailPattern.typeColor, isTypePadded: true, isDetailPadded: false);
      case BodyPartType.SHIRT:
        return const ItemSpec(count: 23, detailPattern: DetailPattern.typeColor, isTypePadded: true, isDetailPadded: false);
      case BodyPartType.COLLAR_SUB:
        return const ItemSpec(count: 7, detailPattern: DetailPattern.typeColor, isTypePadded: true, isDetailPadded: false);
      case BodyPartType.COLLAR:
        return const ItemSpec(count: 4, detailPattern: DetailPattern.typeColor, isTypePadded: true, isDetailPadded: false);
      case BodyPartType.BOW:
        return const ItemSpec(count: 8, detailPattern: DetailPattern.typeColor, isTypePadded: true, isDetailPadded: false);
      case BodyPartType.FACE:
        return const ItemSpec(count: 2, detailPattern: DetailPattern.simple, isTypePadded: false, isDetailPadded: false);
      case BodyPartType.EYE_LEFT_IRIS:
      case BodyPartType.EYE_RIGHT_IRIS:
        return const ItemSpec(count: 13, detailPattern: DetailPattern.typeColor, isTypePadded: false, isDetailPadded: false);
      case BodyPartType.EYE_LEFT_PUPIL:
      case BodyPartType.EYE_RIGHT_PUPIL:
        return const ItemSpec(count: 8, detailPattern: DetailPattern.typeColor, isTypePadded: false, isDetailPadded: false);
      case BodyPartType.EYE_LEFT_CATCHING_LIGHT:
      case BodyPartType.EYE_RIGHT_CATCHING_LIGHT:
        return const ItemSpec(count: 4, detailPattern: DetailPattern.simple, isTypePadded: false, isDetailPadded: false);
      case BodyPartType.EYEBROWS:
        return const ItemSpec(count: 12, detailPattern: DetailPattern.property, isTypePadded: false, isDetailPadded: false);
      case BodyPartType.MOUTH:
        return const ItemSpec(count: 27, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: true);
      case BodyPartType.FACE_ITEM:
        return const ItemSpec(count: 19, detailPattern: DetailPattern.simple, isTypePadded: false, isDetailPadded: false);
      case BodyPartType.EARRING:
        return const ItemSpec(count: 7, detailPattern: DetailPattern.typeOnly, isTypePadded: true, isDetailPadded: false);
      case BodyPartType.HAIR_FRONT:
        return const ItemSpec(count: 19, detailPattern: DetailPattern.typeColor, isTypePadded: true, isDetailPadded: false);
      case BodyPartType.HAIR_STRAND_RIGHT:
        return const ItemSpec(count: 13, detailPattern: DetailPattern.typeColor, isTypePadded: true, isDetailPadded: false);
      case BodyPartType.EARS_HEADBAND:
        return const ItemSpec(count: 8, detailPattern: DetailPattern.typeColor, isTypePadded: true, isDetailPadded: false);
      case BodyPartType.HAIR_STICK:
        return const ItemSpec(count: 27, detailPattern: DetailPattern.typeColor, isTypePadded: true, isDetailPadded: false);
      case BodyPartType.ANIMAL_HAIR_STICK:
        return const ItemSpec(count: 4, detailPattern: DetailPattern.typeColor, isTypePadded: true, isDetailPadded: false);
      case BodyPartType.LEFT_HAND:
      case BodyPartType.RIGHT_HAND:
        return const ItemSpec(count: 14, detailPattern: DetailPattern.lowercaseType, isTypePadded: true, isDetailPadded: false);
      case BodyPartType.ITEM:
        return const ItemSpec(count: 12, detailPattern: DetailPattern.property, isTypePadded: true, isDetailPadded: false);
      default:
        return const ItemSpec(count: 0, detailPattern: DetailPattern.simple, isTypePadded: false, isDetailPadded: false);
    }
  }

  static bool hasColors(BodyPartType part, String templateId) {
    if (templateId == '2') return false;
    if (templateId == '3') {
      return part == BodyPartType.HAIR_BACK ||
          part == BodyPartType.HAIR ||
          part == BodyPartType.HAIR_ABOVE ||
          part == BodyPartType.HAND;
    }
    return const {
      BodyPartType.BACKGROUND,
      BodyPartType.HAIR_BACK,
      BodyPartType.HAIR_BACK_LEFT,
      BodyPartType.HAIR_BACK_RIGHT,
      BodyPartType.HAIR_BACK_SUB,
      BodyPartType.SHIRT,
      BodyPartType.COLLAR_SUB,
      BodyPartType.COLLAR,
      BodyPartType.BOW,
      BodyPartType.EYE_LEFT_IRIS,
      BodyPartType.EYE_LEFT_PUPIL,
      BodyPartType.EYE_RIGHT_IRIS,
      BodyPartType.EYE_RIGHT_PUPIL,
      BodyPartType.HAIR_FRONT,
      BodyPartType.HAIR_STRAND_RIGHT,
      BodyPartType.EARS_HEADBAND,
      BodyPartType.HAIR_STICK,
      BodyPartType.ANIMAL_HAIR_STICK,
    }.contains(part);
  }

  static int colorCount(BodyPartType part, String templateId) {
    if (!hasColors(part, templateId)) return 0;
    return 5;
  }

  static List<ColorOption> colorsFor(BodyPartType part, String templateId) {
    if (!hasColors(part, templateId)) return const [];
    final m = '$_baseUrl/${folderName(templateId)}/${part.name}';
    final count = colorCount(part, templateId);
    final padded = templateId == '3';
    return List.generate(count, (idx) {
      final c = idx + 1;
      final file = padded ? '${_pad2(c)}.png' : '$c.png';
      return ColorOption(index: c, swatchUrl: '$m/color/$file');
    });
  }

  static (String primary, String? fallback) detailUrls(
    BodyPartType part,
    String templateId,
    int typeIndex, {
    int colorIndex = 1,
    int handIndex = 1,
  }) {
    final m = '$_baseUrl/${folderName(templateId)}/${part.name}';
    final spec = specFor(part, templateId);
    final padType = _pad2(typeIndex);
    final rawType = '$typeIndex';

    switch (spec.detailPattern) {
      case DetailPattern.simple:
        final f = spec.isDetailPadded ? padType : rawType;
        return ('$m/detail/$f.png', '$m/detail/Property 1=$rawType.png');
      case DetailPattern.property:
        final s1 = spec.isDetailPadded ? padType : rawType;
        final s2 = spec.isDetailPadded ? rawType : padType;
        return (
          '$m/detail/Property 1=$s1.png',
          s1 == s2 ? null : '$m/detail/Property 1=$s2.png',
        );
      case DetailPattern.typeColor:
        final padC = _pad2(colorIndex);
        final rawC = '$colorIndex';
        return (
          '$m/detail/Type=$typeIndex, Color=$rawC.png',
          padC == rawC ? null : '$m/detail/Type=$typeIndex, Color=$padC.png',
        );
      case DetailPattern.typeOnly:
        return ('$m/detail/Type=$typeIndex.png', '$m/detail/$rawType.png');
      case DetailPattern.lowercaseType:
        return ('$m/detail/type=$typeIndex.png', null);
      case DetailPattern.colorType:
        final padC = _pad2(colorIndex);
        final rawC = '$colorIndex';
        return (
          '$m/detail/Color=$rawC, Type=$typeIndex.png',
          padC == rawC ? null : '$m/detail/Color=$padC, Type=$typeIndex.png',
        );
      case DetailPattern.handItem:
        return (
          '$m/detail/Type=$typeIndex, Hand=$handIndex.png',
          handIndex == 1 ? null : '$m/detail/Type=$typeIndex, Hand=1.png',
        );
    }
  }

  static List<BodyItem> itemsFor(
    BodyPartType part,
    String templateId, {
    int colorIndex = 1,
    int handIndex = 1,
  }) {
    final m = '$_baseUrl/${folderName(templateId)}/${part.name}';
    final spec = specFor(part, templateId);
    final list = <BodyItem>[];

    for (var i = 1; i <= spec.count; i++) {
      final pad = _pad2(i);
      final raw = '$i';
      final (detail, fallbackDetail) = detailUrls(
        part,
        templateId,
        i,
        colorIndex: colorIndex,
        handIndex: handIndex,
      );

      String thumb;
      String? fallbackThumb;
      if (templateId == '3' && part == BodyPartType.HEAD_CAT) {
        final f = i == 16
            ? '33.png'
            : i == 17
                ? '34.png'
                : (spec.isTypePadded ? '$pad.png' : '$raw.png');
        thumb = '$m/type/$f';
        fallbackThumb = detail;
      } else if (templateId == '2' && part == BodyPartType.BODY) {
        final f = i == 1 ? 'Body.png' : 'Body-${i - 1}.png';
        thumb = '$m/type/$f';
        fallbackThumb = detail;
      } else {
        final primaryFile = spec.isTypePadded ? '$pad.png' : '$raw.png';
        final altFile = spec.isTypePadded ? '$raw.png' : '$pad.png';
        thumb = '$m/type/$primaryFile';
        fallbackThumb = primaryFile != altFile ? '$m/type/$altFile' : detail;
      }

      list.add(
        BodyItem(
          id: '${part.name}_$i',
          categoryType: part,
          thumbnailUrl: thumb,
          fallbackThumbnailUrl: fallbackThumb,
          detailUrl: detail,
          fallbackDetailUrl: fallbackDetail,
          typeIndex: i,
        ),
      );
    }
    return list;
  }

  /// Background URLs for Sticker/Decoration screen (`yv.e()`).
  static List<(String primary, String? fallback)> backgroundsFor(
      String templateId) {
    final spec = specFor(BodyPartType.BACKGROUND, templateId);
    final colors = hasColors(BodyPartType.BACKGROUND, templateId) ? 5 : 1;
    final list = <(String, String?)>[];
    for (var i = 1; i <= spec.count; i++) {
      for (var c = 1; c <= colors; c++) {
        list.add(detailUrls(BodyPartType.BACKGROUND, templateId, i, colorIndex: c));
      }
    }
    return list;
  }
}
