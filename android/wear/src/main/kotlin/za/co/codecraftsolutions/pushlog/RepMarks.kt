//
//  pushlog
//  RepMarks.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Path
import android.graphics.RectF

/**
 * Draws a row of reps, one mark each, the way the phone draws them.
 *
 * A measured rep is as tall as it was deep, with a slanted top. One that was
 * added by hand is flat, because its depth is not known. One still to go is a
 * tick on the floor.
 */
class RepMarks(
    var color: Int = WearTheme.ON_LIME,
    var byHand: Int = WearTheme.HAND,
    var toGo: Int = WearTheme.SLOT_MARK,
) {
    private val paint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val path = Path()

    /** See [WatchToday.marks]. [places] counts the ones still to go too. */
    fun draw(canvas: Canvas, room: RectF, marks: List<Int>, places: Int, tick: Float) {
        val count = maxOf(places, marks.size)
        if (count == 0) return
        val row = rowFor(count, room.width(), tick)
        for (index in 0 until count) {
            val level = marks.getOrNull(index)
            val height = heightOf(level, room.height(), tick)
            val slant = if ((level ?: 0) >= SHALLOWEST) {
                minOf(row.mark * 0.62f, height * 0.6f)
            } else {
                0f
            }
            val left = room.left + index * row.pitch
            path.rewind()
            path.moveTo(left, room.bottom)
            path.lineTo(left, room.bottom - height + slant)
            path.lineTo(left + row.mark, room.bottom - height)
            path.lineTo(left + row.mark, room.bottom)
            path.close()
            paint.color = when (level) {
                null -> toGo
                0 -> byHand
                else -> color
            }
            canvas.drawPath(path, paint)
        }
    }

    private fun heightOf(level: Int?, room: Float, tick: Float): Float {
        if (level == null) return tick
        if (level < SHALLOWEST) return room * 0.5f
        val share = (minOf(level, DEEPEST) - SHALLOWEST).toFloat() / (DEEPEST - SHALLOWEST)
        return room * (0.22f + 0.78f * share)
    }

    data class Row(val pitch: Float, val mark: Float)

    companion object {
        private const val SHALLOWEST = 45
        private const val DEEPEST = 100

        /** Marks take half of the space they are given, up to a width. */
        fun rowFor(count: Int, width: Float, tick: Float): Row {
            val widest = tick * 3.6f
            if (count <= 1) return Row(0f, minOf(widest, width))
            val mark = minOf(width / (count - 0.5f) * 0.5f, widest)
            return Row((width - mark) / (count - 1), mark)
        }

        /** Where the lime behind the first [done] marks ends. */
        fun reach(done: Int, count: Int, width: Float, tick: Float): Float {
            if (done <= 0) return 0f
            if (done >= count) return width
            val row = rowFor(count, width, tick)
            return done * row.pitch - (row.pitch - row.mark) / 2
        }
    }
}
