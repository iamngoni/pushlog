package za.co.codecraftsolutions.pushlog

import org.json.JSONObject

object WearProtocol {
    const val PATH = "/pushlog/workout"
    const val CAPABILITY = "pushlog_workout"

    // What the watch should show for today. Kept in step by Google Play
    // services, so it gets there even if neither app is open.
    const val TODAY_PATH = "/pushlog/today"

    // One item for each time reps were added on the watch. The phone takes
    // them away once they are in the training log.
    const val ENTRIES_PATH = "/pushlog/entries"

    fun entryPath(id: String) = "$ENTRIES_PATH/$id"

    fun encode(type: String, values: Map<String, Any?> = emptyMap()): ByteArray {
        val payload = JSONObject().put("type", type)
        values.forEach { (key, value) -> payload.put(key, JSONObject.wrap(value)) }
        return payload.toString().toByteArray(Charsets.UTF_8)
    }

    fun decode(bytes: ByteArray): JSONObject =
        JSONObject(bytes.toString(Charsets.UTF_8))
}
