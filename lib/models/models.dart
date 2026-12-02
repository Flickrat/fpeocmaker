// ignore_for_file: constant_identifier_names

enum BodyPartType {
  BACKGROUND,
  HAIR_BACK,
  HAIR_BACK_LEFT,
  HAIR_BACK_RIGHT,
  HAIR_BACK_SUB,
  SHIRT,
  COLLAR_SUB,
  COLLAR,
  BOW,
  FACE,
  EYE_LEFT_IRIS,
  EYE_LEFT_PUPIL,
  EYE_LEFT_CATCHING_LIGHT,
  EYE_RIGHT_IRIS,
  EYE_RIGHT_PUPIL,
  EYE_RIGHT_CATCHING_LIGHT,
  EYEBROWS,
  MOUTH,
  FACE_ITEM,
  EARRING,
  HAIR_FRONT,
  HAIR_STRAND_RIGHT,
  EARS_HEADBAND,
  HAIR_STICK,
  ANIMAL_HAIR_STICK,
  LEFT_HAND,
  RIGHT_HAND,
  ITEM,
  BODY,
  EYE,
  EYEBLOWS,
  NOISE,
  OTHER,
  HAIR_1,
  HAIR_2,
  AHOGE,
  TOPS,
  TRUNK,
  GLOVES,
  CAP,
  HAIR,
  HAIR_ABOVE,
  HAND,
  HAND_ITEM,
  HAND_ITEM_2,
  HEAD_BIRD,
  HEAD_BUG,
  HEAD_CAT,
  HEAD_DOG,
  HEAD_DRAGON,
  HEAD_MESSI,
  HEAD_OTHER,
  HEAD_RAY,
  HEAD_SNAKE,
  ITEM_2,
  NECKLACE,
  NECKLACE_2,
}

enum DetailPattern {
  simple,
  property,
  typeColor,
  typeOnly,
  lowercaseType,
  colorType,
  handItem,
}

class ItemSpec {
  final int count;
  final DetailPattern detailPattern;
  final bool isTypePadded;
  final bool isDetailPadded;

  const ItemSpec({
    required this.count,
    required this.detailPattern,
    required this.isTypePadded,
    required this.isDetailPadded,
  });
}

class CharacterTemplate {
  final String id;
  final String name;
  final String imageAsset;

  const CharacterTemplate({
    required this.id,
    required this.name,
    required this.imageAsset,
  });
}

class BodyCategory {
  final String id;
  final String name;
  final BodyPartType type;
  final String iconUrl;

  const BodyCategory({
    required this.id,
    required this.name,
    required this.type,
    required this.iconUrl,
  });
}

class BodyItem {
  final String id;
  final BodyPartType categoryType;
  final String thumbnailUrl;
  final String? fallbackThumbnailUrl;
  final String detailUrl;
  final String? fallbackDetailUrl;
  final int typeIndex;

  const BodyItem({
    required this.id,
    required this.categoryType,
    required this.thumbnailUrl,
    this.fallbackThumbnailUrl,
    required this.detailUrl,
    this.fallbackDetailUrl,
    required this.typeIndex,
  });

  BodyItem copyWithDetail({
    required String detailUrl,
    String? fallbackDetailUrl,
  }) {
    return BodyItem(
      id: id,
      categoryType: categoryType,
      thumbnailUrl: thumbnailUrl,
      fallbackThumbnailUrl: fallbackThumbnailUrl,
      detailUrl: detailUrl,
      fallbackDetailUrl: fallbackDetailUrl,
      typeIndex: typeIndex,
    );
  }
}

class ColorOption {
  final int index;
  final String swatchUrl;

  const ColorOption({required this.index, required this.swatchUrl});
}

class OcCharacter {
  final int? id;
  final String imagePath;
  final bool isFavorite;
  final int createdAt;

  const OcCharacter({
    this.id,
    required this.imagePath,
    this.isFavorite = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'imagePath': imagePath,
      'isFavorite': isFavorite ? 1 : 0,
      'createdAt': createdAt,
    };
  }

  factory OcCharacter.fromMap(Map<String, dynamic> map) {
    return OcCharacter(
      id: map['id'] as int?,
      imagePath: map['imagePath'] as String,
      isFavorite: (map['isFavorite'] as int? ?? 0) == 1,
      createdAt: map['createdAt'] as int? ?? 0,
    );
  }

  OcCharacter copyWith({
    int? id,
    String? imagePath,
    bool? isFavorite,
    int? createdAt,
  }) {
    return OcCharacter(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class StickerModel {
  final int id;
  final String name;
  final String type;
  final String parentType;
  final int vip;
  final String? localAsset;

  const StickerModel({
    required this.id,
    required this.name,
    required this.type,
    this.parentType = '',
    this.vip = 0,
    this.localAsset,
  });

  factory StickerModel.fromJson(Map<String, dynamic> json) {
    return StickerModel(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      type: json['type'] as String? ?? 'sticker',
      parentType: json['parent_type'] as String? ?? '',
      vip: json['vip'] as int? ?? 0,
    );
  }

  String get avatarUrl {
    final parent = parentType.isEmpty ? '' : '/$parentType';
    return 'http://207.148.116.90/app/ASA316/avatar$parent/$type/$name.png';
  }

  String get imageUrl {
    final parent = parentType.isEmpty ? '' : '/$parentType';
    return 'http://207.148.116.90/app/ASA316/data$parent/$type/$name.png';
  }
}

class ChallengeModel {
  final String id;
  final String name;
  final String imageAsset;
  final int timeLimitSeconds;
  final String targetTemplateId;

  const ChallengeModel({
    required this.id,
    required this.name,
    required this.imageAsset,
    this.timeLimitSeconds = 120,
    required this.targetTemplateId,
  });
}
