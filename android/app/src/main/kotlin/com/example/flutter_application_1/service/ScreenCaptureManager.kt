package com.example.flutter_application_1.service

import android.content.Intent

object ScreenCaptureManager {

    var resultCode: Int = 0

    var data: Intent? = null

    var latestImageBase64: String? = null

}