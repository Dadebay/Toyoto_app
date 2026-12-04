package com.gurbanov.carcare

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            WIDGET_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "syncWidgetSession" -> {
                    val signedIn = call.argument<Boolean>("signedIn") ?: false
                    val locked = call.argument<Boolean>("locked") ?: true
                    getSharedPreferences(WIDGET_PREFERENCES, MODE_PRIVATE)
                        .edit()
                        .putBoolean(KEY_SIGNED_IN, signedIn)
                        .putBoolean(KEY_LOCKED, locked)
                        .apply()
                    CarCareWidgetProvider.updateAllWidgets(this)
                    result.success(null)
                }

                else -> result.notImplemented()
            }
        }
    }

    companion object {
        const val WIDGET_CHANNEL = "com.dadebay.carcare/widget"
        const val WIDGET_PREFERENCES = "carcare_widget"
        const val KEY_LOCKED = "vehicle_locked"
        const val KEY_SIGNED_IN = "signed_in"
    }
}
