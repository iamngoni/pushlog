//
//  pushlog
//  WatchLogTest.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

import java.util.Calendar
import java.util.TimeZone
import kotlin.random.Random
import org.json.JSONObject
import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class WatchLogTest {
    private val harare = TimeZone.getTimeZone("Africa/Harare")

    private fun at(day: Int, hour: Int = 9): Long = Calendar.getInstance(harare).apply {
        clear()
        set(2026, Calendar.DECEMBER, day, hour, 0)
    }.timeInMillis

    private fun today(
        day: String = "2026-12-23",
        reps: Int = 0,
        marks: List<Int> = List(reps) { 90 },
        sets: Int = 3,
        kept: List<String> = emptyList(),
        owner: String = "alex",
    ) = WatchToday(
        owner = owner,
        day = day,
        reps = reps,
        marks = marks,
        sets = sets,
        repsPerSet = if (sets == 0) 0 else 14,
        ahead = listOf(
            WatchPlannedDay("2026-12-25", 3, 14),
            WatchPlannedDay("2026-12-28", 3, 15),
        ),
        kept = kept,
    )

    private fun WatchLog.on(day: Int, adding: Int = 0) = day(at(day), adding, harare)!!

    @Test
    fun `says nothing until the phone has`() {
        assertNull(WatchLog().day(at(23), timeZone = harare))
        assertEquals(WatchLog(), WatchLog().add(10, at(23)))
    }

    @Test
    fun `counts what the phone knows, what is waiting and what can be undone`() {
        val log = WatchLog().hear(today(reps = 28), at(23)).add(4, at(23))
        assertEquals(32, log.on(23).reps)
        assertEquals(10, log.on(23).left)
        assertEquals(42, log.on(23, adding = 10).reps)
        assertTrue(log.on(23, adding = 10).isDone)
        // Added by hand, so with no depth.
        assertEquals(List(28) { 90 } + List(4) { 0 }, log.on(23).marks)
    }

    @Test
    fun `turns to the next day without the phone`() {
        val log = WatchLog().hear(today(reps = 42), at(23)).add(5, at(23))
        val rest = log.on(24)
        assertEquals(0, rest.reps)
        assertEquals(false, rest.isPlanned)
        assertEquals("2026-12-25", rest.next?.day)

        val friday = log.on(25)
        assertEquals(42, friday.target)
        assertEquals(0, friday.reps)
        assertEquals("2026-12-28", friday.next?.day)
    }

    @Test
    fun `never shows one person's reps to another`() {
        val log = WatchLog().hear(today(), at(23)).add(10, at(23))
            .hear(today(owner = "maya"), at(23))
        assertEquals(0, log.on(23).reps)
        assertTrue(log.entries.isEmpty())
    }

    @Test
    fun `pours reps into sets however they were done`() {
        val day = WatchLog().hear(today(reps = 20), at(23)).on(23)
        assertEquals(listOf(14, 6, 0), (0..2).map { day.marksIn(it).size })
    }

    /**
     * Whatever order things happen in, and however often the phone is told
     * the same thing, the watch shows each rep once.
     */
    @Test
    fun `shows every rep exactly once through any delivery`() {
        val random = Random(20261223)
        repeat(400) {
            var log = WatchLog().hear(today(), at(23))
            val phone = linkedMapOf<String, Int>()
            var done = 0
            repeat(random.nextInt(1, 25)) {
                when (random.nextInt(3)) {
                    0 -> {
                        val reps = random.nextInt(1, 30)
                        log = log.add(reps, at(23))
                        done += reps
                    }
                    // Some of what is waiting gets through, perhaps again.
                    1 -> log.entries.filter { random.nextBoolean() }
                        .forEach { phone[it.id] = it.reps }
                    // The phone says how things stand.
                    2 -> log = log.hear(
                        today(reps = phone.values.sum(), kept = phone.keys.toList()),
                        at(23),
                    )
                }
                assertEquals(done, log.on(23).reps)
                assertEquals(done, log.on(23).marks.size)
            }
        }
    }

    @Test
    fun `fills in for reps the phone stopped listing`() {
        val log = WatchLog().hear(today(reps = 500, marks = List(400) { 80 }), at(23))
        assertEquals(500, log.on(23).marks.size)
        assertEquals(List(100) { 1 }, log.on(23).marks.drop(400))
    }

    @Test
    fun `survives being written down and read back`() {
        val random = Random(7)
        repeat(200) {
            val reps = random.nextInt(0, 90)
            val day = today(
                reps = reps,
                marks = List(reps) { random.nextInt(0, 101) },
                sets = random.nextInt(0, 6),
                kept = List(random.nextInt(0, 5)) { WatchEntry.newId() },
            )
            assertEquals(day, WatchToday.fromJson(JSONObject(day.toJson().toString())))
            val entry = WatchEntry(WatchEntry.newId(), random.nextInt(1, 1_000), at(23), "alex")
            assertEquals(entry, WatchEntry.fromJson(JSONObject(entry.toJson().toString())))
        }
    }

    @Test
    fun `refuses what makes no sense`() {
        assertNull(WatchToday.fromJson(JSONObject("""{"day":"2026-12-23"}""")))
        assertNull(WatchEntry.fromJson(JSONObject("""{"id":"a","reps":0,"at":5}""")))
        assertNull(WatchEntry.fromJson(JSONObject("""{"id":"","reps":5,"at":5}""")))
        assertNull(WatchEntry.fromJson(JSONObject("""{"id":"a","reps":5000,"at":5}""")))
    }
}
