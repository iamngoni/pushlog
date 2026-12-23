//
//  pushlog
//  WearWords.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

import java.text.SimpleDateFormat
import java.util.Locale

/** How things are said on the watch. The phone uses the same words. */
object WearWords {
    fun reps(count: Int): String = if (count == 1) "1 rep" else "$count reps"

    fun effort(score: Int): String = when {
        score <= 3 -> "light"
        score <= 6 -> "moderate"
        score <= 8 -> "hard"
        else -> "all out"
    }

    /** `Friday` */
    fun dayName(key: String): String =
        WatchLog.dateOf(key)?.let { SimpleDateFormat("EEEE", Locale.getDefault()).format(it) }
            ?: key

    fun sets(planned: WatchPlannedDay): String = if (planned.sets == 1) {
        "1 set of ${planned.repsPerSet}"
    } else {
        "${planned.sets} sets of ${planned.repsPerSet}"
    }
}
