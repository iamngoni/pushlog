package za.co.codecraftsolutions.pushlog

import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.util.Log
import androidx.health.connect.client.PermissionController
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch

class MainActivity : FlutterActivity() {
    private val healthScope = CoroutineScope(SupervisorJob() + Dispatchers.Main)
    private val health by lazy { HealthConnectWorkoutWriter(this) }
    private val healthPermissionContract =
        PermissionController.createRequestPermissionResultContract()
    private var pendingPermissionResult: MethodChannel.Result? = null
    private var wearSessionManager: PushlogWearSessionManager? = null
    private var phoneChannel: PushlogPhoneChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            HEALTH_CHANNEL,
        ).setMethodCallHandler(::handleHealthCall)
        wearSessionManager = PushlogWearSessionManager(
            context = this,
            messenger = flutterEngine.dartExecutor.binaryMessenger,
        )
        phoneChannel = PushlogPhoneChannel(
            activity = this,
            messenger = flutterEngine.dartExecutor.binaryMessenger,
        )
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == HEALTH_PERMISSION_REQUEST_CODE) {
            answerHealthRequest(healthPermissionContract.parseResult(resultCode, data))
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<String>,
        grantResults: IntArray,
    ) {
        if (requestCode == HEALTH_PERMISSION_REQUEST_CODE) {
            val granted = permissions.filterIndexed { index, _ ->
                grantResults.getOrNull(index) == PackageManager.PERMISSION_GRANTED
            }
            answerHealthRequest(granted.toSet())
            return
        }
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
    }

    override fun onDestroy() {
        wearSessionManager?.close()
        wearSessionManager = null
        phoneChannel?.close()
        phoneChannel = null
        healthScope.cancel()
        pendingPermissionResult?.success(false)
        pendingPermissionResult = null
        super.onDestroy()
    }

    private fun handleHealthCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "authorizationStatus" -> authorizationStatus(result)
            "requestAuthorization" -> requestHealthAuthorization(result)
            "saveLiveSession" -> saveLiveSession(call, result)
            else -> result.notImplemented()
        }
    }

    private fun authorizationStatus(result: MethodChannel.Result) {
        if (!health.isAvailable()) {
            result.success("unavailable")
            return
        }

        healthScope.launch {
            try {
                result.success(if (health.isAllowed()) "authorized" else "notDetermined")
            } catch (error: Exception) {
                Log.e(LOG_TAG, "Health Connect permission check failed", error)
                result.success("unavailable")
            }
        }
    }

    private fun requestHealthAuthorization(result: MethodChannel.Result) {
        if (!health.isAvailable() || pendingPermissionResult != null) {
            result.success(false)
            return
        }

        healthScope.launch {
            try {
                if (health.isAllowed()) {
                    result.success(true)
                    return@launch
                }
                pendingPermissionResult = result
                askForHealth()
            } catch (error: Exception) {
                Log.e(LOG_TAG, "Health Connect permission request failed", error)
                pendingPermissionResult = null
                result.success(false)
            }
        }
    }

    /**
     * Since Android 14 these are permissions like any other. Before that
     * Health Connect is an app, with a page of its own to ask on.
     */
    private fun askForHealth() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            requestPermissions(health.permissions.toTypedArray(), HEALTH_PERMISSION_REQUEST_CODE)
        } else {
            @Suppress("DEPRECATION")
            startActivityForResult(
                healthPermissionContract.createIntent(this, health.permissions),
                HEALTH_PERMISSION_REQUEST_CODE,
            )
        }
    }

    private fun answerHealthRequest(granted: Set<String>) {
        pendingPermissionResult?.success(health.isEnough(granted))
        pendingPermissionResult = null
    }

    private fun saveLiveSession(call: MethodCall, result: MethodChannel.Result) {
        val reps = call.argument<Int>("reps")
        val durationMicroseconds = call.argument<Number>("durationMicroseconds")?.toLong()
        val endedAtEpochMilliseconds =
            call.argument<Number>("endedAtEpochMilliseconds")?.toLong()
        val externalId = call.argument<String>("externalId")

        if (
            reps == null || durationMicroseconds == null ||
            endedAtEpochMilliseconds == null || externalId == null
        ) {
            result.success(false)
            return
        }

        healthScope.launch {
            try {
                result.success(
                    health.savePhoneWorkout(
                        externalId = externalId,
                        reps = reps,
                        durationMilliseconds = durationMicroseconds / 1_000,
                        endedAtEpochMilliseconds = endedAtEpochMilliseconds,
                        effortScore = call.argument<Number>("effortScore")?.toInt(),
                    ),
                )
            } catch (error: Exception) {
                Log.e(LOG_TAG, "Health Connect workout export failed", error)
                result.success(false)
            }
        }
    }

    private companion object {
        const val HEALTH_CHANNEL = "pushlog/health"
        const val HEALTH_PERMISSION_REQUEST_CODE = 4107
        const val LOG_TAG = "PushlogHealth"
    }
}
