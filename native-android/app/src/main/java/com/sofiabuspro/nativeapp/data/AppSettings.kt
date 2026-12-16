package com.sofiabuspro.nativeapp.data

enum class AppLanguage(val code: String, val label: String) {
    BG("bg", "БГ"),
    EN("en", "EN")
}

enum class MapStyleId(val id: String, val labelBg: String, val labelEn: String, val url: String) {
    DARK(
        "carto_dark",
        "Тъмна",
        "Dark",
        "https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png"
    ),
    LIGHT(
        "carto_light",
        "Светла",
        "Light",
        "https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png"
    ),
    CONTRAST(
        "carto_contrast",
        "Контрастна",
        "Contrast",
        "https://{s}.basemaps.cartocdn.com/dark_nolabels/{z}/{x}/{y}.png"
    );

    companion object {
        fun fromId(id: String): MapStyleId = entries.firstOrNull { it.id == id } ?: DARK
    }
}

enum class MapStartPosition(val labelBg: String, val labelEn: String) {
    MY_LOCATION("Моята локация", "My location"),
    CITY_CENTER("Центърът на София", "City center"),
    SELECTED_STOP("Избрана спирка", "Selected stop")
}

enum class NewsCheckFrequency(val hours: Int, val labelBg: String, val labelEn: String) {
    ONE_HOUR(1, "1 час", "1 hour"),
    TWO_HOURS(2, "2 часа", "2 hours"),
    SIX_HOURS(6, "6 часа", "6 hours"),
    DAILY(24, "Всеки ден", "Daily")
}

data class AppSettings(
    val language: AppLanguage = AppLanguage.BG,
    val mapStyle: MapStyleId = MapStyleId.DARK,
    val darkMode: Boolean = true,
    val keepFiltersOnRestart: Boolean = false,
    val initialZoom: Int = 16,
    val startPosition: MapStartPosition = MapStartPosition.CITY_CENTER,
    val hideAttractionsButton: Boolean = false,
    val hidePinButton: Boolean = false,
    val hidePremiumButton: Boolean = false,
    val hideVehicleArrow: Boolean = false,
    val keepScreenOn: Boolean = false,
    val showServiceStops: Boolean = true,
    val hapticsEnabled: Boolean = true,
    val autoNewsNotifications: Boolean = false,
    val newsCheckFrequency: NewsCheckFrequency = NewsCheckFrequency.TWO_HOURS,
    val lastLocalDataUpdate: Long = 0L,
    val lastServerDataUpdate: Long = 0L
) {
    val isEnglish: Boolean
        get() = language == AppLanguage.EN
}
