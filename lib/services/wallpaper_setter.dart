import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'wallpaper_service.dart';

enum SetWallpaperResult { success, failed, unsupported }

enum WallpaperTarget {
  home(1, 'Home Screen'),
  lock(2, 'Lock Screen'),
  both(3, 'Home + Lock Screen');

  final int flag;
  final String label;
  const WallpaperTarget(this.flag, this.label);
}

class WallpaperSetter {
  static Future<(SetWallpaperResult, String)> setFromCacheUrl(
      String cacheUrl, {WallpaperTarget target = WallpaperTarget.home}) async {
    final fullUrl = WallpaperService.fullResUrl(cacheUrl);
    final imagePath = await _downloadToStable(fullUrl);
    if (imagePath == null) {
      return (SetWallpaperResult.failed, 'Download failed');
    }

    if (Platform.isLinux) return _setLinux(imagePath);
    if (Platform.isAndroid) return _setAndroid(imagePath, target.flag);
    return (SetWallpaperResult.unsupported,
        'Unsupported: ${Platform.operatingSystem}');
  }

  static Future<String?> _downloadToStable(String url) async {
    try {
      final response =
          await http.get(Uri.parse(url)).timeout(const Duration(seconds: 30));
      if (response.statusCode != 200) return null;
      final dir = await _wallpaperDir();
      final name = url.split('/').last;
      final file = File('${dir.path}/$name');
      await file.writeAsBytes(response.bodyBytes);
      return file.path;
    } catch (_) {
      return null;
    }
  }

  static Future<Directory> _wallpaperDir() async {
    if (Platform.isAndroid) {
      // On Android use app's files directory (no external storage permission needed)
      final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/wallpapers');
      if (!await dir.exists()) await dir.create(recursive: true);
      return dir;
    }
    final home = Platform.environment['HOME'] ??
        (await getApplicationDocumentsDirectory()).path;
    final dir = Directory('$home/Pictures/wallpapers/app');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static Future<(SetWallpaperResult, String)> _setLinux(
      String imagePath) async {
    try {
      // Kill existing swaybg
      await Process.run('pkill', ['-f', 'swaybg']);
      await Future.delayed(const Duration(milliseconds: 300));

      final env = Map<String, String>.from(Platform.environment);

      // Start new swaybg detached so it outlives the Flutter process
      await Process.start(
        'swaybg',
        ['-i', imagePath, '-m', 'fill'],
        environment: env,
        mode: ProcessStartMode.detached,
      );

      debugPrint('swaybg: $imagePath');
      return (SetWallpaperResult.success, 'Wallpaper set!');
    } catch (e) {
      return (SetWallpaperResult.failed, 'swaybg error: $e');
    }
  }

  static const _channel = MethodChannel('wallpaper/set');

  static Future<(SetWallpaperResult, String)> _setAndroid(
      String imagePath, int flag) async {
    try {
      final msg = await _channel.invokeMethod<String>(
        'setWallpaper',
        {'path': imagePath, 'flag': flag},
      );
      return (SetWallpaperResult.success, msg ?? 'Wallpaper set!');
    } on PlatformException catch (e) {
      return (SetWallpaperResult.failed, 'Failed: ${e.message}');
    } catch (e) {
      return (SetWallpaperResult.failed, 'Failed: $e');
    }
  }
}
