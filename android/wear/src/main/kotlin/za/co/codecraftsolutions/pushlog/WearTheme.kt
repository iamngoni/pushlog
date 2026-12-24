//
//  pushlog
//  WearTheme.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

import android.content.Context
import android.graphics.Typeface

/**
 * The colours and type of the phone app.
 *
 * Lime means reps you have done, and nothing else. A page turns lime when the
 * day is finished, or while a set is being counted.
 */
object WearTheme {
    val BLACK = 0xFF000000.toInt()
    val INK = 0xFFF3F6E8.toInt()
    val INK_2 = 0xFFB3B8A4.toInt()
    val SLOT = 0xFF1F2318.toInt()
    val SLOT_MARK = 0xFF6A7059.toInt()
    val LIME = 0xFFC8F135.toInt()
    val ON_LIME = 0xFF14160E.toInt()
    val LIME_LINE = 0xFFAFD51F.toInt()
    val HAND = 0xFF66830F.toInt()

    private val faces = mutableMapOf<String, Typeface>()

    fun numbers(context: Context): Typeface = face(context, "BarlowCondensed-SemiBold.ttf")

    fun words(context: Context): Typeface = face(context, "Barlow-SemiBold.ttf")

    private fun face(context: Context, file: String): Typeface =
        faces.getOrPut(file) { Typeface.createFromAsset(context.assets, file) }
}
