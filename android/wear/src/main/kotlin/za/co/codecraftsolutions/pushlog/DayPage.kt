//
//  pushlog
//  DayPage.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

import android.content.Context
import android.graphics.drawable.GradientDrawable
import android.text.format.DateFormat
import android.view.Gravity
import android.view.HapticFeedbackConstants
import android.view.View
import android.widget.LinearLayout
import android.widget.TextClock

/**
 * Today: how many are done, how many are left, and two buttons that add some.
 */
class DayPage(
    context: Context,
    private val onAdd: (Int) -> Unit,
    private val onUndo: () -> Unit,
) : WearPage(context) {
    private val clock = TextClock(context).apply {
        typeface = WearTheme.words(context)
        includeFontPadding = false
        gravity = Gravity.CENTER
        format12Hour = "h:mm"
        format24Hour = "HH:mm"
        paint.textSize = 13 * unit
    }
    private val headline = words(15.5f, WearTheme.INK)
    private val undo = words(15f, WearTheme.INK).apply {
        background = pill(WearTheme.SLOT)
        isClickable = true
        isFocusable = true
        setOnClickListener { onUndo() }
    }
    private val count = NumberView(context)
    private val sets = SetsView(context)
    private val nextDay = words(15.5f, WearTheme.INK)
    private val nextSets = words(14.5f, WearTheme.INK_2)
    private val next = LinearLayout(context).apply {
        orientation = LinearLayout.VERTICAL
        gravity = Gravity.CENTER
        background = pill(WearTheme.SLOT, corner = 12f)
        val row = LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f)
        setPadding((10 * unit).toInt(), (6 * unit).toInt(), (10 * unit).toInt(), (6 * unit).toInt())
        addView(nextDay, row)
        addView(nextSets, row)
    }
    private val addOne = addButton(1, left = 17f, middle = 74f)
    private val addTen = addButton(10, left = 117.5f, middle = 153f)

    init {
        put(clock, left = 63f, top = 8f, wide = 101f, tall = 16f)
        put(headline, left = 40f, top = 26f, wide = 147f, tall = 20f)
        put(undo, left = 58f, top = 22f, wide = 111f, tall = 27f)
        put(count, left = 26f, top = 54f, wide = 175f, tall = 47f)
        put(sets, left = 27f, top = 110f, wide = 173f, tall = 52f)
        put(next, left = 27f, top = 110f, wide = 173f, tall = 52f)
        put(addOne, left = 17f, top = BUTTONS_TOP, wide = 92.5f, tall = 54f)
        put(addTen, left = 117.5f, top = BUTTONS_TOP, wide = 92.5f, tall = 54f)
    }

    fun show(day: WatchDay, adding: Int) {
        val ink = if (day.isDone) WearTheme.ON_LIME else WearTheme.INK
        setBackgroundColor(if (day.isDone) WearTheme.LIME else WearTheme.BLACK)
        clock.setTextColor(if (day.isDone) WearTheme.ON_LIME else WearTheme.INK_2)

        headline.text = when {
            day.isDone -> "Done for today"
            day.isPlanned -> "${day.left} to go"
            day.next == null -> "Plan finished"
            else -> "Rest day"
        }
        headline.setTextColor(ink)
        headline.visibility = if (adding > 0) INVISIBLE else VISIBLE
        undo.text = "Undo $adding"
        undo.contentDescription = "Take back ${WearWords.reps(adding)}"
        undo.setTextColor(ink)
        undo.background = pill(if (day.isDone) WearTheme.LIME_LINE else WearTheme.SLOT)
        undo.visibility = if (adding > 0) VISIBLE else INVISIBLE

        count.parts = when {
            day.isPlanned && !day.isDone -> listOf(
                NumberView.Part("${day.reps}", ink),
                NumberView.Part("/${day.target}", WearTheme.SLOT_MARK),
            )
            !day.isPlanned && day.reps == 0 && day.next != null ->
                listOf(NumberView.Part("Rest", ink))
            else -> listOf(NumberView.Part("${day.reps}", ink))
        }
        count.contentDescription = if (day.isPlanned && !day.isDone) {
            "${WearWords.reps(day.reps)} of ${day.target}"
        } else {
            "${WearWords.reps(day.reps)} today"
        }

        sets.day = day
        sets.visibility = if (day.isPlanned) VISIBLE else INVISIBLE
        next.visibility = if (day.isPlanned) INVISIBLE else VISIBLE
        nextDay.text = day.next?.let { WearWords.dayName(it.day) } ?: "Make the next one"
        nextSets.text = day.next?.let { WearWords.sets(it) } ?: "on your phone"

        listOf(addOne, addTen).forEach {
            it.fill = if (day.isDone) WearTheme.LIME_LINE else WearTheme.SLOT
            it.ink = ink
        }
        // The app has no other way to say a new count to someone listening.
        count.accessibilityLiveRegion = View.ACCESSIBILITY_LIVE_REGION_POLITE
    }

    private fun addButton(reps: Int, left: Float, middle: Float) = WearButton(
        context,
        left = left,
        top = BUTTONS_TOP,
        middle = middle,
        face = WearTheme.numbers(context),
        size = 26f,
    ).apply {
        label = "+$reps"
        contentDescription = "Add ${WearWords.reps(reps)}"
        setOnClickListener {
            performHapticFeedback(HapticFeedbackConstants.VIRTUAL_KEY)
            onAdd(reps)
        }
    }

    private fun pill(color: Int, corner: Float = 14f) = GradientDrawable().apply {
        setColor(color)
        cornerRadius = corner * unit
    }

    /** Some phones say it is the 24-hour clock that is wanted. */
    override fun onAttachedToWindow() {
        super.onAttachedToWindow()
        val isLong = DateFormat.is24HourFormat(context)
        clock.format12Hour = if (isLong) "HH:mm" else "h:mm"
        clock.format24Hour = clock.format12Hour
    }

    private companion object {
        const val BUTTONS_TOP = 169f
    }
}
