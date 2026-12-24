//
//  pushlog
//  WearButton.kt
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
import android.graphics.Typeface
import android.view.View
import android.view.accessibility.AccessibilityNodeInfo
import android.widget.Button

/**
 * A button along the bottom, cut to the curve of the screen.
 *
 * [left] and [top] say where it sits on the page, which is where the curve
 * comes from. [middle] is where its label goes, away from the part that is
 * cut off.
 */
class WearButton(
    context: Context,
    private val left: Float,
    private val top: Float,
    private val middle: Float,
    face: Typeface,
    size: Float,
) : View(context) {
    var label: String = ""
        set(value) {
            if (field == value) return
            field = value
            invalidate()
        }

    var fill: Int = WearTheme.SLOT
        set(value) {
            if (field == value) return
            field = value
            invalidate()
        }

    var ink: Int = WearTheme.INK
        set(value) {
            if (field == value) return
            field = value
            invalidate()
        }

    private val unit = context.wearUnit
    private val words = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        typeface = face
        textSize = size * unit
        textAlign = Paint.Align.CENTER
    }
    private val paint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val shape = Path()
    private val screen = Path()

    init {
        isClickable = true
        isFocusable = true
    }

    override fun onSizeChanged(width: Int, height: Int, oldWidth: Int, oldHeight: Int) {
        shape.rewind()
        shape.addRoundRect(
            0f, 0f, width.toFloat(), height.toFloat(),
            CORNER * unit, CORNER * unit, Path.Direction.CW,
        )
        val centre = WearPage.SIZE / 2
        screen.rewind()
        screen.addCircle(
            (centre - left) * unit,
            (centre - top) * unit,
            (centre - EDGE) * unit,
            Path.Direction.CW,
        )
        shape.op(screen, Path.Op.INTERSECT)
    }

    override fun onDraw(canvas: Canvas) {
        paint.color = fill
        paint.alpha = if (isPressed) 180 else 255
        canvas.drawPath(shape, paint)
        words.color = ink
        // Digits and capitals stand 0.7 of the type size tall.
        canvas.drawText(
            label,
            (middle - left) * unit,
            height * LABEL_AT + words.textSize * 0.35f,
            words,
        )
    }

    override fun drawableStateChanged() {
        super.drawableStateChanged()
        invalidate()
    }

    override fun onInitializeAccessibilityNodeInfo(info: AccessibilityNodeInfo) {
        super.onInitializeAccessibilityNodeInfo(info)
        info.className = Button::class.java.name
    }

    private companion object {
        const val CORNER = 14f

        /** Space left between a button and the edge of the glass. */
        const val EDGE = 4f

        /** A little above the middle, because the bottom is narrower. */
        const val LABEL_AT = 0.42f
    }
}
