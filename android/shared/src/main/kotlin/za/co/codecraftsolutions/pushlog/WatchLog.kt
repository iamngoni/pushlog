//
//  pushlog
//  WatchLog.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone

/**
 * The watch's copy of today: what the phone last said, and any reps added
 * here that the phone has not confirmed.
 *
 * The two are kept apart so that nothing is lost or counted twice. An entry
 * stays until the phone names it as one it has, however long the phone is
 * away and however often the entry has to be sent.
 */
data class WatchLog(
    val today: WatchToday? = null,
    val entries: List<WatchEntry> = emptyList(),
) {
    /** Takes the phone's word for today, and lets go of the entries it has. */
    fun hear(today: WatchToday, now: Long): WatchLog {
        val kept = today.kept.toSet()
        return WatchLog(
            today = today,
            entries = entries.filterNot {
                it.id in kept ||
                    (it.owner != null && it.owner != today.owner) ||
                    now - it.at > LONGEST_WAIT
            },
        )
    }

    /** The same log when there is nobody to add them for. */
    fun add(reps: Int, now: Long, id: String = WatchEntry.newId()): WatchLog {
        val today = today ?: return this
        if (reps <= 0) return this
        val entry = WatchEntry(id, minOf(reps, WatchEntry.MOST_REPS), now, today.owner)
        return copy(entries = entries + entry)
    }

    /**
     * Today as it stands at [now], with [adding] reps that can still be taken
     * back. Null until the phone has said anything.
     */
    fun day(
        now: Long,
        adding: Int = 0,
        timeZone: TimeZone = TimeZone.getDefault(),
    ): WatchDay? {
        val today = today ?: return null
        val key = maxOf(keyFor(now, timeZone), today.day)
        val isSameDay = key == today.day
        val planned = if (isSameDay) {
            WatchPlannedDay(key, today.sets, today.repsPerSet)
        } else {
            today.ahead.firstOrNull { it.day == key }
        }

        val base = if (isSameDay) today.reps else 0
        val known = if (isSameDay) today.marks.take(base) else emptyList()
        val added = maxOf(adding, 0) +
            entries.filter { keyFor(it.at, timeZone) == key }.sumOf { it.reps }
        return WatchDay(
            reps = base + added,
            // The phone stops listing them after a few hundred.
            marks = known + List(base - known.size) { 1 } + List(added) { 0 },
            sets = planned?.sets ?: 0,
            repsPerSet = planned?.repsPerSet ?: 0,
            next = today.ahead.firstOrNull { it.day > key },
        )
    }

    companion object {
        /** Long after this an entry has no way back to the phone. */
        const val LONGEST_WAIT = 60L * 24 * 60 * 60 * 1_000

        /** `2026-08-28`, whatever language or calendar the watch is set to. */
        fun keyFor(at: Long, timeZone: TimeZone = TimeZone.getDefault()): String =
            format(timeZone).format(Date(at))

        /** Midnight at the start of a day written as `2026-08-28`. */
        fun dateOf(key: String, timeZone: TimeZone = TimeZone.getDefault()): Date? =
            runCatching { format(timeZone).parse(key) }.getOrNull()

        private fun format(timeZone: TimeZone) =
            SimpleDateFormat("yyyy-MM-dd", Locale.ROOT).apply { this.timeZone = timeZone }
    }
}
