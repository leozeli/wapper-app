import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import '../providers/wallpaper_provider.dart';
import '../services/wallpaper_service.dart';
import '../services/wallpaper_setter.dart';

class WallpaperDetailScreen extends ConsumerStatefulWidget {
  final String url;

  const WallpaperDetailScreen({super.key, required this.url});

  @override
  ConsumerState<WallpaperDetailScreen> createState() => _WallpaperDetailScreenState();
}

class _WallpaperDetailScreenState extends ConsumerState<WallpaperDetailScreen> {
  bool _downloading = false;
  bool _settingWallpaper = false;
  String? _statusMessage;

  Future<void> _download() async {
    if (_downloading) return;
    setState(() => _downloading = true);

    try {
      // Download full-resolution PNG instead of the cache webp thumbnail
      final downloadUrl = WallpaperService.fullResUrl(widget.url);
      final response = await http.get(Uri.parse(downloadUrl));
      if (response.statusCode != 200) throw Exception('Download failed');

      final dir = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
      final filename = 'wallpaper_${DateTime.now().millisecondsSinceEpoch}.png';
      final file = File('${dir.path}/$filename');
      await file.writeAsBytes(response.bodyBytes);

      setState(() => _statusMessage = 'Saved to ${dir.path}/$filename');
    } catch (e) {
      setState(() => _statusMessage = 'Download failed: $e');
    } finally {
      setState(() => _downloading = false);
    }
  }

  Future<WallpaperTarget?> _showTargetPicker() {
    return showModalBottomSheet<WallpaperTarget>(
      context: context,
      backgroundColor: const Color(0xFF1C1C1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Set wallpaper on',
                style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            ...WallpaperTarget.values.map((t) => ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(_targetIcon(t), color: const Color(0xFF6C63FF)),
              title: Text(t.label, style: const TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(context, t),
            )),
          ],
        ),
      ),
    );
  }

  IconData _targetIcon(WallpaperTarget t) => switch (t) {
    WallpaperTarget.home => Icons.home_outlined,
    WallpaperTarget.lock => Icons.lock_outline,
    WallpaperTarget.both => Icons.layers_outlined,
  };

  Future<void> _setWallpaper() async {
    if (_settingWallpaper) return;

    WallpaperTarget target = WallpaperTarget.home;
    if (Platform.isAndroid) {
      final picked = await _showTargetPicker();
      if (picked == null) return;
      target = picked;
    }

    setState(() {
      _settingWallpaper = true;
      _statusMessage = 'Downloading full-res image...';
    });

    final (result, message) =
        await WallpaperSetter.setFromCacheUrl(widget.url, target: target);

    setState(() {
      _settingWallpaper = false;
      _statusMessage = message;
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: result == SetWallpaperResult.success
          ? const Color(0xFF4CAF50)
          : const Color(0xFFF44336),
      duration: const Duration(seconds: 3),
    ));
  }

  Future<void> _share() async {
    try {
      final response = await http.get(Uri.parse(widget.url));
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/share_wallpaper.jpg');
      await file.writeAsBytes(response.bodyBytes);
      await Share.shareXFiles([XFile(file.path)], text: 'Wallpaper from Wallwidgy');
    } catch (_) {
      await launchUrl(Uri.parse(widget.url));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSaved = ref.watch(savedWallpapersProvider.select((list) => list.contains(widget.url)));

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.black.withAlpha(128),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(128),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isSaved ? Icons.favorite : Icons.favorite_border,
                color: isSaved ? Colors.red : Colors.white,
              ),
            ),
            onPressed: () => ref.read(savedWallpapersProvider.notifier).toggle(widget.url),
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Hero(
            tag: widget.url,
            child: CachedNetworkImage(
              imageUrl: widget.url,
              fit: BoxFit.contain,
              errorWidget: (ctx, url, err) => const Icon(Icons.broken_image_outlined, color: Colors.white30, size: 80),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _BottomBar(
              downloading: _downloading,
              settingWallpaper: _settingWallpaper,
              statusMessage: _statusMessage,
              onDownload: _download,
              onSetWallpaper: _setWallpaper,
              onShare: _share,
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final bool downloading;
  final bool settingWallpaper;
  final String? statusMessage;
  final VoidCallback onDownload;
  final VoidCallback onSetWallpaper;
  final VoidCallback onShare;

  const _BottomBar({
    required this.downloading,
    required this.settingWallpaper,
    required this.statusMessage,
    required this.onDownload,
    required this.onSetWallpaper,
    required this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).padding.bottom + 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [Colors.black.withAlpha(230), Colors.transparent],
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (statusMessage != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                statusMessage!,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
          // Set as Wallpaper — primary action
          FilledButton.icon(
            onPressed: (settingWallpaper || downloading) ? null : onSetWallpaper,
            icon: settingWallpaper
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.wallpaper_rounded),
            label: Text(settingWallpaper ? 'Setting...' : 'Set as Wallpaper'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              backgroundColor: const Color(0xFF6C63FF),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: (downloading || settingWallpaper) ? null : onDownload,
                  icon: downloading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white70),
                        )
                      : const Icon(Icons.download_rounded, color: Colors.white70),
                  label: Text(
                    downloading ? 'Saving...' : 'Download',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    side: const BorderSide(color: Colors.white24),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              OutlinedButton(
                onPressed: onShare,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(44, 44),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  side: const BorderSide(color: Colors.white24),
                ),
                child: const Icon(Icons.share_rounded, color: Colors.white70),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
