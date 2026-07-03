package com.example.flutter_application_1

import com.example.flutter_application_1.service.FloatingService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class FloatingChatActivity : FlutterActivity() {

    override fun getDartEntrypointFunctionName(): String {
        return "floatingMain"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "vloit_ai/native"
        ).setMethodCallHandler { call, result ->

            when (call.method) {

                "closeFloatingChat" -> {
                    finish()
                    result.success(true)
                }

                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        super.onDestroy()

        FloatingService.instance?.showPanel()
    }

    override fun getInitialRoute(): String {
    return if (intent.getStringExtra("mode") == "summary")
        "/summary"
    else
        "/chat"
}
}