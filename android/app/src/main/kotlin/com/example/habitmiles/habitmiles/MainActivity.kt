package com.example.habitmiles.habitmiles

import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.provider.Settings
import android.text.TextUtils
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.habitmiles/stats"
    private val PREFS_NAME = "HabitMilesPrefs"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            val sharedPref = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val today = getTodayDateString()

            when (call.method) {
                "isAccessibilityServiceEnabled" -> {
                    val enabled = isAccessibilityServiceEnabled(context, HabitMilesAccessibilityService::class.java)
                    sharedPref.edit().putBoolean("accessibility_enabled", enabled).apply()
                    result.success(enabled)
                }
                "openAccessibilitySettings" -> {
                    val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
                    intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    context.startActivity(intent)
                    result.success(true)
                }
                "getStats" -> {
                    val date = call.argument<String>("date") ?: today
                    val scrollMeters = sharedPref.getFloat("scroll_meters_$date", 0f)
                    val steps = sharedPref.getInt("steps_$date", 0)
                    val isServiceEnabled = isAccessibilityServiceEnabled(context, HabitMilesAccessibilityService::class.java)
                    
                    val statsMap = mapOf(
                        "scrollMeters" to scrollMeters.toDouble(),
                        "steps" to steps,
                        "accessibilityEnabled" to isServiceEnabled
                    )
                    result.success(statsMap)
                }
                "mockScrollAndSteps" -> {
                    val scrollToAdd = call.argument<Double>("scrollMeters")?.toFloat() ?: 0f
                    val stepsToAdd = call.argument<Int>("steps") ?: 0
                    val date = call.argument<String>("date") ?: today

                    val currentScroll = sharedPref.getFloat("scroll_meters_$date", 0f)
                    val currentSteps = sharedPref.getInt("steps_$date", 0)

                    sharedPref.edit()
                        .putFloat("scroll_meters_$date", currentScroll + scrollToAdd)
                        .putInt("steps_$date", currentSteps + stepsToAdd)
                        .apply()

                    result.success(true)
                }
                "resetStats" -> {
                    val date = call.argument<String>("date") ?: today
                    sharedPref.edit()
                        .remove("scroll_meters_$date")
                        .remove("steps_$date")
                        .remove("sensor_baseline_$date")
                        .apply()
                    result.success(true)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun getTodayDateString(): String {
        val df = SimpleDateFormat("yyyy-MM-dd", Locale.getDefault())
        return df.format(Date())
    }

    private fun isAccessibilityServiceEnabled(context: Context, service: Class<*>): Boolean {
        val expectedComponentName = service.name
        val settingValue = Settings.Secure.getString(
            context.contentResolver,
            Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
        ) ?: return false

        val colonSplitter = TextUtils.SimpleStringSplitter(':')
        colonSplitter.setString(settingValue)

        while (colonSplitter.hasNext()) {
            val componentNameString = colonSplitter.next()
            if (componentNameString.contains(expectedComponentName, ignoreCase = true)) {
                return true
            }
        }
        return false
    }
}
