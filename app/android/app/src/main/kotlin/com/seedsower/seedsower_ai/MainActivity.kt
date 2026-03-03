package com.seedsower.seedsower_ai

import android.app.ActivityManager
import android.content.Context
import android.os.StatFs
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.seedsower.seedsower_ai/device_info"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getMemoryInfo" -> {
                        val activityManager =
                            getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                        val memInfo = ActivityManager.MemoryInfo()
                        activityManager.getMemoryInfo(memInfo)
                        result.success(
                            mapOf(
                                "totalRam" to memInfo.totalMem,
                                "availableRam" to memInfo.availMem,
                                "isLowMemory" to memInfo.lowMemory,
                                "threshold" to memInfo.threshold
                            )
                        )
                    }
                    "getAvailableStorage" -> {
                        val path = applicationContext.filesDir.path
                        val stat = StatFs(path)
                        result.success(stat.availableBytes)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
