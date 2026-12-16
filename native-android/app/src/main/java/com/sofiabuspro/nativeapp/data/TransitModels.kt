package com.sofiabuspro.nativeapp.data

enum class TransitType(val emoji: String, val color: Int, val labelBg: String, val labelEn: String) {
    METRO("🚇", 0xFF538DD3, "Метро", "Metro"),
    TRAM("🚋", 0xFFE88935, "Трамвай", "Tram"),
    TROLLEY("🚎", 0xFF9B74D7, "Тролей", "Trolleybus"),
    BUS("🚌", 0xFF42A85A, "Автобус", "Bus")
}

data class TransitVehicle(
    val id: String,
    val lineNumber: String,
    val type: TransitType,
    val routeName: String,
    val destination: String,
    val latitude: Double,
    val longitude: Double,
    val heading: Float,
    val delayMinutes: Int,
    val currentStop: Int,
    val totalStops: Int
) {
    val lineKey: String
        get() = "${type.name}:$lineNumber"
}

data class TransitLine(
    val number: String,
    val type: TransitType,
    val name: String
) {
    val key: String
        get() = "${type.name}:$number"
}

data class TransitStop(
    val id: String,
    val name: String,
    val latitude: Double,
    val longitude: Double
)

data class TransitUiState(
    val vehicles: List<TransitVehicle> = emptyList(),
    val selectedVehicleId: String? = null,
    val selectedLines: Set<String> = emptySet(),
    val favoriteVehicleIds: Set<String> = emptySet()
) {
    val selectedVehicle: TransitVehicle?
        get() = vehicles.firstOrNull { it.id == selectedVehicleId }

    val visibleVehicles: List<TransitVehicle>
        get() = vehicles.filter { selectedLines.isEmpty() || it.lineKey in selectedLines }
}

val sampleLines = listOf(
    TransitLine("M1", TransitType.METRO, "М1 · Сливница – Бизнес парк"),
    TransitLine("M2", TransitType.METRO, "М2 · Обеля – Витоша"),
    TransitLine("M3", TransitType.METRO, "М3 · Горна баня – Хаджи Димитър"),
    TransitLine("M4", TransitType.METRO, "М4 · Обеля – Летище София"),
    TransitLine("1", TransitType.TRAM, "Трамвай 1"),
    TransitLine("3", TransitType.TRAM, "Трамвай 3"),
    TransitLine("3A", TransitType.TRAM, "Трамвай 3А"),
    TransitLine("5", TransitType.TRAM, "Трамвай 5"),
    TransitLine("7", TransitType.TRAM, "Трамвай 7"),
    TransitLine("9", TransitType.TRAM, "Трамвай 9"),
    TransitLine("2", TransitType.TROLLEY, "Тролейбус 2"),
    TransitLine("9", TransitType.TROLLEY, "Тролейбус 9"),
    TransitLine("72", TransitType.BUS, "Автобус 72"),
    TransitLine("76", TransitType.BUS, "Автобус 76"),
    TransitLine("204", TransitType.BUS, "Автобус 204")
)

val sampleStops = listOf(
    "бул. Христо Ботев",
    "пл. Македония",
    "бул. Прага",
    "НДК",
    "пл. България",
    "бул. Черни връх",
    "Семинарията",
    "Орлов мост",
    "СУ „Св. Климент Охридски“",
    "пл. Александър Невски",
    "Централна гара"
)

val sampleMapStops = listOf(
    TransitStop("stop-ndk", "НДК", 42.6879, 23.3181),
    TransitStop("stop-pat", "бул. Прага", 42.6898, 23.3158),
    TransitStop("stop-mac", "пл. Македония", 42.6951, 23.3174),
    TransitStop("stop-vaz", "пл. Възраждане", 42.7002, 23.3148),
    TransitStop("stop-orlov", "Орлов мост", 42.6915, 23.3349),
    TransitStop("stop-university", "СУ „Св. Климент Охридски“", 42.6933, 23.3358),
    TransitStop("stop-alexander", "пл. Александър Невски", 42.6966, 23.3322),
    TransitStop("stop-central", "Централна гара", 42.7111, 23.3218)
)
