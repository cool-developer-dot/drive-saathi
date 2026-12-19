package com.drivesaathi.app

import android.app.ActivityManager
import android.content.Context
import android.os.PowerManager
import android.telephony.TelephonyManager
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
 *   decide whether frosted glass is affordable.
 */
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "regionHints" -> result.success(regionHints())
                    "capabilities" -> result.success(capabilities())
                    else -> result.notImplemented()
                }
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
        )
    }

    private companion object {
        const val CHANNEL = "com.drivesaathi.app/device"
    }
}
