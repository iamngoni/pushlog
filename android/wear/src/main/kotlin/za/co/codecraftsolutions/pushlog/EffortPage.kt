//
//  pushlog
//  EffortPage.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

import android.content.Context
import android.view.InputDevice
import android.view.MotionEvent

/** How hard the set was, before it is kept. */
class EffortPage(
    context: Context,
    onChosen: (Int) -> Unit,
    private val onDone: () -> Unit,
) : WearPage(context) {
    private val answer = NumberView(context)
    private val help = words(15f, WearTheme.INK_2, lines = 2).apply {
        text = "Tap a bar, or turn the crown"
    }
    private val bars = EffortBarsView(context) { score ->
        render(score)
        onChosen(score)
    }
    private val done = WearButton(
        context,
        left = 30f,
        top = DONE_TOP,
        middle = SIZE / 2,
        face = WearTheme.words(context),
        size = 18f,
    ).apply {
        ink = WearTheme.ON_LIME
        setOnClickListener { onDone() }
    }
    private var turned = 0f

    init {
        setBackgroundColor(WearTheme.BLACK)
        isFocusable = true
        isFocusableInTouchMode = true
        put(words(15.5f, WearTheme.INK).apply { text = "How hard?" }, 43f, 20f, 141f, 20f)
        put(answer, left = 40f, top = 48f, wide = 147f, tall = 45f)
        put(help, left = 45f, top = 48f, wide = 137f, tall = 45f)
        put(bars, left = 29f, top = 101f, wide = 169f, tall = 52f)
        put(done, left = 30f, top = DONE_TOP, wide = 167f, tall = 54f)
    }

    fun show(score: Int, isSaving: Boolean) {
        bars.score = score
        render(score)
        done.label = if (isSaving) "Saving" else "Done"
        done.contentDescription = if (isSaving) "Saving" else "Done. Saves the set on your phone"
        done.fill = if (isSaving) WearTheme.INK_2 else WearTheme.INK
        done.isEnabled = !isSaving
    }

    private fun render(score: Int) {
        answer.visibility = if (score > 0) VISIBLE else INVISIBLE
        help.visibility = if (score > 0) INVISIBLE else VISIBLE
        if (score == 0) return
        answer.parts = listOf(NumberView.Part("$score", WearTheme.INK))
        answer.word = NumberView.Part(WearWords.effort(score), WearTheme.INK_2)
        answer.contentDescription = "$score, ${WearWords.effort(score)}"
    }

    override fun onAttachedToWindow() {
        super.onAttachedToWindow()
        // The crown only speaks to whatever has the focus.
        requestFocus()
    }

    override fun onGenericMotionEvent(event: MotionEvent): Boolean {
        if (
            event.action != MotionEvent.ACTION_SCROLL ||
            !event.isFromSource(InputDevice.SOURCE_ROTARY_ENCODER)
        ) {
            return super.onGenericMotionEvent(event)
        }
        turned -= event.getAxisValue(MotionEvent.AXIS_SCROLL)
        val steps = turned.toInt()
        if (steps != 0) {
            turned -= steps
            bars.choose(bars.score + steps)
        }
        return true
    }

    private companion object {
        const val DONE_TOP = 165f
    }
}
