//
//  pushlog
//  WatchEntry.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

import java.util.UUID
import org.json.JSONObject

/**
 * Reps added with a button on the watch.
 *
 * The watch keeps each one until it hears that it arrived, so the same one
 * can be delivered more than once. Its id stops it from counting twice.
 */
data class WatchEntry(
    val id: String,
    val reps: Int,
    /** Milliseconds since 1970. */
    val at: Long,
    val owner: String?,
) {
    fun toJson(): JSONObject = JSONObject()
        .put("id", id)
        .put("reps", reps)
        .put("at", at)
        .putOpt("owner", owner)

    fun toMap(): Map<String, Any> = buildMap {
        put("id", id)
        put("reps", reps)
        put("at", at)
        if (owner != null) put("owner", owner)
    }

    companion object {
        /** Marks an id as the watch's own. The app looks for the same word. */
        const val PREFIX = "watch-"

        /** More than anyone adds with one button. */
        const val MOST_REPS = 999

        fun newId(): String = PREFIX + UUID.randomUUID().toString().replace("-", "")

        /** Null when it makes no sense. */
        fun fromJson(json: JSONObject): WatchEntry? {
            val id = json.optString("id")
            val reps = json.optInt("reps", 0)
            val at = json.optLong("at", 0)
            if (id.isEmpty() || reps !in 1..MOST_REPS || at <= 0) return null
            return WatchEntry(id, reps, at, json.optString("owner").ifEmpty { null })
        }
    }
}
