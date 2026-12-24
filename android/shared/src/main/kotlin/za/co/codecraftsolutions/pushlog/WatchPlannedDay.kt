//
//  pushlog
//  WatchPlannedDay.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

/** A session coming up, so the watch can turn to the right day by itself. */
data class WatchPlannedDay(
    /** `2026-08-28` */
    val day: String,
    val sets: Int,
    val repsPerSet: Int,
)
