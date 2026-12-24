package za.co.codecraftsolutions.pushlog

import android.content.Context
import android.os.Build
import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.ExerciseSegment
import androidx.health.connect.client.records.ExerciseSessionRecord
import androidx.health.connect.client.records.HeartRateRecord
import androidx.health.connect.client.records.Record
import androidx.health.connect.client.records.TotalCaloriesBurnedRecord
import androidx.health.connect.client.records.metadata.Device
import androidx.health.connect.client.records.metadata.Metadata
import androidx.health.connect.client.units.Energy
import java.time.Instant
import java.time.ZoneId

class HealthConnectWorkoutWriter(private val context: Context) {
    data class HeartRateSample(val sampledAtEpochMilliseconds: Long, val bpm: Double)

    private val workouts = HealthPermission.getWritePermission(ExerciseSessionRecord::class)
    private val heartRate = HealthPermission.getWritePermission(HeartRateRecord::class)
    private val calories = HealthPermission.getWritePermission(TotalCaloriesBurnedRecord::class)

    /** All that is asked for. Saving a workout only takes the first. */
    val permissions = setOf(workouts, heartRate, calories)

    fun isAvailable(): Boolean =
        HealthConnectClient.getSdkStatus(context) == HealthConnectClient.SDK_AVAILABLE

    /** Whether workouts may be saved. Heart rate and calories go along if they may be too. */
    suspend fun isAllowed(): Boolean = isAvailable() && isEnough(granted())

    fun isEnough(granted: Set<String>): Boolean = workouts in granted

    suspend fun savePhoneWorkout(
        externalId: String,
        reps: Int,
        durationMilliseconds: Long,
        endedAtEpochMilliseconds: Long,
        effortScore: Int?,
    ): Boolean {
        if (reps <= 0 || externalId.isBlank() || !isAllowed()) return false

        val end = Instant.ofEpochMilli(endedAtEpochMilliseconds)
        val phone = Device(
            type = Device.TYPE_PHONE,
            manufacturer = Build.MANUFACTURER,
            model = Build.MODEL,
        )
        client().insertRecords(
            listOf(
                session(
                    externalId = externalId,
                    device = phone,
                    start = end.minusMillis(maxOf(durationMilliseconds, 1_000)),
                    end = end,
                    reps = reps,
                    effortScore = effortScore,
                ),
            ),
        )
        return true
    }

    suspend fun saveWatchWorkout(
        externalId: String,
        reps: Int,
        startedAtEpochMilliseconds: Long,
        endedAtEpochMilliseconds: Long,
        heartRateSamples: List<HeartRateSample>,
        activeCalories: Double,
        effortScore: Int?,
    ): Boolean {
        if (reps <= 0 || externalId.isBlank() || !isAvailable()) return false
        val granted = granted()
        if (!isEnough(granted)) return false

        val end = Instant.ofEpochMilli(endedAtEpochMilliseconds)
        val startCandidate = Instant.ofEpochMilli(startedAtEpochMilliseconds)
        val start = if (startCandidate < end) startCandidate else end.minusSeconds(1)
        val zoneRules = ZoneId.systemDefault().rules
        val watch = Device(
            type = Device.TYPE_WATCH,
            manufacturer = "Wear OS",
            model = "Paired watch",
        )
        val records = mutableListOf<Record>(
            session(
                externalId = externalId,
                device = watch,
                start = start,
                end = end,
                reps = reps,
                effortScore = effortScore,
            ),
        )

        val samples = heartRateSamples
            .asSequence()
            .filter { it.bpm in 1.0..300.0 }
            .map {
                HeartRateRecord.Sample(
                    time = Instant.ofEpochMilli(it.sampledAtEpochMilliseconds).coerceIn(start, end),
                    beatsPerMinute = it.bpm.toLong(),
                )
            }
            .distinctBy { it.time }
            .sortedBy { it.time }
            .toList()
        if (samples.isNotEmpty() && heartRate in granted) {
            records += HeartRateRecord(
                startTime = start,
                startZoneOffset = zoneRules.getOffset(start),
                endTime = end,
                endZoneOffset = zoneRules.getOffset(end),
                samples = samples,
                metadata = Metadata.activelyRecorded(
                    device = watch,
                    clientRecordId = "$externalId-heart-rate",
                    clientRecordVersion = 1,
                ),
            )
        }
        if (activeCalories > 0 && calories in granted) {
            records += TotalCaloriesBurnedRecord(
                startTime = start,
                startZoneOffset = zoneRules.getOffset(start),
                endTime = end,
                endZoneOffset = zoneRules.getOffset(end),
                energy = Energy.kilocalories(activeCalories),
                metadata = Metadata.activelyRecorded(
                    device = watch,
                    clientRecordId = "$externalId-calories",
                    clientRecordVersion = 1,
                ),
            )
        }

        client().insertRecords(records)
        return true
    }

    private fun session(
        externalId: String,
        device: Device,
        start: Instant,
        end: Instant,
        reps: Int,
        effortScore: Int?,
    ): ExerciseSessionRecord {
        val zoneRules = ZoneId.systemDefault().rules
        val count = if (reps == 1) "1 push-up" else "$reps push-ups"
        val effort = if (effortScore != null && effortScore in 1..10) ", effort $effortScore of 10" else ""
        return ExerciseSessionRecord(
            startTime = start,
            startZoneOffset = zoneRules.getOffset(start),
            endTime = end,
            endZoneOffset = zoneRules.getOffset(end),
            metadata = Metadata.activelyRecorded(
                device = device,
                clientRecordId = externalId,
                clientRecordVersion = 1,
            ),
            exerciseType = ExerciseSessionRecord.EXERCISE_TYPE_CALISTHENICS,
            title = "Push-ups",
            notes = count + effort,
            segments = listOf(
                ExerciseSegment(
                    startTime = start,
                    endTime = end,
                    segmentType = ExerciseSegment.EXERCISE_SEGMENT_TYPE_OTHER_WORKOUT,
                    repetitions = reps,
                ),
            ),
        )
    }

    private fun Instant.coerceIn(start: Instant, end: Instant): Instant = when {
        this < start -> start
        this > end -> end
        else -> this
    }

    private suspend fun granted(): Set<String> =
        client().permissionController.getGrantedPermissions()

    private fun client(): HealthConnectClient = HealthConnectClient.getOrCreate(context)
}
