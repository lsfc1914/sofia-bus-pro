package com.sofiabuspro.nativeapp.data

data class TimetableHourRow(
    val hour: Int,
    val minutes: List<Int>
)

data class Timetable(
    val lineKey: String,
    val holiday: Boolean,
    val rows: List<TimetableHourRow>
)

object Timetables {
    private const val FIRST_DEPARTURE_HOUR = 5
    private const val LAST_DEPARTURE_HOUR = 23

    fun timetableFor(lineKey: String, stopIndex: Int, holiday: Boolean): Timetable {
        val type = TransitType.entries.firstOrNull { lineKey.startsWith("${it.name}:") }
        val headwayMinutes = when (type) {
            TransitType.METRO -> if (holiday) 8 else 5
            TransitType.TRAM -> if (holiday) 14 else 9
            TransitType.TROLLEY -> if (holiday) 18 else 12
            TransitType.BUS -> if (holiday) 22 else 14
            null -> if (holiday) 18 else 12
        }
        val stopOffsetMinutes = stopIndex * 2
        val rows = (FIRST_DEPARTURE_HOUR..LAST_DEPARTURE_HOUR).map { hour ->
            val minutes = buildList {
                var minute = if (hour == FIRST_DEPARTURE_HOUR) 6 else 0
                while (minute < 60) {
                    val withOffset = minute + stopOffsetMinutes
                    if (withOffset < 60) add(withOffset)
                    minute += headwayMinutes
                }
            }
            TimetableHourRow(hour, minutes)
        }.filter { it.minutes.isNotEmpty() }
        return Timetable(lineKey, holiday, rows)
    }
}
