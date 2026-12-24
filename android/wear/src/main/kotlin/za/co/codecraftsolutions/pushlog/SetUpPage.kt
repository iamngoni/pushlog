//
//  pushlog
//  SetUpPage.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

import android.content.Context

/** Before the phone has said anything, or after someone signed out of it. */
class SetUpPage(context: Context) : WearPage(context) {
    init {
        setBackgroundColor(WearTheme.BLACK)
        put(
            NumberView(context).apply {
                parts = listOf(NumberView.Part("Hello", WearTheme.INK))
                contentDescription = "Hello"
            },
            left = 40f, top = 54f, wide = 147f, tall = 44f,
        )
        put(
            words(15.5f, WearTheme.INK_2, lines = 3).apply {
                text = "Open Pushlog on your phone to see today here."
            },
            left = 32f, top = 112f, wide = 163f, tall = 62f,
        )
    }
}
