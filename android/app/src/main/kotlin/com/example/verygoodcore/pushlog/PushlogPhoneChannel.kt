//
//  pushlog
//  PushlogPhoneChannel.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.net.Uri
import android.provider.Settings
import android.view.WindowManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

/**
 * What the counting screen needs from the phone itself.
 *
 * Counting starts without a tap, because the person's hands are on the
 * floor. That is only safe once the phone is lying on its back: held in a
 * hand, a still face looks exactly like someone ready at the top of a rep.
 */
class PushlogPhoneChannel(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : EventChannel.StreamHandler, SensorEventListener {
    private val sensors =
        activity.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
    private val methods = MethodChannel(messenger, METHOD_CHANNEL)
    private val flatness = EventChannel(messenger, FLAT_CHANNEL)
    private var sink: EventChannel.EventSink? = null
    private var isFlat: Boolean? = null

    init {
        methods.setMethodCallHandler { call, result ->
            when (call.method) {
                "keepAwake" -> {
                    keepAwake(call.arguments as? Boolean ?: false)
                    result.success(null)
                }
                "openSettings" -> result.success(openSettings())
                else -> result.notImplemented()
            }
        }
        flatness.setStreamHandler(this)
    }

    fun close() {
        methods.setMethodCallHandler(null)
        flatness.setStreamHandler(null)
        sensors?.unregisterListener(this)
        sink = null
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        val accelerometer = sensors?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER) ?: return
        sink = events
        isFlat = null
        sensors.registerListener(this, accelerometer, SensorManager.SENSOR_DELAY_UI)
    }

    override fun onCancel(arguments: Any?) {
        sensors?.unregisterListener(this)
        sink = null
    }

    /**
     * The pull is 1 with the phone on its back and 0 with it upright. The gap
     * between the two limits stops a soft carpet from switching it on and off.
     */
    override fun onSensorChanged(event: SensorEvent) {
        val pull = event.values[2] / SensorManager.GRAVITY_EARTH
        val next = when {
            pull > 0.93f -> true
            pull < 0.86f -> false
            else -> return
        }
        if (next == isFlat) return
        isFlat = next
        sink?.success(next)
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) = Unit

    private fun keepAwake(isOn: Boolean) {
        val flag = WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON
        if (isOn) activity.window.addFlags(flag) else activity.window.clearFlags(flag)
    }

    private fun openSettings(): Boolean = try {
        activity.startActivity(
            Intent(
                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                Uri.fromParts("package", activity.packageName, null),
            ),
        )
        true
    } catch (_: ActivityNotFoundException) {
        false
    }

    private companion object {
        const val METHOD_CHANNEL = "pushlog/phone"
        const val FLAT_CHANNEL = "pushlog/phone/flat"
    }
}
