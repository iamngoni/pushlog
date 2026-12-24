//
//  pushlog
//  SetsView.kt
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
import android.graphics.RectF
import android.view.View

/** Today's planned sets, one lane each, filling with lime as they are done. */
class SetsView(context: Context) : View(context) {
    var day: WatchDay? = null
        set(value) {
            if (field == value) return
            field = value
            contentDescription = value?.let { day ->
                val full = (0 until day.sets).count { day.marksIn(it).size == day.repsPerSet }
                "$full of ${day.sets} sets full"
            }
            invalidate()
        }

    private val unit = context.wearUnit
    private val paint = Paint(Paint.ANTI_ALIAS_FLAG)
    private val marks = RepMarks()
    private val outline = Path()
    private val room = RectF()

    override fun onDraw(canvas: Canvas) {
        val day = day ?: return
        if (day.sets == 0) return
        val gap = 2 * unit
        val tall = (height - gap * (day.sets - 1)) / day.sets
        if (!day.isDone) {
            outline.rewind()
            outline.addRoundRect(
                0f, 0f, width.toFloat(), height.toFloat(),
                CORNER * unit, CORNER * unit, Path.Direction.CW,
            )
            canvas.clipPath(outline)
        }
        for (set in 0 until day.sets) {
            drawLane(canvas, day, day.marksIn(set), top = set * (tall + gap), tall = tall)
        }
    }

    private fun drawLane(canvas: Canvas, day: WatchDay, done: List<Int>, top: Float, tall: Float) {
        val side = if (day.isDone) 0f else 8 * unit
        val wide = width - side * 2
        val tick = 3 * unit
        if (day.isDone) {
            // The page is already the reps, so all a set needs is a floor.
            paint.color = WearTheme.ON_LIME
            canvas.drawRect(0f, top + tall - unit, width.toFloat(), top + tall, paint)
        } else {
            paint.color = WearTheme.SLOT
            canvas.drawRect(0f, top, width.toFloat(), top + tall, paint)
            val reach = RepMarks.reach(done.size, day.repsPerSet, wide, tick)
            paint.color = WearTheme.LIME
            val end = if (reach >= wide) width.toFloat() else side + reach
            if (reach > 0) canvas.drawRect(0f, top, end, top + tall, paint)
        }
        room.set(side, top + tall * 0.2f, width - side, top + tall)
        marks.draw(canvas, room, done, day.repsPerSet, tick)
    }

    private companion object {
        const val CORNER = 12f
    }
}
