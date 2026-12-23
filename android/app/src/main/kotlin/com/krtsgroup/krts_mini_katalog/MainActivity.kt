package com.krtsgroup.krts_mini_katalog

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val preferences = getSharedPreferences("krts_catalog", MODE_PRIVATE)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.krtsgroup.krts_mini_katalog/store")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "read" -> result.success(preferences.getString("snapshot", null))
                    "write" -> {
                        val snapshot = call.arguments as? String
                        if (snapshot == null) result.error("INVALID_DATA", "Missing snapshot", null)
                        else if (preferences.edit().putString("snapshot", snapshot).commit()) result.success(null)
                        else result.error("WRITE_FAILED", "Local data could not be saved", null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
