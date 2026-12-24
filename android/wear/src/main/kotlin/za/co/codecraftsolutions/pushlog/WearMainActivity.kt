//
//  pushlog
//  WearMainActivity.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.View
import android.view.WindowManager
import android.widget.FrameLayout
import org.json.JSONArray

/** A set while there is one, then how hard it was, and today otherwise. */
class WearMainActivity : Activity() {
    private val handler = Handler(Looper.getMainLooper())
    private lateinit var root: FrameLayout
    private lateinit var store: WearLogStore

    private val setUpPage by lazy { SetUpPage(this) }
    private val dayPage by lazy { DayPage(this, onAdd = ::add, onUndo = ::undo) }
    private val livePage by lazy { LivePage(this, onPause = ::pause, onEnd = ::end) }
    private val effortPage by lazy { EffortPage(this, onChosen = ::rate, onDone = ::save) }

    /** Reps just added, which can still be taken back. */
    private var adding = 0
    private var isSaving = false

    private val keepAdding = Runnable {
        val reps = adding
        adding = 0
        if (reps > 0) store.add(reps)
        render()
    }

    // With no answer the button comes back, so it can be tried again.
    private val giveUpSaving = Runnable {
        isSaving = false
        render()
    }

    // Turns to the new day by itself, on a watch left open at midnight.
    private val eachMinute = object : Runnable {
        override fun run() {
            render()
            handler.postDelayed(this, 60_000 - System.currentTimeMillis() % 60_000)
        }
    }

    // Held here, because preferences only keep a weak hold on a listener.
    private val setChanged = SharedPreferences.OnSharedPreferenceChangeListener { _, _ -> render() }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        root = FrameLayout(this)
        setContentView(root)
        store = WearLogStore(applicationContext, onChange = ::render)
        store.open()
        requestExercisePermissions()
    }

    override fun onResume() {
        super.onResume()
        preferences().registerOnSharedPreferenceChangeListener(setChanged)
        sendServiceAction(PushlogExerciseService.ACTION_SYNC)
        eachMinute.run()
    }

    override fun onPause() {
        // The wrist went down, and the app may not be running by the time
        // these would have been sent.
        handler.removeCallbacksAndMessages(null)
        keepAdding.run()
        preferences().unregisterOnSharedPreferenceChangeListener(setChanged)
        super.onPause()
    }

    override fun onDestroy() {
        store.close()
        super.onDestroy()
    }

    private fun render() {
        val now = preferences()
        val isLive = now.getBoolean(PushlogExerciseService.KEY_ACTIVE, false)
        val isRating = now.getBoolean(PushlogExerciseService.KEY_AWAITING_EFFORT, false)
        if (!isRating && isSaving) {
            handler.removeCallbacks(giveUpSaving)
            isSaving = false
        }
        // A set is over in a minute or two, and is glanced at all the way.
        if (isLive) {
            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        }

        val day = store.log.day(System.currentTimeMillis(), adding)
        when {
            isLive -> {
                livePage.show(setFrom(now))
                open(livePage)
            }
            isRating -> {
                effortPage.show(now.getInt(PushlogExerciseService.KEY_EFFORT, 0), isSaving)
                open(effortPage)
            }
            day != null -> {
                dayPage.show(day, adding)
                open(dayPage)
            }
            else -> open(setUpPage)
        }
    }

    private fun open(page: View) {
        if (page.parent != null) return
        root.removeAllViews()
        root.addView(page)
    }

    private fun setFrom(now: SharedPreferences) = LivePage.Set(
        reps = now.getInt(PushlogExerciseService.KEY_REPS, 0),
        marks = runCatching {
            JSONArray(now.getString(PushlogExerciseService.KEY_MARKS, null) ?: "[]")
                .items { getInt(it) }
        }.getOrDefault(emptyList()),
        target = now.getInt(PushlogExerciseService.KEY_TARGET, 0),
        heartRate = now.getFloat(PushlogExerciseService.KEY_HEART_RATE, 0f).toInt(),
        isPaused = now.getBoolean(PushlogExerciseService.KEY_PAUSED, false),
    )

    /** Shows at once, and goes to the phone unless it is taken back first. */
    private fun add(reps: Int) {
        adding = minOf(adding + reps, WatchEntry.MOST_REPS)
        handler.removeCallbacks(keepAdding)
        handler.postDelayed(keepAdding, TIME_TO_UNDO)
        render()
    }

    private fun undo() {
        handler.removeCallbacks(keepAdding)
        adding = 0
        render()
    }

    private fun pause(isPaused: Boolean) = sendServiceAction(
        if (isPaused) PushlogExerciseService.ACTION_PAUSE else PushlogExerciseService.ACTION_RESUME,
    )

    private fun end() = sendServiceAction(PushlogExerciseService.ACTION_END)

    private fun rate(score: Int) = startService(
        Intent(this, PushlogExerciseService::class.java)
            .setAction(PushlogExerciseService.ACTION_EFFORT)
            .putExtra(PushlogExerciseService.KEY_EFFORT, score),
    )

    /** The same as pressing Save on the phone, which is where sets are kept. */
    private fun save() {
        if (isSaving) return
        isSaving = true
        sendServiceAction(PushlogExerciseService.ACTION_SAVE)
        handler.postDelayed(giveUpSaving, TIME_TO_SAVE)
        render()
    }

    private fun requestExercisePermissions() {
        val permissions = mutableListOf(Manifest.permission.ACTIVITY_RECOGNITION)
        permissions += if (Build.VERSION.SDK_INT >= 36) {
            "android.permission.health.READ_HEART_RATE"
        } else {
            Manifest.permission.BODY_SENSORS
        }
        if (Build.VERSION.SDK_INT >= 33) permissions += Manifest.permission.POST_NOTIFICATIONS
        val missing = permissions.filter { checkSelfPermission(it) != PackageManager.PERMISSION_GRANTED }
        if (missing.isNotEmpty()) requestPermissions(missing.toTypedArray(), PERMISSION_REQUEST)
    }

    private fun sendServiceAction(action: String) {
        startService(Intent(this, PushlogExerciseService::class.java).setAction(action))
    }

    private fun preferences() = getSharedPreferences(
        PushlogExerciseService.PREFERENCES,
        MODE_PRIVATE,
    )

    private companion object {
        const val PERMISSION_REQUEST = 4702

        /** The same as on Apple Watch. */
        const val TIME_TO_UNDO = 4_000L
        const val TIME_TO_SAVE = 8_000L
    }
}
