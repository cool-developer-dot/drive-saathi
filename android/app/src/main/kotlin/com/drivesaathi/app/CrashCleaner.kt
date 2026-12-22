package com.drivesaathi.app

import androidx.annotation.Keep
import java.io.File

/**
 * Keeps the wording of a crash on the phone. The message of an exception can
 * repeat what the driver typed, so a crash report gets only the kind of each
 * exception and the lines of code it went through.
 *
 * The Dart side does the same for its own errors: see clean_error.dart.
 */
object CrashCleaner {
    /** Call after Crashlytics has started, so that this one is asked first. */
    fun install() {
        val next = Thread.getDefaultUncaughtExceptionHandler() ?: return
        if (next is Cleaner) return
        Thread.setDefaultUncaughtExceptionHandler(Cleaner(next))
    }

    /** Deletes every report that is waiting to be sent, and what was noted for
     *  the next one. The folders stay, because Crashlytics still uses them. */
    fun deleteReports(filesDir: File) {
        File(filesDir, ".crashlytics.v3")
            .walkBottomUp()
            .filter { it.isFile }
            .filter { it.parentFile?.name?.endsWith("reports") == true || it.name.startsWith("event") }
            .forEach { it.delete() }
    }

    fun clean(error: Throwable, depth: Int = 0): Throwable =
        CleanedCrash(
            error.javaClass.name,
            error.cause?.takeIf { depth < MAX_CAUSES }?.let { clean(it, depth + 1) },
        ).also { it.stackTrace = error.stackTrace }

    private const val MAX_CAUSES = 5

    private class Cleaner(
        private val next: Thread.UncaughtExceptionHandler,
    ) : Thread.UncaughtExceptionHandler {
        override fun uncaughtException(
            thread: Thread,
            error: Throwable,
        ) = next.uncaughtException(thread, clean(error))
    }
}

/** Keeps its name in the store app, where others are shortened. */
@Keep
class CleanedCrash(
    kind: String,
    cause: Throwable?,
) : RuntimeException(kind, cause)
