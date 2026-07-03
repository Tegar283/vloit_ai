package com.example.flutter_application_1.service
import com.example.flutter_application_1.R
import com.example.flutter_application_1.FloatingChatActivity


import android.graphics.PixelFormat
import android.os.Build
import android.view.Gravity
import android.view.WindowManager
import android.widget.LinearLayout
import android.app.Service
import android.content.Intent
import android.os.IBinder
import android.view.LayoutInflater
import android.widget.Button
import android.widget.Toast

class FloatingService : Service() {
    
    companion object {

    var instance: FloatingService? = null

    fun updatePosition(x: Int, y: Int) {
        instance?.let {
            it.movePanel(x, y)
        }
    }
    }

    private lateinit var windowManager: WindowManager
    private lateinit var floatingView: LinearLayout

    private lateinit var params: WindowManager.LayoutParams

    override fun onBind(intent: Intent?): IBinder? {
        return null
    }

    override fun onCreate() {
    super.onCreate()

    instance = this

    windowManager = getSystemService(WINDOW_SERVICE) as WindowManager

    floatingView = LayoutInflater.from(this)
    .inflate(R.layout.floating_panel, null) as LinearLayout

    params = WindowManager.LayoutParams(
    380,
    WindowManager.LayoutParams.WRAP_CONTENT,
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O)
        WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
    else
        WindowManager.LayoutParams.TYPE_PHONE,
    WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
    PixelFormat.TRANSLUCENT
        )

    params.gravity = Gravity.TOP or Gravity.START

    params.x = BubbleService.bubbleX + 100
    params.y = BubbleService.bubbleY

    windowManager.addView(floatingView, params)

    val btnAskAI = floatingView.findViewById<Button>(R.id.btnAskAI)

    val btnSummary = floatingView.findViewById<Button>(R.id.btnSummary)

    val btnClose = floatingView.findViewById<Button>(R.id.btnClose)

    btnAskAI.setOnClickListener {

        val intent = Intent(this, FloatingChatActivity::class.java)

        intent.putExtra("mode", "chat")

        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

        startActivity(intent)

        floatingView.visibility = android.view.View.GONE
    }

    btnSummary.setOnClickListener {

        val intent = Intent(this, FloatingChatActivity::class.java)

        intent.putExtra("mode", "summary")

        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

        startActivity(intent)

        floatingView.visibility = android.view.View.GONE
    }

    btnClose.setOnClickListener {
        Toast.makeText(this, "Tutup", Toast.LENGTH_SHORT).show()
        stopSelf()
    }

    }   

    override fun onDestroy() {
    super.onDestroy()

    if (::floatingView.isInitialized) {
        windowManager.removeView(floatingView)
    }

    instance = null
    }

    private fun movePanel(x: Int, y: Int) {

    if (!::floatingView.isInitialized) return

    params.x = x
    params.y = y

    windowManager.updateViewLayout(floatingView, params)
    }

    fun showPanel() {
        if (::floatingView.isInitialized) {
            floatingView.visibility = android.view.View.VISIBLE
        }
    }

}