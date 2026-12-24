package com.drivesaathi.app

import android.app.ActivityManager
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.provider.Settings
import android.telephony.TelephonyManager
import com.google.firebase.FirebaseOptions
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale
import java.util.TimeZone

/**
 * Answers the Dart side's `com.drivesaathi.app/device` channel:
 * - regionHints: SIM and network country, IANA time zone and locale, used to
 *   pre-select currency and units during onboarding. No permission needed.
 * - capabilities: total RAM, battery saver and the low-RAM flag, used to
 *   decide whether frosted glass is affordable; and whether this build knows
 *   a Firebase project.
 *   Also the phone's maker, because some brands stop apps to save battery.
 * - openAppSettings: the phone's own page about this app.
 * - openLink: hands a web page or an email address to another app; false when
 *   the phone has none.
 * - cleanCrashes, deleteCrashReports: see [CrashCleaner].
 *
 * Backup files are handled by [BackupFiles].
 */
class MainActivity : FlutterActivity() {
    private var backupFiles: BackupFiles? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // When Android rebuilds the screen, the file was already handled.
        if (savedInstanceState == null) backupFiles?.offer(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        backupFiles?.offer(intent)
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (backupFiles?.onActivityResult(requestCode, resultCode, data) != true) {
            @Suppress("DEPRECATION")
            super.onActivityResult(requestCode, resultCode, data)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        backupFiles = BackupFiles(this, flutterEngine.dartExecutor.binaryMessenger)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "regionHints" -> result.success(regionHints())
                    "capabilities" -> result.success(capabilities())
                    "openLink" -> result.success(openLink(call.arguments as String))
                    "openAppSettings" -> {
                        openAppSettings()
                        result.success(null)
                    }
                    "cleanCrashes" -> {
                        CrashCleaner.install()
                        result.success(null)
                    }
                    "deleteCrashReports" -> {
                        CrashCleaner.deleteReports(filesDir)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        backupFiles?.dispose()
        backupFiles = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private fun openAppSettings() =
        startActivity(
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.fromParts("package", packageName, null),
            ),
        )

    private fun openLink(link: String): Boolean {
        val uri = Uri.parse(link)
        val action =
            when (uri.scheme) {
                "https" -> Intent.ACTION_VIEW
                "mailto" -> Intent.ACTION_SENDTO
                else -> return false
            }
        return try {
            startActivity(Intent(action, uri))
            true
        } catch (_: ActivityNotFoundException) {
            false
        }
    }

    private fun regionHints(): Map<String, Any?> {
        val telephony = getSystemService(Context.TELEPHONY_SERVICE) as? TelephonyManager
        val hints = mapOf(
            "simCountry" to telephony?.simCountryIso.isoOrNull(),
            "networkCountry" to telephony?.networkCountryIso.isoOrNull(),
            "timeZone" to TimeZone.getDefault().id,
            "localeCountry" to Locale.getDefault().country.takeIf { it.isNotBlank() },
            "localeLanguage" to Locale.getDefault().language.takeIf { it.isNotBlank() },
        )
        return withQaOverrides(hints)
    }

    /**
     * Dev builds only: lets a tester fake region signals from adb, e.g. a
     * phone with no SIM, without taking the SIM out:
     *   adb shell am start -n com.drivesaathi.app.dev/com.drivesaathi.app.MainActivity \
     *     --es qa_simCountry none --es qa_networkCountry none --es qa_timeZone Etc/UTC
     * "none" clears a signal. Release (prod) builds ignore these extras.
     */
    private fun withQaOverrides(hints: Map<String, Any?>): Map<String, Any?> {
        if (!packageName.endsWith(".dev")) return hints
        val extras = intent?.extras ?: return hints
        return hints.mapValues { (key, value) ->
            when (val fake = extras.getString("qa_$key")) {
                null -> value
                "none" -> null
                else -> fake
            }
        }
    }

    private fun String?.isoOrNull(): String? =
        this?.trim()?.takeIf { it.length == 2 }?.uppercase(Locale.ROOT)

    private fun capabilities(): Map<String, Any?> {
        val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val memory = ActivityManager.MemoryInfo().also { activityManager.getMemoryInfo(it) }
        val power = getSystemService(Context.POWER_SERVICE) as? PowerManager
        return mapOf(
            "totalRamBytes" to memory.totalMem,
            "powerSaveMode" to (power?.isPowerSaveMode ?: false),
            "lowRamDevice" to activityManager.isLowRamDevice,
            "maker" to Build.MANUFACTURER,
            "androidApi" to Build.VERSION.SDK_INT,
            "hasFirebase" to (FirebaseOptions.fromResource(this) != null),
        )
    }

    private companion object {
        const val CHANNEL = "com.drivesaathi.app/device"
    }
}
