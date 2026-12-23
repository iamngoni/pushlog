//
//  pushlog
//  EffortBarsView.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

import android.content.Context
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Path
import android.os.Bundle
import android.view.HapticFeedbackConstants
import android.view.MotionEvent
import android.view.View
import android.view.accessibility.AccessibilityNodeInfo
import android.widget.SeekBar

/** Ten bars under one slope, filled up to the one chosen. */
class EffortBarsView(context: Context, private val onChosen: (Int) -> Unit) : View(context) {
    /** 1 to 10, or 0 until it has been rated. */
    var score: Int = 0
        set(value) {
            if (field == value) return
            field = value
            describe()
            invalidate()
        }

    private val paint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val path = Path()

    init {
        isFocusable = true
        describe()
    }

    fun choose(next: Int) {
        val next = next.coerceIn(1, 10)
        if (next == score) return
        score = next
        performHapticFeedback(HapticFeedbackConstants.CLOCK_TICK)
        onChosen(next)
    }

    private fun describe() {
        contentDescription = if (score == 0) {
            "How hard was it? Not rated"
        } else {
            "How hard was it? $score, ${WearWords.effort(score)}"
        }
    }

    override fun onDraw(canvas: Canvas) {
        val pitch = width / 9.78f
        val wide = pitch * 0.777f
        val shortest = height * 0.233f
        val rise = (height - shortest) / 10
        for (bar in 0 until 10) {
            val left = bar * pitch
            val low = height - shortest - rise * bar
            path.rewind()
            path.moveTo(left, height.toFloat())
            path.lineTo(left, low)
            path.lineTo(left + wide, low - rise)
            path.lineTo(left + wide, height.toFloat())
            path.close()
            paint.color = if (bar < score) WearTheme.INK else WearTheme.SLOT
            canvas.drawPath(path, paint)
        }
    }

    override fun onTouchEvent(event: MotionEvent): Boolean {
        when (event.actionMasked) {
            MotionEvent.ACTION_DOWN, MotionEvent.ACTION_MOVE -> {
                // Swiping right would otherwise close the app half way along.
                parent?.requestDisallowInterceptTouchEvent(true)
                choose((event.x / maxOf(width, 1) * 10).toInt() + 1)
            }
            MotionEvent.ACTION_UP -> performClick()
        }
        return true
    }

    override fun performClick(): Boolean {
        super.performClick()
        return true
    }

    override fun canScrollHorizontally(direction: Int): Boolean = true

    override fun onInitializeAccessibilityNodeInfo(info: AccessibilityNodeInfo) {
        super.onInitializeAccessibilityNodeInfo(info)
        info.className = SeekBar::class.java.name
        info.addAction(AccessibilityNodeInfo.AccessibilityAction.ACTION_SCROLL_FORWARD)
        info.addAction(AccessibilityNodeInfo.AccessibilityAction.ACTION_SCROLL_BACKWARD)
    }

    override fun performAccessibilityAction(action: Int, arguments: Bundle?): Boolean {
        when (action) {
            AccessibilityNodeInfo.ACTION_SCROLL_FORWARD -> choose(score + 1)
            AccessibilityNodeInfo.ACTION_SCROLL_BACKWARD -> choose(score - 1)
            else -> return super.performAccessibilityAction(action, arguments)
        }
        return true
    }
}
