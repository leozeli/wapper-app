import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../models/wallpaper.dart';
import '../providers/wallpaper_provider.dart';
import '../widgets/wallpaper_card.dart';
import '../widgets/filter_bottom_sheet.dart';
import 'saved_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallpapers = ref.watch(wallpapersProvider);
    final filter = ref.watch(filterProvider);
    final hasFilter = filter.hasActiveFilter;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0A),
        title: const Text('Wallpaper', style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.5)),
        actions: [
          IconButton(
            icon: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.tune_rounded),
                if (hasFilter)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF6C63FF),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
            tooltip: 'Filters',
            onPressed: () => FilterBottomSheet.show(context),
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border_rounded),
            tooltip: 'Saved',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SavedScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: () => ref.invalidate(wallpapersProvider),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasFilter) _ActiveFilterChips(filter: filter, ref: ref),
          Expanded(
            child: wallpapers.when(
              data: (urls) => urls.isEmpty
                  ? _EmptyState(onRefresh: () => ref.invalidate(wallpapersProvider))
                  : _WallpaperGrid(urls: urls),
              loading: () => _LoadingGrid(),
              error: (e, _) => _ErrorState(
                error: e.toString(),
                onRetry: () => ref.invalidate(wallpapersProvider),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveFilterChips extends StatelessWidget {
  final WallpaperFilter filter;
  final WidgetRef ref;

  const _ActiveFilterChips({required this.filter, required this.ref});

  @override
  Widget build(BuildContext context) {
    final notifier = ref.read(filterProvider.notifier);
    final chips = <Widget>[];

    if (filter.type != null) {
      chips.add(_FilterChip(label: filter.type!, onRemove: () => notifier.setType(null)));
    }
    if (filter.category != null) {
      chips.add(_FilterChip(label: filter.category!, onRemove: () => notifier.setCategory(null)));
    }
    if (filter.color != null) {
      chips.add(_FilterChip(
        label: filter.color!,
        color: Color(kColorHexMap[filter.color!] ?? 0xFF888888),
        onRemove: () => notifier.setColor(null),
      ));
    }

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: chips,
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final Color? color;
  final VoidCallback onRemove;

  const _FilterChip({required this.label, required this.onRemove, this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 8, top: 6, bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF2C2C2E),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (color != null) ...[
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
          ],
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(Icons.close, size: 14, color: Colors.white38),
          ),
        ],
      ),
    );
  }
}

class _WallpaperGrid extends StatelessWidget {
  final List<String> urls;

  const _WallpaperGrid({required this.urls});

  @override
  Widget build(BuildContext context) {
    return MasonryGridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      itemCount: urls.length,
      itemBuilder: (_, i) => SizedBox(
        height: i.isEven ? 240 : 180,
        child: WallpaperCard(url: urls[i]),
      ),
    );
  }
}

class _LoadingGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MasonryGridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
      itemCount: 6,
      itemBuilder: (_, i) => SizedBox(
        height: i.isEven ? 240 : 180,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(color: const Color(0xFF2A2A2A)),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final VoidCallback onRefresh;

  const _EmptyState({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.image_search, size: 64, color: Colors.white24),
          const SizedBox(height: 16),
          const Text('No wallpapers found', style: TextStyle(color: Colors.white54, fontSize: 16)),
          const SizedBox(height: 8),
          TextButton(onPressed: onRefresh, child: const Text('Try again')),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final String error;
  final VoidCallback onRetry;

  const _ErrorState({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 64, color: Colors.white24),
            const SizedBox(height: 16),
            const Text('Failed to load wallpapers', style: TextStyle(color: Colors.white70, fontSize: 16)),
            const SizedBox(height: 8),
            Text(error, style: const TextStyle(color: Colors.white38, fontSize: 12), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
