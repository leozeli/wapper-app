import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'wallpaper_service.dart';

enum SetWallpaperResult { success, failed, unsupported }

class WallpaperSetter {
  static Future<(SetWallpaperResult, String)> setFromCacheUrl(
      String cacheUrl) async {
    final fullUrl = WallpaperService.fullResUrl(cacheUrl);
    final imagePath = await _downloadToStable(fullUrl);
    if (imagePath == null) {
      return (SetWallpaperResult.failed, 'Download failed');
    }

    if (Platform.isLinux) return _setLinux(imagePath);
    if (Platform.isAndroid) return _setAndroid(imagePath);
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

  static Future<(SetWallpaperResult, String)> _setAndroid(
      String imagePath) async {
    try {
      final result = await Process.run('am', [
        'start',
        '-a', 'android.intent.action.ATTACH_DATA',
        '-d', 'file://$imagePath',
        '-t', 'image/png',
      ]);
      if (result.exitCode == 0) {
        return (SetWallpaperResult.success, 'Set wallpaper dialog opened');
      }
      return (SetWallpaperResult.failed, 'Error: ${result.stderr}');
    } catch (e) {
      return (SetWallpaperResult.failed, 'Failed: $e');
    }
  }
}
