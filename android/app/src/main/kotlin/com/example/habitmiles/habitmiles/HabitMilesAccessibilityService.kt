package com.example.habitmiles.habitmiles

import android.accessibilityservice.AccessibilityService
import android.content.Context
import android.content.SharedPreferences
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.util.Log
import android.view.accessibility.AccessibilityEvent

class HabitMilesAccessibilityService : AccessibilityService(), SensorEventListener {

    private val TAG = "HabitMilesService"
    private lateinit var sharedPref: SharedPreferences
    private lateinit var sensorManager: SensorManager
    private var stepSensor: Sensor? = null
    
    // For tracking scroll distance
    private var lastScrollEventTime = 0L
    private var lastScrollY = -1
    private var lastFromIndex = -1
    private var lastClassName: CharSequence? = null

    override fun onCreate() {
        super.onCreate()
        sharedPref = getSharedPreferences("HabitMilesPrefs", Context.MODE_PRIVATE)
        sensorManager = getSystemService(Context.SENSOR_SERVICE) as SensorManager
        stepSensor = sensorManager.getDefaultSensor(Sensor.TYPE_STEP_COUNTER)
        
        if (stepSensor != null) {
            sensorManager.registerListener(this, stepSensor, SensorManager.SENSOR_DELAY_NORMAL)
            Log.d(TAG, "Step counter sensor registered")
        } else {
            Log.d(TAG, "Step counter sensor not available")
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        Log.d(TAG, "Accessibility Service Connected")
        sharedPref.edit().putBoolean("accessibility_enabled", true).apply()
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return

        if (event.eventType == AccessibilityEvent.TYPE_VIEW_SCROLLED) {
            val currentTime = System.currentTimeMillis()
            val timeDelta = currentTime - lastScrollEventTime
            
            var scrollPixels = 0
            val currentScrollY = event.scrollY
            val currentFromIndex = event.fromIndex
            
            if (currentScrollY != -1 && lastScrollY != -1 && event.className == lastClassName) {
                val diff = Math.abs(currentScrollY - lastScrollY)
                if (diff in 1..2000) {
                    scrollPixels = diff
                }
            } else if (currentFromIndex != -1 && lastFromIndex != -1 && event.className == lastClassName) {
                val itemDiff = Math.abs(currentFromIndex - lastFromIndex)
                if (itemDiff in 1..20) {
                    val metrics = applicationContext.resources.displayMetrics
                    val itemHeightPx = 150 * (metrics.densityDpi / 160f)
                    scrollPixels = (itemDiff * itemHeightPx).toInt()
                }
            }
            
            if (scrollPixels == 0 && timeDelta > 100) {
                val metrics = applicationContext.resources.displayMetrics
                val defaultSwipePx = 200 * (metrics.densityDpi / 160f)
                scrollPixels = defaultSwipePx.toInt()
            }
            
            lastScrollY = currentScrollY
            lastFromIndex = currentFromIndex
            lastClassName = event.className
            lastScrollEventTime = currentTime

            if (scrollPixels > 0) {
                val metrics = applicationContext.resources.displayMetrics
                var dpi = metrics.ydpi
                if (dpi <= 0f) {
                    dpi = 160f
                }
                val meters = (scrollPixels / dpi) * 0.0254f
                accumulateScrollDistance(meters)
            }
        }
    }

    private fun accumulateScrollDistance(meters: Float) {
        val today = getTodayDateString()
        val currentScrollPrefKey = "scroll_meters_$today"
        val currentTotal = sharedPref.getFloat(currentScrollPrefKey, 0f)
        val newTotal = currentTotal + meters
        
        sharedPref.edit().putFloat(currentScrollPrefKey, newTotal).apply()
        Log.d(TAG, "Scrolled: +${String.format("%.2f", meters)}m, Today Total: ${String.format("%.2f", newTotal)}m")
    }

    override fun onInterrupt() {
        Log.d(TAG, "Service Interrupted")
    }

    override fun onDestroy() {
        super.onDestroy()
        sensorManager.unregisterListener(this)
        sharedPref.edit().putBoolean("accessibility_enabled", false).apply()
    }

    override fun onSensorChanged(event: SensorEvent?) {
        if (event == null) return
        if (event.sensor.type == Sensor.TYPE_STEP_COUNTER) {
            val totalStepsFromSensor = event.values[0]
            val today = getTodayDateString()
            val stepPrefKey = "steps_$today"
            val basePrefKey = "sensor_baseline_$today"
            
            var baseline = sharedPref.getFloat(basePrefKey, -1f)
            if (baseline == -1f) {
                baseline = totalStepsFromSensor
                sharedPref.edit().putFloat(basePrefKey, baseline).apply()
            }
            
            var stepsToday = totalStepsFromSensor - baseline
            if (stepsToday < 0) {
                sharedPref.edit().putFloat(basePrefKey, totalStepsFromSensor).apply()
                stepsToday = 0f
            }
            
            sharedPref.edit().putInt(stepPrefKey, stepsToday.toInt()).apply()
            Log.d(TAG, "Steps today: ${stepsToday.toInt()}")
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {}

    private fun getTodayDateString(): String {
        val df = java.text.SimpleDateFormat("yyyy-MM-dd", java.util.Locale.getDefault())
        return df.format(java.util.Date())
    }
}
