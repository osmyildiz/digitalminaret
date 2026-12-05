package com.osmyildiz.digitalminaret

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch

class MainActivity : FlutterActivity() {

    companion object {
        private const val LIVE_ACTIVITY_CHANNEL =
            "com.osmyildiz.digitalminaret/live_activity"
        private const val WEAR_CHANNEL =
            "com.osmyildiz.digitalminaret/wear"
    }

    private val wearScope = CoroutineScope(Dispatchers.IO)
    private var sink: SinkMission? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        sink?.dispose()
        sink = SinkMission(this, flutterEngine.dartExecutor.binaryMessenger)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LIVE_ACTIVITY_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isSupported" -> result.success(true)
                    "start", "update" -> {
                        // Flutter has already written the fresh prayer data to
                        // HomeWidgetPreferences (WidgetService.sendDataToWidget
                        // runs before this call). We render entirely from those
                        // prefs via WidgetData so the notification self-heals
                        // across day boundaries instead of trusting baked text.
                        try {
                            PrayerOngoingNotification.showFromPrefs(applicationContext)
                            result.success(true)
                        } catch (error: Throwable) {
                            result.error("NOTIF_FAILED", error.message, null)
                        }
                    }
                    "end" -> {
                        PrayerOngoingNotification.cancel(applicationContext)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WEAR_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "push" -> {
                        val args = call.arguments as? Map<*, *>
                        if (args == null) {
                            result.error("BAD_ARGS", "Missing arguments", null)
                            return@setMethodCallHandler
                        }
                        val location = args["location"] as? String ?: ""
                        @Suppress("UNCHECKED_CAST")
                        val epochs = (args["epochs"] as? Map<String, Number>)
                            ?.mapValues { it.value.toLong() } ?: emptyMap()
                        @Suppress("UNCHECKED_CAST")
                        val names = (args["names"] as? Map<String, String>) ?: emptyMap()
                        wearScope.launch {
                            WearDataPusher.push(applicationContext, location, epochs, names)
                        }
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        sink?.dispose()
        sink = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    @Deprecated("Activity result API; FlutterActivity has no registry")
    override fun onActivityResult(
        requestCode: Int,
        resultCode: Int,
        data: Intent?,
    ) {
        if (sink?.onActivityResult(requestCode, resultCode) == true) return
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }
}
