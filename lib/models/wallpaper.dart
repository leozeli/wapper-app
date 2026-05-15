class WallpaperResponse {
  final List<String> wallpapers;
  final int count;
  final String? category;
  final String? type;
  final String? color;

  const WallpaperResponse({
    required this.wallpapers,
    required this.count,
    this.category,
    this.type,
    this.color,
  });

  factory WallpaperResponse.fromJson(Map<String, dynamic> json) {
    return WallpaperResponse(
      wallpapers: List<String>.from(json['wallpapers'] ?? []),
      count: json['count'] is int ? json['count'] : int.tryParse(json['count'].toString()) ?? 0,
      category: json['category']?.toString(),
      type: json['type']?.toString(),
      color: json['color']?.toString(),
    );
  }
}

class WallpaperFilter {
  final String? type;
  final String? category;
  final String? color;
  final int count;

  const WallpaperFilter({
    this.type,
    this.category,
    this.color,
    this.count = 10,
  });

  WallpaperFilter copyWith({
    String? type,
    String? category,
    String? color,
    int? count,
    bool clearType = false,
    bool clearCategory = false,
    bool clearColor = false,
  }) {
    return WallpaperFilter(
      type: clearType ? null : (type ?? this.type),
      category: clearCategory ? null : (category ?? this.category),
      color: clearColor ? null : (color ?? this.color),
      count: count ?? this.count,
    );
  }

  Map<String, String> toQueryParams() {
    final params = <String, String>{'count': count.toString()};
    if (type != null) params['type'] = type!;
    if (category != null) params['category'] = category!;
    if (color != null) params['color'] = color!;
    return params;
  }

  bool get hasActiveFilter => type != null || category != null || color != null;
}

const kWallpaperTypes = ['desktop', 'mobile'];

const kWallpaperCategories = [
  'abstract',
  'anime',
  'architecture',
  'art',
  'cars',
  'minimal',
  'nature',
  'tech',
];

const kWallpaperColors = [
  'blue', 'red', 'green', 'purple', 'pink', 'orange',
  'yellow', 'cyan', 'black', 'white', 'gray', 'brown',
  'gold', 'silver', 'crimson', 'navy', 'teal', 'violet',
  'magenta', 'azure', 'lime', 'tan', 'coral', 'lavender',
];

const kColorHexMap = {
  'blue': 0xFF2196F3,
  'red': 0xFFF44336,
  'green': 0xFF4CAF50,
  'purple': 0xFF9C27B0,
  'pink': 0xFFE91E63,
  'orange': 0xFFFF9800,
  'yellow': 0xFFFFEB3B,
  'cyan': 0xFF00BCD4,
  'black': 0xFF212121,
  'white': 0xFFFAFAFA,
  'gray': 0xFF9E9E9E,
  'brown': 0xFF795548,
  'gold': 0xFFFFD700,
  'silver': 0xFFC0C0C0,
  'crimson': 0xFFDC143C,
  'navy': 0xFF001F5B,
  'teal': 0xFF009688,
  'violet': 0xFF7F00FF,
  'magenta': 0xFFFF00FF,
  'azure': 0xFF007FFF,
  'lime': 0xFFCDDC39,
  'tan': 0xFFD2B48C,
  'coral': 0xFFFF7F50,
  'lavender': 0xFFE6E6FA,
};
