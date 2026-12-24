//
//  pushlog
//  WatchToday.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

import org.json.JSONArray
import org.json.JSONObject

/** What the phone last said about today. */
data class WatchToday(
    /** Whose day it is. Reps logged for one person never reach another. */
    val owner: String,
    val day: String,
    val reps: Int,
    /**
     * One number for each rep: its depth, 1 when the camera saw it but did
     * not save how deep, and 0 when it was added by hand.
     */
    val marks: List<Int> = emptyList(),
    val sets: Int = 0,
    val repsPerSet: Int = 0,
    val ahead: List<WatchPlannedDay> = emptyList(),
    /** Reps from the watch that have arrived. */
    val kept: List<String> = emptyList(),
) {
    fun toJson(): JSONObject = JSONObject()
        .put("owner", owner)
        .put("day", day)
        .put("reps", reps)
        .put("marks", JSONArray(marks))
        .put("sets", sets)
        .put("repsPerSet", repsPerSet)
        .put(
            "ahead",
            JSONArray(
                ahead.map {
                    JSONObject()
                        .put("day", it.day)
                        .put("sets", it.sets)
                        .put("repsPerSet", it.repsPerSet)
                },
            ),
        )
        .put("kept", JSONArray(kept))

    companion object {
        /** Null when it is not all there. */
        fun fromJson(json: JSONObject): WatchToday? = runCatching {
            WatchToday(
                owner = json.getString("owner"),
                day = json.getString("day"),
                reps = json.getInt("reps"),
                marks = json.optJSONArray("marks").items { getInt(it) },
                sets = json.optInt("sets", 0),
                repsPerSet = json.optInt("repsPerSet", 0),
                ahead = json.optJSONArray("ahead").items {
                    val planned = getJSONObject(it)
                    WatchPlannedDay(
                        day = planned.getString("day"),
                        sets = planned.getInt("sets"),
                        repsPerSet = planned.getInt("repsPerSet"),
                    )
                },
                kept = json.optJSONArray("kept").items { getString(it) },
            )
        }.getOrNull()
    }
}

/** Every item of a list that may not be there. */
inline fun <T> JSONArray?.items(read: JSONArray.(Int) -> T): List<T> =
    if (this == null) emptyList() else (0 until length()).map { read(it) }
