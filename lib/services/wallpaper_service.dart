import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import '../models/wallpaper.dart';

class WallpaperService {
  static const _indexUrl =
      'https://raw.githubusercontent.com/not-ayan/storage/main/index.json';
  static const _cacheBase =
      'https://raw.githubusercontent.com/not-ayan/storage/main/cache';
  static const _mainBase =
      'https://raw.githubusercontent.com/not-ayan/storage/main/main';

  static List<Map<String, dynamic>>? _cachedIndex;

  Future<List<Map<String, dynamic>>> _fetchIndex() async {
    if (_cachedIndex != null) return _cachedIndex!;
    final response =
        await http.get(Uri.parse(_indexUrl)).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Failed to fetch index: ${response.statusCode}');
    }
    _cachedIndex =
        List<Map<String, dynamic>>.from(jsonDecode(response.body) as List);
    return _cachedIndex!;
  }

  Future<WallpaperResponse> fetchWallpapers(WallpaperFilter filter) async {
    var items = await _fetchIndex();

    if (filter.type != null) {
      final orientation =
          filter.type == 'mobile' ? 'Mobile' : 'Desktop';
      final filtered =
          items.where((i) => i['orientation'] == orientation).toList();
      if (filtered.isNotEmpty) items = filtered;
    }

    if (filter.category != null) {
      final filtered =
          items.where((i) => i['category'] == '#${filter.category}').toList();
      if (filtered.isNotEmpty) items = filtered;
    }

    if (filter.color != null) {
      final col = filter.color!.toLowerCase();
      final filtered = items.where((i) {
        final data = i['data'] as Map<String, dynamic>?;
        if (data == null) return false;
        final primary = (data['primary_colors'] ?? '').toString().toLowerCase();
        final secondary =
            (data['secondary_colors'] ?? '').toString().toLowerCase();
        return '$primary $secondary'.split(RegExp(r'\s+')).contains(col);
      }).toList();
      if (filtered.isNotEmpty) items = filtered;
    }

    items.shuffle(Random());
    final selected = items.take(filter.count).toList();

    final urls = selected.map((item) {
      final name = item['file_name'] as String;
      return '$_cacheBase/$name.webp';
    }).toList();

    return WallpaperResponse(
      wallpapers: urls,
      count: urls.length,
      category: filter.category,
      type: filter.type,
      color: filter.color,
    );
  }

  // Returns full-resolution URL for download
  static String fullResUrl(String cacheUrl) {
    final name = cacheUrl
        .split('/')
        .last
        .replaceAll('.webp', '');
    return '$_mainBase/$name.png';
  }
}
