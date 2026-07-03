package com.example.flutter_application_1
import com.example.flutter_application_1.service.ScreenCaptureService

import android.content.Intent
import android.app.Activity
import android.media.projection.MediaProjectionManager

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel

import com.example.flutter_application_1.service.BubbleService
import com.example.flutter_application_1.service.FloatingService
import com.example.flutter_application_1.service.ScreenCaptureManager

class MainActivity : FlutterActivity() {

    private lateinit var mediaProjectionManager: MediaProjectionManager

    private val REQUEST_CAPTURE = 2001

    companion object {

        var imageSink: EventChannel.EventSink? = null

    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        EventChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "vloit_ai/screen_capture"
        ).setStreamHandler(object : EventChannel.StreamHandler {

            override fun onListen(
                arguments: Any?,
                events: EventChannel.EventSink?
            ) {

                android.util.Log.d(
                    "SCREEN_CAPTURE",
                    "Flutter mulai mendengarkan EventChannel"
                )

                imageSink = events
            }

            override fun onCancel(arguments: Any?) {

                android.util.Log.d(
                    "SCREEN_CAPTURE",
                    "Flutter berhenti mendengarkan"
                )

                imageSink = null
            }

        })

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "vloit_ai/native"
        ).setMethodCallHandler { call, result ->

        when (call.method) {

            "testNative" -> {
                result.success("Halo dari Android Native!")
            }

            "showBubble" -> {
                startBubbleService()
                result.success("Bubble Service Started")
            }

            "hideBubble" -> {
                stopBubbleService()
                result.success("Bubble Service Stopped")
            }

            "isBubbleRunning" -> {
                result.success(BubbleService.isRunning)
            }

            "requestScreenCapture" -> {
                requestScreenCapture()
                result.success(true)
            }

            "closeFloatingChat" -> {
                finish()
                result.success(true)
            }

            "checkOverlayPermission" -> {

                val allowed =
                    android.provider.Settings.canDrawOverlays(this)

                result.success(allowed)
            }

            "requestOverlayPermission" -> {

                val intent = Intent(
                    android.provider.Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                    android.net.Uri.parse("package:$packageName")
                )

                startActivity(intent)

                result.success(true)
            }

            else -> {
                result.notImplemented()
            }
        }

        }
    }
    private fun startBubbleService() {
            val intent = Intent(this, BubbleService::class.java)
            startService(intent)
    }

    private fun stopBubbleService() {
    stopService(Intent(this, BubbleService::class.java))
    stopService(Intent(this, FloatingService::class.java))
    }

    private fun requestScreenCapture() {
    mediaProjectionManager =
        getSystemService(MEDIA_PROJECTION_SERVICE) as MediaProjectionManager

    startActivityForResult(
        mediaProjectionManager.createScreenCaptureIntent(),
        REQUEST_CAPTURE
    )
    }

    override fun onActivityResult(
        requestCode: Int,
        resultCode: Int,
        data: Intent?
    ) {
    super.onActivityResult(requestCode, resultCode, data)

    android.util.Log.d("SCREEN_CAPTURE", "requestCode = $requestCode")
    android.util.Log.d("SCREEN_CAPTURE", "resultCode = $resultCode")

    if (requestCode == REQUEST_CAPTURE &&
    resultCode == Activity.RESULT_OK &&
    data != null
    ) {

    ScreenCaptureManager.resultCode = resultCode
    ScreenCaptureManager.data = data

    val intent = Intent(this, ScreenCaptureService::class.java)

    if (android.os.Build.VERSION.SDK_INT >= android.os.Build.VERSION_CODES.O) {
        startForegroundService(intent)
    } else {
        startService(intent)
    }

    }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)

    if (intent.getStringExtra("action") == "capture") {
        requestScreenCapture()
    }
    }

}    