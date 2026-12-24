package tr.gov.egm.polis_radyosu

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.audiofx.Visualizer
import android.net.Uri
import android.net.wifi.WifiManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.Settings
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import com.ryanheise.audioservice.AudioServiceActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.math.hypot
import kotlin.math.ln

class MainActivity : AudioServiceActivity() {
    private val channelName = "tr.gov.egm.polis_radyosu/background"
    private val spectrumChannelName = "tr.gov.egm.polis_radyosu/spectrum"
    private val recordAudioReqCode = 4102

    private var wifiLock: WifiManager.WifiLock? = null
    private var wakeLock: PowerManager.WakeLock? = null

    private var visualizer: Visualizer? = null
    private var spectrumSink: EventChannel.EventSink? = null
    private var pendingSessionId: Int? = null
    private var isResumed = true
    private var permissionRequestedOnce = false
    private val visLock = Any()
    private val mainHandler = Handler(Looper.getMainLooper())
    private val smoothed = DoubleArray(32)

    override fun onResume() {
        super.onResume()
        isResumed = true
        val sid = pendingSessionId
        if (sid != null && sid != 0) {
            startSpectrum(sid)
        }
    }

    override fun onPause() {
        isResumed = false
        stopVisualizer()
        super.onPause()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, spectrumChannelName)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    spectrumSink = events
                }

                override fun onCancel(arguments: Any?) {
                    spectrumSink = null
                    stopVisualizer()
                }
            })

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "acquireLocks" -> {
                        acquireLocks()
                        result.success(true)
                    }
                    "releaseLocks" -> {
                        releaseLocks()
                        result.success(true)
                    }
                    "startSpectrum" -> {
                        val sessionId = (call.arguments as? Int) ?: 0
                        startSpectrum(sessionId)
                        result.success(true)
                    }
                    "stopSpectrum" -> {
                        pendingSessionId = null
                        stopVisualizer()
                        result.success(true)
                    }
                    "shareFile" -> {
                        val path = call.arguments as? String
                        if (path.isNullOrEmpty()) {
                            result.success(false)
                        } else {
                            result.success(shareAudioFile(path))
                        }
                    }
                    "isIgnoringBatteryOptimizations" -> {
                        val pm = getSystemService(Context.POWER_SERVICE) as PowerManager
                        result.success(pm.isIgnoringBatteryOptimizations(packageName))
                    }
                    "requestIgnoreBatteryOptimizations" -> {
                        try {
                            val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                                data = Uri.parse("package:$packageName")
                            }
                            startActivity(intent)
                            result.success(true)
                        } catch (_: Exception) {
                            try {
                                startActivity(Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS))
                                result.success(true)
                            } catch (_: Exception) {
                                result.success(false)
                            }
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun shareAudioFile(path: String): Boolean {
        return try {
            val file = File(path)
            if (!file.exists()) return false
            val uri = FileProvider.getUriForFile(
                this,
                "$packageName.fileprovider",
                file
            )
            val mime = when {
                path.endsWith(".mp3", ignoreCase = true) -> "audio/mpeg"
                path.endsWith(".aac", ignoreCase = true) -> "audio/aac"
                path.endsWith(".ogg", ignoreCase = true) -> "audio/ogg"
                else -> "audio/*"
            }
            val shareIntent = Intent(Intent.ACTION_SEND).apply {
                type = mime
                putExtra(Intent.EXTRA_STREAM, uri)
                putExtra(Intent.EXTRA_SUBJECT, "Türkiye Polis Radyosu Kaydı")
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            startActivity(Intent.createChooser(shareIntent, "Kaydı Paylaş"))
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun startSpectrum(sessionId: Int) {
        pendingSessionId = sessionId
        if (!isResumed) return
        val granted = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.RECORD_AUDIO
        ) == PackageManager.PERMISSION_GRANTED

        if (!granted) {
            if (!permissionRequestedOnce) {
                permissionRequestedOnce = true
                try {
                    ActivityCompat.requestPermissions(
                        this,
                        arrayOf(Manifest.permission.RECORD_AUDIO),
                        recordAudioReqCode
                    )
                } catch (_: Throwable) {}
            }
            return
        }
        startVisualizer(sessionId)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == recordAudioReqCode &&
            grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED &&
            isResumed
        ) {
            pendingSessionId?.let { startVisualizer(it) }
        }
    }

    private fun startVisualizer(sessionId: Int) {
        synchronized(visLock) {
            stopVisualizerLocked()
            if (!isResumed || sessionId == 0) return
            try {
                val vis = Visualizer(sessionId)
                val range = Visualizer.getCaptureSizeRange()
                val captureSize = range[1].coerceAtMost(512).coerceAtLeast(range[0])
                vis.captureSize = captureSize
                val rate = (Visualizer.getMaxCaptureRate() / 2).coerceAtLeast(10000)

                vis.setDataCaptureListener(
                    object : Visualizer.OnDataCaptureListener {
                        override fun onWaveFormDataCapture(
                            v: Visualizer?,
                            waveform: ByteArray?,
                            samplingRate: Int
                        ) {}

                        override fun onFftDataCapture(
                            v: Visualizer?,
                            fft: ByteArray?,
                            samplingRate: Int
                        ) {
                            try {
                                if (!isResumed || fft == null || fft.size < 4) return
                                val sink = spectrumSink ?: return
                                val nBins = fft.size / 2
                                val bands = DoubleArray(32)
                                for (b in 0 until 32) {
                                    val startBin = (1 + (b * (nBins - 2)) / 32).coerceIn(1, nBins - 1)
                                    val endBin = (1 + ((b + 1) * (nBins - 2)) / 32).coerceIn(startBin + 1, nBins)
                                    var sum = 0.0
                                    var count = 0
                                    for (k in startBin until endBin) {
                                        val r = fft[2 * k].toDouble()
                                        val im = fft[2 * k + 1].toDouble()
                                        sum += hypot(r, im)
                                        count++
                                    }
                                    val avg = if (count > 0) sum / count else 0.0
                                    val norm = (ln(1.0 + avg * 1.4) / 4.2).coerceIn(0.0, 1.0)
                                    smoothed[b] = smoothed[b] * 0.45 + norm * 0.55
                                    bands[b] = smoothed[b]
                                }
                                val payload = bands.toList()
                                mainHandler.post {
                                    try {
                                        if (isResumed && spectrumSink === sink) {
                                            sink.success(payload)
                                        }
                                    } catch (_: Throwable) {}
                                }
                            } catch (_: Throwable) {}
                        }
                    },
                    rate,
                    false,
                    true
                )
                vis.enabled = true
                visualizer = vis
            } catch (_: Throwable) {
                stopVisualizerLocked()
            }
        }
    }

    private fun stopVisualizer() {
        synchronized(visLock) {
            stopVisualizerLocked()
        }
    }

    private fun stopVisualizerLocked() {
        try {
            visualizer?.enabled = false
        } catch (_: Throwable) {}
        try {
            visualizer?.release()
        } catch (_: Throwable) {}
        visualizer = null
        for (i in smoothed.indices) smoothed[i] = 0.0
    }

    private fun acquireLocks() {
        try {
            if (wifiLock == null) {
                val wm = applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager
                val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    WifiManager.WIFI_MODE_FULL_LOW_LATENCY
                } else {
                    @Suppress("DEPRECATION")
                    WifiManager.WIFI_MODE_FULL_HIGH_PERF
                }
                wifiLock = wm.createWifiLock(mode, "polis_radyosu:wifi_lock").apply {
                    setReferenceCounted(false)
                }
            }
            if (wifiLock?.isHeld == false) {
                wifiLock?.acquire()
            }
        } catch (_: Exception) {}

        try {
            if (wakeLock == null) {
                val pm = applicationContext.getSystemService(Context.POWER_SERVICE) as PowerManager
                wakeLock = pm.newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "polis_radyosu:wake_lock").apply {
                    setReferenceCounted(false)
                }
            }
            if (wakeLock?.isHeld == false) {
                wakeLock?.acquire(6 * 60 * 60 * 1000L)
            }
        } catch (_: Exception) {}
    }

    private fun releaseLocks() {
        try {
            if (wifiLock?.isHeld == true) wifiLock?.release()
        } catch (_: Exception) {}
        try {
            if (wakeLock?.isHeld == true) wakeLock?.release()
        } catch (_: Exception) {}
    }

    override fun onDestroy() {
        stopVisualizer()
        releaseLocks()
        super.onDestroy()
    }
}
