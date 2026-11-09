package com.osmyildiz.digitalminaret

import android.Manifest
import android.app.Activity
import android.app.KeyguardManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Matrix
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.ExifInterface
import android.media.MediaRecorder
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.util.Log
import androidx.core.content.ContextCompat
import androidx.core.content.FileProvider
import com.google.mediapipe.framework.image.BitmapImageBuilder
import com.google.mediapipe.tasks.audio.audioclassifier.AudioClassifier
import com.google.mediapipe.tasks.components.containers.AudioData
import com.google.mediapipe.tasks.components.containers.Embedding
import com.google.mediapipe.tasks.core.BaseOptions
import com.google.mediapipe.tasks.vision.core.RunningMode
import com.google.mediapipe.tasks.vision.imageembedder.ImageEmbedder
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.util.concurrent.Executors
import kotlin.math.max
import kotlin.math.min

/**
 * Native side of the "sink" alarm mission on Android, the twin of
 * `ios/Runner/SinkMission.swift`: the user photographs their own sink and
 * lets the water run to stop the alarm.
 *
 * Everything stays on the phone. Photos are compared with Google
 * MediaPipe's image embedder (MobileNetV3-small, bundled), and the water is
 * heard with MediaPipe's audio classifier (YAMNet, bundled). Dart owns the
 * flow and the thresholds; this side only captures, measures and reports.
 *
 * Method channel `…/sink`:
 *   - `isSupported` → Boolean (a camera app can take the picture)
 *   - `capturePhoto` {path} → Boolean (true = saved, false = cancelled)
 *   - `distances` {candidate, references} → [Double], 1 − cosine
 *     similarity of the embeddings (0 = same, ~1 = unrelated), one per
 *     reference that could be read
 *   - `requestMicrophone` is answered in Dart (permission_handler)
 * Event channel `…/sink_water`: while listened to, the microphone runs and
 * each 0.75 s brings {water: 0…1, top: label}.
 */
