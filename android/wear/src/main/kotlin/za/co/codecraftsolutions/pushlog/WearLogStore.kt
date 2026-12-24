//
//  pushlog
//  WearLogStore.kt
//
//  Created by Ngonidzashe Mangudya on 2026/12/23.
//  Copyright (c) 2026 Codecraft Solutions. All rights reserved.
//  https://codecraftsolutions.co.za/
//

package za.co.codecraftsolutions.pushlog

import android.content.Context
import android.net.Uri
import android.util.Log
import com.google.android.gms.wearable.DataClient
import com.google.android.gms.wearable.DataEvent
import com.google.android.gms.wearable.DataEventBuffer
import com.google.android.gms.wearable.PutDataRequest
import com.google.android.gms.wearable.Wearable
import org.json.JSONArray
import org.json.JSONObject

/**
 * Keeps [WatchLog] on the watch, and in step with the phone.
 *
 * Google Play services does the carrying. What each side leaves is handed to
 * the other now, or whenever the two are next near each other.
 */
class WearLogStore(
    context: Context,
    private val onChange: () -> Unit,
) : DataClient.OnDataChangedListener {
    private val preferences =
        context.getSharedPreferences("pushlog_wear_log", Context.MODE_PRIVATE)
    private val dataClient = Wearable.getDataClient(context)

    var log: WatchLog = load()
        private set

    fun open() {
        dataClient.addListener(this)
        dataClient.getDataItems(uriFor(WearProtocol.TODAY_PATH)).addOnSuccessListener { items ->
            val today = items.firstOrNull()?.data?.let(::read)
            items.release()
            if (today == null) forget() else hear(today)
        }
        // Again, in case the watch was closed before these were handed over.
        log.entries.forEach(::send)
    }

    fun close() {
        dataClient.removeListener(this)
    }

    fun add(reps: Int) {
        val before = log.entries.size
        keep(log.add(reps, System.currentTimeMillis()))
        log.entries.drop(before).forEach(::send)
    }

    override fun onDataChanged(events: DataEventBuffer) {
        events.filter { it.dataItem.uri.path == WearProtocol.TODAY_PATH }.forEach { event ->
            when (event.type) {
                DataEvent.TYPE_CHANGED -> event.dataItem.data?.let(::read)?.let(::hear)
                DataEvent.TYPE_DELETED -> forget()
            }
        }
    }

    private fun hear(today: WatchToday) = keep(log.hear(today, System.currentTimeMillis()))

    private fun forget() = keep(WatchLog())

    private fun keep(next: WatchLog) {
        if (next == log) return
        log = next
        val json = JSONObject()
            .putOpt("today", next.today?.toJson())
            .put("entries", JSONArray(next.entries.map { it.toJson() }))
        preferences.edit().putString(KEY, json.toString()).apply()
        onChange()
    }

    private fun load(): WatchLog = runCatching {
        val json = JSONObject(preferences.getString(KEY, null) ?: return WatchLog())
        WatchLog(
            today = json.optJSONObject("today")?.let(WatchToday::fromJson),
            entries = json.optJSONArray("entries")
                .items { WatchEntry.fromJson(getJSONObject(it)) }
                .filterNotNull(),
        )
    }.getOrDefault(WatchLog())

    private fun send(entry: WatchEntry) {
        dataClient.putDataItem(
            PutDataRequest.create(WearProtocol.entryPath(entry.id))
                .setData(entry.toJson().toString().toByteArray(Charsets.UTF_8))
                .setUrgent(),
        ).addOnFailureListener { Log.w(LOG_TAG, "Reps are waiting for the phone", it) }
    }

    private fun read(data: ByteArray): WatchToday? =
        runCatching { WatchToday.fromJson(WearProtocol.decode(data)) }.getOrNull()

    private fun uriFor(path: String): Uri =
        Uri.Builder().scheme(PutDataRequest.WEAR_URI_SCHEME).path(path).build()

    private companion object {
        const val KEY = "log"
        const val LOG_TAG = "PushlogWear"
    }
}
