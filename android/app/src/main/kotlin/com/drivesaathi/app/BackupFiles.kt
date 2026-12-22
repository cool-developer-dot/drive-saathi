package com.drivesaathi.app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ContentResolver
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import android.system.ErrnoException
import android.system.OsConstants
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileNotFoundException
import java.io.IOException
import java.util.concurrent.Executors

/**
 * Answers the Dart side's `com.drivesaathi.app/backup` channel. Files go in
 * and out through Android's own file picker, so no storage permission is
 * needed:
 * - directories: the cache folder, and the folder Android never backs up.
 * - pick: the picker; copies the chosen file into the cache.
 * - picksByHolding: true on Android 7, where a tap opens a zip like a folder
 *   and only pressing and holding selects it.
 * - save: the "save as" picker; writes a finished backup there.
 * - takeOpened: the file another app asked to open here, copied the same way.
 *   "opened" is sent to Dart when one arrives while the app is running.
 *
 * Nothing here looks inside a file. The size is capped while copying, and
 * the Dart side checks everything else.
 */
class BackupFiles(private val activity: Activity, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, CHANNEL)
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    // Google changed this in Android 8.
    private val picksByHolding = Build.VERSION.SDK_INT < Build.VERSION_CODES.O

    private var picking: Pending? = null
    private var saving: Pending? = null
    private var opened: Uri? = null

    private class Pending(val result: MethodChannel.Result, val call: MethodCall)

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "directories" -> result.success(
                    mapOf(
                        "cache" to activity.cacheDir.path,
                        "noBackup" to activity.noBackupFilesDir.path,
                    ),
                )
                "picksByHolding" -> result.success(picksByHolding)
                "pick" -> pick(Pending(result, call))
                "save" -> save(Pending(result, call))
                "takeOpened" -> {
                    val uri = opened
                    opened = null
                    if (uri == null) result.success(null) else copyIn(uri, call, result)
                }
                else -> result.notImplemented()
            }
        }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        worker.shutdown()
    }

    /** Remembers the file in a "view" intent until Dart asks for it. */
    fun offer(intent: Intent?) {
        if (intent?.action != Intent.ACTION_VIEW) return
        // Opening the app again from the recents list repeats the old intent.
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return
        offer(intent.data ?: return)
    }

    private fun offer(uri: Uri) {
        // A file path could name the app's own private files.
        if (uri.scheme != ContentResolver.SCHEME_CONTENT) return
        opened = uri
        channel.invokeMethod("opened", null)
    }

    private fun pick(pending: Pending) {
        picking?.result?.success(null)
        picking = pending
        // Any type: some apps save a zip without marking it as one.
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
            // Android 7 allows holding only when several files may be chosen.
            .putExtra(Intent.EXTRA_ALLOW_MULTIPLE, picksByHolding)
        if (!start(intent, PICK)) {
            picking = null
            pending.result.error("failed", "no file picker", null)
        }
    }

    private fun save(pending: Pending) {
        saving?.result?.success(false)
        saving = pending
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("application/zip")
            .putExtra(Intent.EXTRA_TITLE, pending.call.argument<String>("name"))
        if (!start(intent, SAVE)) {
            saving = null
            pending.result.error("failed", "no file picker", null)
        }
    }

    private fun start(intent: Intent, request: Int): Boolean = try {
        activity.startActivityForResult(intent, request)
        true
    } catch (_: ActivityNotFoundException) {
        false
    }

    /** True when the result was for one of the pickers above. */
    fun onActivityResult(request: Int, resultCode: Int, data: Intent?): Boolean {
        if (request != PICK && request != SAVE) return false
        val uri = if (resultCode == Activity.RESULT_OK) {
            data?.data ?: data?.clipData?.takeIf { it.itemCount > 0 }?.getItemAt(0)?.uri
        } else {
            null
        }
        if (request == PICK) {
            val pending = picking
            picking = null
            when {
                // Android closed the app while the picker was open, to free
                // memory. Carry on as if the file had been opened with us.
                pending == null -> uri?.let(::offer)
                uri == null -> pending.result.success(null)
                else -> copyIn(uri, pending.call, pending.result)
            }
        } else {
            val pending = saving
            saving = null
            when {
                // The same, but the backup to write is gone: leave no empty file.
                pending == null -> uri?.let { worker.execute { delete(it) } }
                uri == null -> pending.result.success(false)
                else -> copyOut(uri, pending)
            }
        }
        return true
    }

    private fun copyIn(uri: Uri, call: MethodCall, result: MethodChannel.Result) {
        val limit = call.argument<Number>("maxBytes")?.toLong() ?: 0
        val target = File(activity.cacheDir, "picked").apply { mkdirs() }
            .let { File.createTempFile("file", ".zip", it) }
        answer(result, readFailure = "unreadable") {
            try {
                val input = activity.contentResolver.openInputStream(uri)
                    ?: throw FileNotFoundException("no content")
                input.use { from ->
                    target.outputStream().use { to ->
                        val buffer = ByteArray(64 * 1024)
                        var total = 0L
                        while (true) {
                            val read = from.read(buffer)
                            if (read < 0) break
                            total += read
                            if (total > limit) throw TooLarge()
                            to.write(buffer, 0, read)
                        }
                    }
                }
                target.path
            } catch (error: Throwable) {
                target.delete()
                throw error
            }
        }
    }

    private fun copyOut(uri: Uri, pending: Pending) {
        val source = File(pending.call.argument<String>("path")!!)
        answer(pending.result, readFailure = "failed") {
            try {
                // "wt" also empties a file that is being replaced.
                val output = activity.contentResolver.openOutputStream(uri, "wt")
                    ?: throw FileNotFoundException("no content")
                output.use { to -> source.inputStream().use { it.copyTo(to) } }
                true
            } catch (error: Throwable) {
                // Half a backup is worse than none.
                delete(uri)
                throw error
            }
        }
    }

    private fun delete(uri: Uri) {
        runCatching { DocumentsContract.deleteDocument(activity.contentResolver, uri) }
    }

    /** Runs [work] off the main thread and sends back its value or problem. */
    private fun answer(
        result: MethodChannel.Result,
        readFailure: String,
        work: () -> Any,
    ) = worker.execute {
        try {
            val value = work()
            main.post { result.success(value) }
        } catch (error: Exception) {
            val code = when {
                error is TooLarge -> "tooLarge"
                error.isNoSpace() -> "noSpace"
                else -> readFailure
            }
            main.post { result.error(code, error.toString(), null) }
        }
    }

    private fun Throwable.isNoSpace(): Boolean =
        generateSequence(this) { it.cause }
            .any { it is ErrnoException && it.errno == OsConstants.ENOSPC }

    private class TooLarge : IOException()

    private companion object {
        const val CHANNEL = "com.drivesaathi.app/backup"
        const val PICK = 4101
        const val SAVE = 4102
    }
}
