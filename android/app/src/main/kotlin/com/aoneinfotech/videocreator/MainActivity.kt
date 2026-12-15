package com.aoneinfotech.videocreator

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.media.audiofx.NoiseSuppressor
import android.media.audiofx.AutomaticGainControl

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.app.audio_effects"
    private var noiseSuppressor: NoiseSuppressor? = null
    private var agc: AutomaticGainControl? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "enableNoiseSuppressor" -> {
                    val audioSessionId = call.argument<Int>("audioSessionId")
                    if (audioSessionId != null && NoiseSuppressor.isAvailable()) {
                        try {
                            releaseNoiseSuppressor()
                            noiseSuppressor = NoiseSuppressor.create(audioSessionId)
                            noiseSuppressor?.enabled = true
                            result.success(true)
                        } catch (e: Exception) {
                            result.success(false)
                        }
                    } else {
                        result.success(false)
                    }
                }
                "disableNoiseSuppressor" -> {
                    releaseNoiseSuppressor()
                    result.success(true)
                }
                "enableAGC" -> {
                    val audioSessionId = call.argument<Int>("audioSessionId")
                    if (audioSessionId != null && AutomaticGainControl.isAvailable()) {
                        try {
                            releaseAGC()
                            agc = AutomaticGainControl.create(audioSessionId)
                            agc?.enabled = true
                            result.success(true)
                        } catch (e: Exception) {
                            result.success(false)
                        }
                    } else {
                        result.success(false)
                    }
                }
                "disableAGC" -> {
                    releaseAGC()
                    result.success(true)
                }
                "isNoiseSuppressorAvailable" -> {
                    result.success(NoiseSuppressor.isAvailable())
                }
                "isAGCAvailable" -> {
                    result.success(AutomaticGainControl.isAvailable())
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun releaseNoiseSuppressor() {
        noiseSuppressor?.release()
        noiseSuppressor = null
    }

    private fun releaseAGC() {
        agc?.release()
        agc = null
    }

    override fun onDestroy() {
        releaseNoiseSuppressor()
        releaseAGC()
        super.onDestroy()
    }
}
