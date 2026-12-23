//
//  pushlog
//  NumberView.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

import android.content.Context
import android.graphics.Canvas
import android.graphics.Paint
import android.view.View

/**
 * A number as tall as the view, with nothing above or below its digits.
 *
 * Several parts can each have a colour, and a word can follow the last.
 */
class NumberView(context: Context) : View(context) {
    data class Part(val text: String, val color: Int)

    var parts: List<Part> = emptyList()
        set(value) {
            if (field == value) return
            field = value
            invalidate()
        }

    var word: Part? = null
        set(value) {
            if (field == value) return
            field = value
            invalidate()
        }

    private val numbers = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        typeface = WearTheme.numbers(context)
    }
    private val words = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        typeface = WearTheme.words(context)
    }

    override fun onDraw(canvas: Canvas) {
        numbers.textSize = height / DIGITS
        words.textSize = WORD_SIZE * context.wearUnit
        val gap = WORD_GAP * context.wearUnit
        val following = word
        val wordWidth = following?.let { gap + words.measureText(it.text) } ?: 0f
        val wide = parts.sumOf { numbers.measureText(it.text).toDouble() }.toFloat()
        val room = width - wordWidth
        if (wide > room) numbers.textSize *= room / wide

        val shown = minOf(wide, room)
        var x = (width - shown - wordWidth) / 2
        // Shrunk to fit, it stays in the middle of where it would have been.
        val baseline = (height + numbers.textSize * DIGITS) / 2
        parts.forEach { part ->
            numbers.color = part.color
            canvas.drawText(part.text, x, baseline, numbers)
            x += numbers.measureText(part.text)
        }
        following?.let {
            words.color = it.color
            canvas.drawText(it.text, x + gap, baseline, words)
        }
    }

    private companion object {
        /** How much of the type size a digit stands tall. */
        const val DIGITS = 0.7f
        const val WORD_SIZE = 18f
        const val WORD_GAP = 7f
    }
}