class SinkMission(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : EventChannel.StreamHandler {

    companion object {
        const val METHOD_CHANNEL = "com.osmyildiz.digitalminaret/sink"
        const val EVENT_CHANNEL = "com.osmyildiz.digitalminaret/sink_water"
        const val CAPTURE_REQUEST = 7401

        private const val EMBEDDER_MODEL = "mobilenet_v3_small.tflite"
        private const val AUDIO_MODEL = "yamnet.tflite"
        private const val MAX_SIDE = 1280

        /** YAMNet (AudioSet) labels counted as running water, matching the
         *  iOS classifier's water labels (checked against the model's label
         *  list on 2026-11-09). */
        val WATER_LABELS = setOf(
            "Water", "Water tap, faucet", "Sink (filling or washing)",
            "Bathtub (filling or washing)", "Liquid", "Splash, splatter",
            "Pour", "Trickle, dribble", "Fill (with liquid)", "Spray",
        )
    }

    private val context: Context = activity.applicationContext
    private val main = Handler(Looper.getMainLooper())
    private val worker = Executors.newSingleThreadExecutor()
    private var embedder: ImageEmbedder? = null

    private var pendingResult: MethodChannel.Result? = null
    private var pendingPath: String? = null
    private var pendingShot: File? = null

    private var listener: WaterListener? = null

    init {
        MethodChannel(messenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result -> handle(call, result) }
        EventChannel(messenger, EVENT_CHANNEL).setStreamHandler(this)
    }

    private fun cameraIntent(): Intent? {
        val keyguard =
            context.getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
        // On the lock screen ask for the camera's secure mode, so the user
        // doesn't have to unlock first; fall back to the normal camera.
        val actions = if (keyguard.isKeyguardLocked) {
            listOf(
                MediaStore.ACTION_IMAGE_CAPTURE_SECURE,
                MediaStore.ACTION_IMAGE_CAPTURE,
            )
        } else {
            listOf(MediaStore.ACTION_IMAGE_CAPTURE)
        }
        return actions.map { Intent(it) }
            .firstOrNull { it.resolveActivity(context.packageManager) != null }
    }

    private val supported: Boolean
        get() = Build.VERSION.SDK_INT >= Build.VERSION_CODES.N &&
            context.packageManager
                .hasSystemFeature(PackageManager.FEATURE_CAMERA_ANY) &&
            cameraIntent() != null

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "isSupported" -> result.success(supported)
            "capturePhoto" -> {
                val path = call.argument<String>("path")
                if (path == null) {
                    result.error("ARGS", "path missing", null)
                } else {
                    capturePhoto(path, result)
                }
            }
            "distances" -> {
                val candidate = call.argument<String>("candidate")
                val references = call.argument<List<String>>("references")
                if (candidate == null || references == null) {
                    result.error("ARGS", "paths missing", null)
                    return
                }
                worker.execute {
                    val out = try {
                        distances(candidate, references)
                    } catch (_: Throwable) {
                        emptyList()
                    }
                    main.post { result.success(out) }
                }
            }
            else -> result.notImplemented()
        }
    }

    // ---- Camera ----

    private fun capturePhoto(path: String, result: MethodChannel.Result) {
        val intent = if (supported) cameraIntent() else null
        if (intent == null) {
            result.error("UNSUPPORTED", "No camera", null)
            return
        }
        // Only the live camera app: no gallery, so an old picture can't be
        // used. The shot goes to the cache and is redrawn into [path].
        val shot = File(context.cacheDir, "sink/shot.jpg")
        shot.parentFile?.mkdirs()
        shot.delete()
        val uri = FileProvider.getUriForFile(
            context, "${context.packageName}.sink", shot,
        )
        intent.putExtra(MediaStore.EXTRA_OUTPUT, uri)
        intent.addFlags(
            Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                Intent.FLAG_GRANT_READ_URI_PERMISSION,
        )
        pendingResult?.success(false)
        pendingResult = result
        pendingPath = path
        pendingShot = shot
        try {
            activity.startActivityForResult(intent, CAPTURE_REQUEST)
        } catch (_: SecurityException) {
            clearPending()?.error("CAMERA_DENIED", null, null)
        } catch (e: Throwable) {
            clearPending()?.error("UNSUPPORTED", e.message, null)
        }
    }

    private fun clearPending(): MethodChannel.Result? {
        val r = pendingResult
        pendingResult = null
        return r
    }

    /** From [MainActivity.onActivityResult]; true when it was ours. */
    fun onActivityResult(requestCode: Int, resultCode: Int): Boolean {
        if (requestCode != CAPTURE_REQUEST) return false
        val result = clearPending() ?: return true
        val path = pendingPath
        val shot = pendingShot
        if (resultCode != Activity.RESULT_OK || path == null || shot == null ||
            !shot.exists() || shot.length() == 0L
        ) {
            result.success(false)
            return true
        }
        worker.execute {
            val ok = try {
                writeUpright(shot, File(path))
            } catch (_: Throwable) {
                false
            }
            shot.delete()
            main.post {
                if (ok) {
                    result.success(true)
                } else {
                    result.error("SAVE_FAILED", "write", null)
                }
            }
        }
        return true
    }

    /** Redraw upright at most [MAX_SIDE] px on the long side, as on iOS. */
    private fun writeUpright(source: File, target: File): Boolean {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(source.path, bounds)
        var sample = 1
        while (max(bounds.outWidth, bounds.outHeight) / (sample * 2) >=
            MAX_SIDE
        ) {
            sample *= 2
        }
        val decoded = BitmapFactory.decodeFile(
            source.path, BitmapFactory.Options().apply { inSampleSize = sample },
        ) ?: return false
        val rotation = when (
            ExifInterface(source.path).getAttributeInt(
                ExifInterface.TAG_ORIENTATION,
                ExifInterface.ORIENTATION_NORMAL,
            )
        ) {
            ExifInterface.ORIENTATION_ROTATE_90 -> 90f
            ExifInterface.ORIENTATION_ROTATE_180 -> 180f
            ExifInterface.ORIENTATION_ROTATE_270 -> 270f
            else -> 0f
        }
        val scale = min(
            1f,
            MAX_SIDE.toFloat() / max(decoded.width, decoded.height),
        )
        val matrix = Matrix().apply {
            postScale(scale, scale)
            postRotate(rotation)
        }
        val upright = Bitmap.createBitmap(
            decoded, 0, 0, decoded.width, decoded.height, matrix, true,
        )
        target.parentFile?.mkdirs()
        val tmp = File(target.path + ".part")
        FileOutputStream(tmp).use {
            upright.compress(Bitmap.CompressFormat.JPEG, 85, it)
        }
        return tmp.renameTo(target)
    }

    // ---- Embeddings ----

    private fun embedder(): ImageEmbedder = embedder
        ?: ImageEmbedder.createFromOptions(
            context,
            ImageEmbedder.ImageEmbedderOptions.builder()
                .setBaseOptions(
                    BaseOptions.builder()
                        .setModelAssetPath(EMBEDDER_MODEL).build(),
                )
                .setRunningMode(RunningMode.IMAGE)
                .setL2Normalize(true)
                .build(),
        ).also { embedder = it }

    private fun embed(path: String): Embedding? {
        val bitmap = BitmapFactory.decodeFile(path) ?: return null
        val image = BitmapImageBuilder(bitmap).build()
        return embedder().embed(image).embeddingResult().embeddings()
            .firstOrNull()
    }

    private fun distances(candidate: String, references: List<String>):
        List<Double> {
        val c = embed(candidate) ?: return emptyList()
        return references.mapNotNull { ref ->
            embed(ref)?.let { 1.0 - ImageEmbedder.cosineSimilarity(c, it) }
        }
    }

    // ---- Water sound ----

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        val granted = ContextCompat.checkSelfPermission(
            context, Manifest.permission.RECORD_AUDIO,
        ) == PackageManager.PERMISSION_GRANTED
        if (!granted) {
            events.error("MIC_DENIED", null, null)
            return
        }
        listener?.stop()
        listener = WaterListener(context, AUDIO_MODEL, WATER_LABELS) { w, top ->
            main.post { events.success(mapOf("water" to w, "top" to top)) }
        }.also {
            try {
                it.start()
            } catch (e: Throwable) {
                Log.w("SinkMission", "water listener failed to start", e)
                listener = null
                events.error("MIC_FAILED", e.message, null)
            }
        }
    }

    override fun onCancel(arguments: Any?) {
        listener?.stop()
        listener = null
    }

    fun dispose() {
        listener?.stop()
        listener = null
        worker.execute {
            embedder?.close()
            embedder = null
        }
        worker.shutdown()
    }
}

