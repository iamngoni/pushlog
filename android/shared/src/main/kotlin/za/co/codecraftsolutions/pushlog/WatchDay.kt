//
//  pushlog
//  WatchDay.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

/** One day as the watch shows it. */
data class WatchDay(
    val reps: Int,
    /** One number for each rep, in the order they were done. */
    val marks: List<Int>,
    val sets: Int,
    val repsPerSet: Int,
    val next: WatchPlannedDay?,
) {
    val target: Int get() = sets * repsPerSet
    val left: Int get() = maxOf(target - reps, 0)
    val isPlanned: Boolean get() = target > 0
    val isDone: Boolean get() = isPlanned && reps >= target

    /**
     * The reps that have gone into the set at [index]. It does not matter how
     * they were done: 20 in one go finish a set of 14 and start the next.
     */
    fun marksIn(index: Int): List<Int> =
        marks.drop(index * repsPerSet).take(repsPerSet)
}
