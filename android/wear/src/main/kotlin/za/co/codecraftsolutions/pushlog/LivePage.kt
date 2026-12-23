//
//  pushlog
//  LivePage.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

import android.animation.ValueAnimator
import android.content.Context
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RectF
import android.os.Bundle
import android.os.SystemClock
import android.view.HapticFeedbackConstants
import android.view.MotionEvent
import android.view.accessibility.AccessibilityNodeInfo
import android.view.animation.LinearInterpolator

/**
 * The set being counted on the phone.
 *
 * The whole screen is one button, because it is pressed with a nose or a
 * knuckle: a tap pauses, and holding it ends the set.
 */
class LivePage(
    context: Context,
    private val onPause: (Boolean) -> Unit,
    private val onEnd: () -> Unit,
) : WearPage(context) {
    data class Set(
        val reps: Int,
        val marks: List<Int>,
        /** Reps it is meant to have. 0 when it is open. */
        val target: Int,
        val heartRate: Int,
        val isPaused: Boolean,
    )

    private var set = Set(0, emptyList(), 0, 0, isPaused = false)
    private val reading = words(15.5f, WearTheme.ON_LIME)
    private val count = NumberView(context)
    private val hint = words(12.5f, WearTheme.ON_LIME)
    private val marks = RepMarks()
    private val row = RectF()
    private val holdPaint = Paint(Paint.ANTI_ALIAS_FLAG)

    private var pressedAt = 0L
    private var hasEnded = false
    private var held = 0f
    private val hold = ValueAnimator.ofFloat(0f, 1f).apply {
        duration = HOLD_MILLISECONDS
        interpolator = LinearInterpolator()
        addUpdateListener {
            held = it.animatedValue as Float
            render()
            if (held >= 1f) end()
        }
    }

    init {
        setWillNotDraw(false)
        isClickable = true
        isFocusable = true
        put(reading, left = 53f, top = 17f, wide = 121f, tall = 20f)
        put(count, left = 34f, top = 45f, wide = 159f, tall = 106f)
        put(hint, left = 37f, top = 187f, wide = 153f, tall = 18f)
        listOf(reading, count, hint).forEach {
            it.importantForAccessibility = IMPORTANT_FOR_ACCESSIBILITY_NO
        }
    }

    fun show(next: Set) {
        val isMore = next.reps > set.reps
        set = next
        // The phone is on the floor, where nobody can feel it.
        if (isMore) {
            performHapticFeedback(
                if (next.reps == next.target) {
                    HapticFeedbackConstants.LONG_PRESS
                } else {
                    HapticFeedbackConstants.VIRTUAL_KEY
                },
            )
        }
        render()
    }

    private fun render() {
        val isLit = !set.isPaused
        val ink = if (isLit) WearTheme.ON_LIME else WearTheme.INK
        setBackgroundColor(if (isLit) WearTheme.LIME else WearTheme.BLACK)
        reading.text = when {
            set.isPaused -> "Paused"
            set.heartRate > 0 -> "♥ ${set.heartRate}"
            else -> "Counting"
        }
        reading.setTextColor(ink)
        count.parts = listOf(
            NumberView.Part("${set.reps}", if (isLit) WearTheme.ON_LIME else WearTheme.SLOT_MARK),
        )
        hint.text = when {
            held > 0.12f -> "Keep holding to end"
            set.isPaused -> "Tap to go on, hold to end"
            else -> "Tap pauses, hold ends"
        }
        hint.setTextColor(ink)
        marks.color = if (isLit) WearTheme.ON_LIME else WearTheme.LIME
        marks.toGo = if (isLit) WearTheme.HAND else WearTheme.SLOT_MARK
        contentDescription = "${WearWords.reps(set.reps)}, " +
            if (set.isPaused) "paused" else "counting"
        invalidate()
    }

    override fun onDraw(canvas: Canvas) {
        super.onDraw(canvas)
        val startX = (width - SIZE * unit) / 2
        val startY = (height - SIZE * unit) / 2
        if (held > 0.12f) {
            // A ring round the glass closes as the hold gets there.
            holdPaint.style = Paint.Style.STROKE
            holdPaint.strokeWidth = 7 * unit
            holdPaint.color = if (set.isPaused) WearTheme.INK else WearTheme.ON_LIME
            val edge = 5 * unit
            canvas.drawArc(
                startX + edge, startY + edge,
                startX + SIZE * unit - edge, startY + SIZE * unit - edge,
                -90f, 360 * held, false, holdPaint,
            )
        }
        row.set(
            startX + 45 * unit, startY + 160 * unit,
            startX + 182 * unit, startY + 182 * unit,
        )
        // One for every rep, even from a phone that only says how many.
        val known = set.marks.take(set.reps)
        marks.draw(
            canvas,
            row,
            known + List(set.reps - known.size) { 1 },
            places = maxOf(if (set.target > 0) set.target else OPEN_PLACES, set.reps),
            tick = 3 * unit,
        )
    }

    override fun onInterceptTouchEvent(event: MotionEvent): Boolean = true

    override fun onTouchEvent(event: MotionEvent): Boolean {
        when (event.actionMasked) {
            MotionEvent.ACTION_DOWN -> {
                // Moving while holding would otherwise start to close the app.
                parent?.requestDisallowInterceptTouchEvent(true)
                pressedAt = SystemClock.uptimeMillis()
                hasEnded = false
                hold.start()
            }
            MotionEvent.ACTION_UP -> {
                val length = SystemClock.uptimeMillis() - pressedAt
                if (!hasEnded && length >= HOLD_MILLISECONDS) end()
                if (!hasEnded && length < TAP_MILLISECONDS) performClick()
                letGo()
            }
            MotionEvent.ACTION_CANCEL -> letGo()
        }
        return true
    }

    override fun performClick(): Boolean {
        super.performClick()
        onPause(!set.isPaused)
        return true
    }

    private fun end() {
        if (hasEnded) return
        hasEnded = true
        performHapticFeedback(HapticFeedbackConstants.LONG_PRESS)
        onEnd()
    }

    private fun letGo() {
        hold.cancel()
        held = 0f
        render()
    }

    override fun onDetachedFromWindow() {
        hold.cancel()
        super.onDetachedFromWindow()
    }

    override fun onInitializeAccessibilityNodeInfo(info: AccessibilityNodeInfo) {
        super.onInitializeAccessibilityNodeInfo(info)
        info.addAction(
            AccessibilityNodeInfo.AccessibilityAction(
                AccessibilityNodeInfo.ACTION_CLICK,
                if (set.isPaused) "go on" else "pause",
            ),
        )
        info.addAction(AccessibilityNodeInfo.AccessibilityAction(R.id.end_set, "End set"))
    }

    override fun performAccessibilityAction(action: Int, arguments: Bundle?): Boolean {
        if (action == R.id.end_set) {
            onEnd()
            return true
        }
        return super.performAccessibilityAction(action, arguments)
    }

    private companion object {
        /** The same as on Apple Watch. */
        const val HOLD_MILLISECONDS = 3_000L
        const val TAP_MILLISECONDS = 650L

        /** Drawn when the set has no number to aim for. */
        const val OPEN_PLACES = 10
    }
}
