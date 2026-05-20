package com.wallpaper.wallpaper_app

import android.app.WallpaperManager
import android.graphics.BitmapFactory
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {

    private val CHANNEL = "wallpaper/set"
    private val TAG = "WallpaperSetter"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setWallpaper" -> {
                        val path = call.argument<String>("path")
                        if (path == null) {
                            result.error("INVALID_ARG", "path is required", null)
                            return@setMethodCallHandler
                        }
                        // flag: 1=home, 2=lock, 3=both
                        val flag = call.argument<Int>("flag") ?: WallpaperManager.FLAG_SYSTEM
                        Thread {
                            try {
                                val file = File(path)
                                if (!file.exists()) throw Exception("File not found: $path")

                                val opts = BitmapFactory.Options().apply { inPreferredConfig = android.graphics.Bitmap.Config.ARGB_8888 }
                                val bitmap = BitmapFactory.decodeFile(path, opts)
                                    ?: throw Exception("Cannot decode image at $path")

                                Log.d(TAG, "setBitmap: ${bitmap.width}x${bitmap.height}, flag=$flag")
                                val wm = WallpaperManager.getInstance(applicationContext)
                                wm.setBitmap(bitmap, null, true, flag)
                                bitmap.recycle()

                                runOnUiThread { result.success("Wallpaper set!") }
                            } catch (e: SecurityException) {
                                Log.e(TAG, "SecurityException: ${e.message}")
                                runOnUiThread { result.error("PERMISSION_DENIED", "SET_WALLPAPER permission denied: ${e.message}", null) }
                            } catch (e: Exception) {
                                Log.e(TAG, "Exception: ${e.message}", e)
                                runOnUiThread { result.error("SET_FAILED", "${e.javaClass.simpleName}: ${e.message}", null) }
                            }
                        }.start()
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