/**
 * Microphone (16 kHz mono) → YAMNet → "how much does this sound like running
 * water" (the highest score among [waterLabels]). YAMNet looks at 0.975 s;
 * a report goes out every 0.75 s over the latest 0.975 s, like iOS.
 */
private class WaterListener(
    private val context: Context,
    private val model: String,
    private val waterLabels: Set<String>,
    private val report: (Double, String) -> Unit,
) {
    private val rate = 16000
    private val window = 15600 // 0.975 s, YAMNet's input
    private val hop = 12000 // 0.75 s
    @Volatile private var running = false
    @Volatile private var record: AudioRecord? = null

    fun start() {
        val classifier = AudioClassifier.createFromOptions(
            context,
            AudioClassifier.AudioClassifierOptions.builder()
                .setBaseOptions(
                    BaseOptions.builder().setModelAssetPath(model).build(),
                )
                // No setMaxResults: unset means every label (-1 throws
                // here, unlike in the Python API).
                .build(),
        )
        val minBuffer = AudioRecord.getMinBufferSize(
            rate, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_FLOAT,
        )
        @Suppress("MissingPermission") // checked by the caller
        val record = AudioRecord(
            MediaRecorder.AudioSource.MIC, rate, AudioFormat.CHANNEL_IN_MONO,
            AudioFormat.ENCODING_PCM_FLOAT, max(minBuffer, hop * 4 * 2),
        )
        if (record.state != AudioRecord.STATE_INITIALIZED) {
            record.release()
            classifier.close()
            throw IllegalStateException("microphone unavailable")
        }
        record.startRecording()
        this.record = record
        running = true
        Thread {
            val ring = FloatArray(window)
            val chunk = FloatArray(hop)
            val format = AudioData.AudioDataFormat.builder()
                .setNumOfChannels(1).setSampleRate(rate.toFloat()).build()
            try {
                while (running) {
                    var got = 0
                    while (running && got < hop) {
                        val n = record.read(
                            chunk, got, hop - got, AudioRecord.READ_BLOCKING,
                        )
                        if (n < 0) throw IllegalStateException("read $n")
                        got += n
                    }
                    if (!running) break
                    // Keep the latest 0.975 s: shift left, append the chunk.
                    System.arraycopy(ring, hop, ring, 0, window - hop)
                    System.arraycopy(chunk, 0, ring, window - hop, hop)
                    val data = AudioData.create(format, window)
                    data.load(ring)
                    val categories = classifier.classify(data)
                        .classificationResults().firstOrNull()
                        ?.classifications()?.firstOrNull()?.categories()
                        ?: continue
                    val water = categories
                        .filter { it.categoryName() in waterLabels }
                        .maxOfOrNull { it.score().toDouble() } ?: 0.0
                    val top = categories.maxByOrNull { it.score() }
                        ?.categoryName() ?: ""
                    report(water, top)
                }
            } catch (e: Throwable) {
                // Stopped or the microphone went away; Dart's round timer
                // brings the alarm back.
                if (running) Log.w("SinkMission", "water listener stopped", e)
            } finally {
                this.record = null
                try {
                    record.stop()
                } catch (_: Throwable) {
                }
                record.release()
                classifier.close()
            }
        }.apply {
            name = "sink-water"
            start()
        }
    }

    /** Stopping the recording also wakes a blocked read. */
    fun stop() {
        running = false
        try {
            record?.stop()
        } catch (_: Throwable) {
        }
    }
}
