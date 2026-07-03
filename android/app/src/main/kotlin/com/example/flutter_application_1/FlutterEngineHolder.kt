package com.example.flutter_application_1

import android.content.Context
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor

object FlutterEngineHolder {

    private var engine: FlutterEngine? = null

    fun getEngine(context: Context): FlutterEngine {

        if (engine == null) {

            engine = FlutterEngine(context.applicationContext)

        engine!!.dartExecutor.executeDartEntrypoint(
            DartExecutor.DartEntrypoint(
                FlutterInjector.instance().flutterLoader().findAppBundlePath(),
                "floatingMain"
            )
        )
        }

        return engine!!
    }
}