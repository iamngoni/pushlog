//
//  pushlog
//  WearPage.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

import android.content.Context
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.view.ViewGroup
import android.widget.TextView

/** Pixels in one point of the 227-point circle these pages are drawn on. */
val Context.wearUnit: Float
    get() = resources.displayMetrics.let { minOf(it.widthPixels, it.heightPixels) } /
        WearPage.SIZE

/**
 * A page drawn on a circle 227 points wide, and scaled to the watch it is on.
 *
 * A round screen has no column to flow things down. Each thing sits where the
 * circle is wide enough for it.
 */
open class WearPage(context: Context) : ViewGroup(context) {
    private class Place(
        val left: Float,
        val top: Float,
        val wide: Float,
        val tall: Float,
    ) : LayoutParams(0, 0)

    protected val unit = context.wearUnit

    protected fun put(child: View, left: Float, top: Float, wide: Float, tall: Float) {
        addView(child, Place(left, top, wide, tall))
    }

    /** One line that shrinks before it is cut off. */
    protected fun words(size: Float, color: Int, lines: Int = 1) = TextView(context).apply {
        typeface = WearTheme.words(context)
        includeFontPadding = false
        gravity = Gravity.CENTER
        maxLines = lines
        setTextColor(color)
        val largest = size * unit * minOf(resources.configuration.fontScale, 1.2f)
        setAutoSizeTextTypeUniformWithConfiguration(
            (size * unit * 0.6f).toInt(),
            largest.toInt(),
            1,
            TypedValue.COMPLEX_UNIT_PX,
        )
    }

    override fun onMeasure(widthMeasureSpec: Int, heightMeasureSpec: Int) {
        setMeasuredDimension(
            MeasureSpec.getSize(widthMeasureSpec),
            MeasureSpec.getSize(heightMeasureSpec),
        )
        for (index in 0 until childCount) {
            val child = getChildAt(index)
            val place = child.layoutParams as Place
            child.measure(
                MeasureSpec.makeMeasureSpec((place.wide * unit).toInt(), MeasureSpec.EXACTLY),
                MeasureSpec.makeMeasureSpec((place.tall * unit).toInt(), MeasureSpec.EXACTLY),
            )
        }
    }

    override fun onLayout(changed: Boolean, left: Int, top: Int, right: Int, bottom: Int) {
        // A square watch gets the same circle in the middle of its screen.
        val startX = (width - SIZE * unit) / 2
        val startY = (height - SIZE * unit) / 2
        for (index in 0 until childCount) {
            val child = getChildAt(index)
            val place = child.layoutParams as Place
            val x = (startX + place.left * unit).toInt()
            val y = (startY + place.top * unit).toInt()
            child.layout(x, y, x + child.measuredWidth, y + child.measuredHeight)
        }
    }

    companion object {
        const val SIZE = 227f
    }
}
