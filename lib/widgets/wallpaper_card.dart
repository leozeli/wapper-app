import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../providers/wallpaper_provider.dart';
import '../screens/wallpaper_detail_screen.dart';

class WallpaperCard extends ConsumerWidget {
  final String url;

  const WallpaperCard({super.key, required this.url});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSaved = ref.watch(savedWallpapersProvider.select((list) => list.contains(url)));

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => WallpaperDetailScreen(url: url)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Hero(
              tag: url,
              child: CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.cover,
                placeholder: (ctx, url) => _Shimmer(),
                errorWidget: (ctx, url, err) => const ColoredBox(
                  color: Color(0xFF2A2A2A),
                  child: Icon(Icons.broken_image_outlined, color: Colors.white30, size: 40),
                ),
              ),
            ),
            Positioned(
              top: 6,
              right: 6,
              child: _SaveButton(url: url, isSaved: isSaved),
            ),
          ],
        ),
      ),
    );
  }
}

class _SaveButton extends ConsumerWidget {
  final String url;
  final bool isSaved;

  const _SaveButton({required this.url, required this.isSaved});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => ref.read(savedWallpapersProvider.notifier).toggle(url),
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.black.withAlpha(153),
          shape: BoxShape.circle,
        ),
        child: Icon(
          isSaved ? Icons.favorite : Icons.favorite_border,
          color: isSaved ? Colors.red : Colors.white,
          size: 18,
        ),
      ),
    );
  }
}

class _Shimmer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFF2A2A2A),
      highlightColor: const Color(0xFF3D3D3D),
      child: const ColoredBox(color: Colors.white),
    );
  }
}
