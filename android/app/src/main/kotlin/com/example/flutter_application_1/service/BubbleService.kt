package com.example.flutter_application_1.service

import com.example.flutter_application_1.service.FloatingService
import com.example.flutter_application_1.R
import android.graphics.PixelFormat
import android.os.Build
import android.view.MotionEvent
import android.view.Gravity
import android.view.LayoutInflater
import android.view.WindowManager
import android.widget.ImageView
import android.app.Service
import android.content.Intent
import android.os.IBinder
import android.util.Log
import android.view.View

class BubbleService : Service() {

    companion object {
        var bubbleX = 100
        var bubbleY = 300

        var isRunning = false
    }

    private lateinit var windowManager: WindowManager

    private var bubbleView: ImageView? = null

    private var moved = false

    override fun onCreate() {
    super.onCreate()

    isRunning = true

    Log.d("BubbleService", "Service dibuat")

    windowManager = getSystemService(WINDOW_SERVICE) as WindowManager

    bubbleView = ImageView(this)

    bubbleView!!.scaleType = ImageView.ScaleType.CENTER_CROP

    bubbleView!!.setImageResource(R.drawable.vloit_bulat)

    bubbleView!!.setBackgroundResource(R.drawable.bubble_background)

    createBubble()
}

    override fun onStartCommand(
        intent: Intent?,
        flags: Int,
        startId: Int
    ): Int {

        Log.d("BubbleService", "Service dijalankan")

        return START_STICKY
    }

    override fun onDestroy() {

    super.onDestroy()

    isRunning = false

    bubbleView?.let {

        windowManager.removeView(it)

    }

    Log.d("BubbleService", "Service dihentikan")
}

    override fun onBind(intent: Intent?): IBinder? {
        return null
    }

    private fun createBubble() {

    val params = WindowManager.LayoutParams(

        85,

        85,

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        else
            WindowManager.LayoutParams.TYPE_PHONE,

        WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,

        PixelFormat.TRANSLUCENT

    )

    params.gravity = Gravity.TOP or Gravity.START

    params.x = 100

    params.y = 300

    windowManager.addView(bubbleView, params)

    bubbleView!!.setOnTouchListener(object : View.OnTouchListener {

    private var initialX = 0
    private var initialY = 0
    private var initialTouchX = 0f
    private var initialTouchY = 0f

    override fun onTouch(v: View?, event: MotionEvent): Boolean {

        when (event.action) {

            MotionEvent.ACTION_DOWN -> {

                moved = false

                initialX = params.x
                initialY = params.y
                initialTouchX = event.rawX
                initialTouchY = event.rawY

                return true
            }

            MotionEvent.ACTION_MOVE -> {

                moved = true

                params.x = initialX + (event.rawX - initialTouchX).toInt()
                params.y = initialY + (event.rawY - initialTouchY).toInt()

                bubbleX = params.x
                bubbleY = params.y

                windowManager.updateViewLayout(bubbleView, params)

                FloatingService.updatePosition(
                    params.x + 100,
                    params.y
                )
                
                return true
            }

            MotionEvent.ACTION_UP -> {

                if (!moved) {

        // Tampilkan panel saja
                startService(Intent(this@BubbleService, FloatingService::class.java))

                }

                return true
        }
        }

        return false
    }
    })
    }
}