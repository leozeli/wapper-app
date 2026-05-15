import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/wallpaper.dart';
import '../services/wallpaper_service.dart';

final wallpaperServiceProvider = Provider<WallpaperService>((_) => WallpaperService());

final filterProvider = StateNotifierProvider<FilterNotifier, WallpaperFilter>(
  (_) => FilterNotifier(),
);

class FilterNotifier extends StateNotifier<WallpaperFilter> {
  FilterNotifier() : super(const WallpaperFilter(count: 10));

  void setType(String? type) => state = state.copyWith(
        type: type,
        clearType: type == null,
      );

  void setCategory(String? category) => state = state.copyWith(
        category: category,
        clearCategory: category == null,
      );

  void setColor(String? color) => state = state.copyWith(
        color: color,
        clearColor: color == null,
      );

  void reset() => state = const WallpaperFilter(count: 10);
}

final wallpapersProvider = FutureProvider.autoDispose<List<String>>((ref) async {
  final service = ref.watch(wallpaperServiceProvider);
  final filter = ref.watch(filterProvider);
  final response = await service.fetchWallpapers(filter);
  return response.wallpapers;
});

final savedWallpapersProvider = StateNotifierProvider<SavedWallpapersNotifier, List<String>>(
  (_) => SavedWallpapersNotifier(),
);

class SavedWallpapersNotifier extends StateNotifier<List<String>> {
  SavedWallpapersNotifier() : super([]);

  void toggle(String url) {
    if (state.contains(url)) {
      state = state.where((u) => u != url).toList();
    } else {
      state = [...state, url];
    }
  }

  bool isSaved(String url) => state.contains(url);
}
