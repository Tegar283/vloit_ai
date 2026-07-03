package com.example.flutter_application_1.service
import com.example.flutter_application_1.MainActivity
import android.content.Context
import android.media.projection.MediaProjection
import android.media.projection.MediaProjectionManager
import android.app.Service
import android.content.Intent
import android.os.IBinder
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.pm.ServiceInfo
import android.os.Build
import androidx.core.app.NotificationCompat
import com.example.flutter_application_1.R
import android.graphics.Bitmap
import android.graphics.PixelFormat
import android.hardware.display.DisplayManager
import android.hardware.display.VirtualDisplay
import android.media.ImageReader
import android.os.Handler
import android.os.Looper
import java.nio.ByteBuffer
import java.io.ByteArrayOutputStream
import android.util.Base64


class ScreenCaptureService : Service() {

    private var mediaProjection: MediaProjection? = null
    private var imageReader: ImageReader? = null
    private var virtualDisplay: VirtualDisplay? = null

    override fun onBind(intent: Intent?): IBinder? {
        return null
    }

        override fun onCreate() {
        super.onCreate()

        createNotificationChannel()

        val notification = NotificationCompat.Builder(this, "capture_channel")
            .setContentTitle("Vloit AI")
            .setContentText("Menganalisis layar...")
            .setSmallIcon(R.mipmap.launcher_icon)
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(
                100,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PROJECTION
            )
        } else {
            startForeground(100, notification)
        }
    }

        override fun onStartCommand(
            intent: Intent?,
            flags: Int,
            startId: Int
        ): Int {

            startCapture()

            return START_NOT_STICKY
        }

        private fun createNotificationChannel() {

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {

            val channel = NotificationChannel(
                "capture_channel",
                "Screen Capture",
                NotificationManager.IMPORTANCE_LOW
            )

            val manager = getSystemService(NotificationManager::class.java)

            manager.createNotificationChannel(channel)
        }
    }

        private fun startCapture() {

        val manager = getSystemService(
            Context.MEDIA_PROJECTION_SERVICE
        ) as MediaProjectionManager

        mediaProjection = manager.getMediaProjection(
            ScreenCaptureManager.resultCode,
            ScreenCaptureManager.data!!
        )

        mediaProjection!!.registerCallback(
            object : MediaProjection.Callback() {

                override fun onStop() {
                    super.onStop()

                    android.util.Log.d(
                        "SCREEN_CAPTURE",
                        "MediaProjection berhenti"
                    )
                }

            },
            Handler(Looper.getMainLooper())
        )

        val metrics = resources.displayMetrics

        imageReader = ImageReader.newInstance(
            metrics.widthPixels,
            metrics.heightPixels,
            PixelFormat.RGBA_8888,
            2
        )

        virtualDisplay = mediaProjection!!.createVirtualDisplay(
            "ScreenCapture",
            metrics.widthPixels,
            metrics.heightPixels,
            metrics.densityDpi,
            DisplayManager.VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR,
            imageReader!!.surface,
            null,
            Handler(Looper.getMainLooper())
        )

        android.util.Log.d(
            "SCREEN_CAPTURE",
            "VirtualDisplay berhasil dibuat"
        )

        Handler(Looper.getMainLooper()).postDelayed({

            val image = imageReader?.acquireLatestImage()

            if (image == null) {

                android.util.Log.d(
                    "SCREEN_CAPTURE",
                    "Image NULL"
                )

                return@postDelayed
            }

        val plane = image.planes[0]
        val buffer: ByteBuffer = plane.buffer

        val pixelStride = plane.pixelStride
        val rowStride = plane.rowStride
        val rowPadding = rowStride - pixelStride * metrics.widthPixels

        val bitmap = Bitmap.createBitmap(
            metrics.widthPixels + rowPadding / pixelStride,
            metrics.heightPixels,
            Bitmap.Config.ARGB_8888
        )

        bitmap.copyPixelsFromBuffer(buffer)

        val stream = ByteArrayOutputStream()

        bitmap.compress(
            Bitmap.CompressFormat.JPEG,
            90,
            stream
        )

        val base64 = Base64.encodeToString(
            stream.toByteArray(),
            Base64.NO_WRAP
        )

        android.util.Log.d(
            "SCREEN_CAPTURE",
            "Base64 Length = ${base64.length}"
        )

        android.util.Log.d(
            "SCREEN_CAPTURE",
            "Mengirim ke Flutter..."
        )

        android.util.Log.d(
            "SCREEN_CAPTURE",
            "imageSink null = ${MainActivity.imageSink == null}"
        )

        ScreenCaptureManager.latestImageBase64 = base64

    MainActivity.imageSink?.success(base64)

        image.close()

        android.util.Log.d(
            "SCREEN_CAPTURE",
            "Bitmap : ${bitmap.width} x ${bitmap.height}"
        )

        virtualDisplay?.release()
        imageReader?.close()
        mediaProjection?.stop()
        stopSelf()

        },1000)

    }

}