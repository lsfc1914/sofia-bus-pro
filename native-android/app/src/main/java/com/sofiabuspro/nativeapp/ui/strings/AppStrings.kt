package com.sofiabuspro.nativeapp.ui.strings

import com.sofiabuspro.nativeapp.data.AppLanguage

interface AppStrings {
    val isEnglish: Boolean
    val appTitle: String
    val demoSubtitle: String
    val settings: String
    val feedback: String
    val howAreWeDoing: String
    val transportData: String
    val refreshStopsAndRoutes: String
    val lastLocalUpdate: String
    val lastServerUpdate: String
    val localDataStale: String
    val serverDataNewer: String
    val never: String
    val language: String
    val newsAndAlerts: String
    val viewNewsAndAlerts: String
    val autoNewsNotifications: String
    val autoNewsNotificationsHint: String
    val premium: String
    val checkFrequency: String
    val mapAppearance: String
    val baseMap: String
    val mapStyle: String
    val darkMode: String
    val keepFiltersOnRestart: String
    val initialZoom: String
    val hideButtons: String
    val hideAttractions: String
    val hidePin: String
    val hidePremiumButton: String
    val hideVehicleArrow: String
    val mapStart: String
    val keepScreenOn: String
    val showServiceStops: String
    val haptics: String
    val version: String
    val timetable: String
    val holiday: String
    val stop: String
    val back: String
    val noDepartures: String
    val hour: String
    val minutes: String
    val premiumFeature: String
    val comingSoon: String
    val shareApp: String
    val favorites: String
    val savedPlaces: String
    val attractions: String
    val compass: String
    val scheduleComingSoon: String
    val followIsPremium: String
    val reportComingSoon: String
    val mockRefresh: String
}

private val Bg = object : AppStrings {
    override val isEnglish = false
    override val appTitle = "Sofia Bus Pro"
    override val demoSubtitle = "ДЕМО · обновяване на 4 сек."
    override val settings = "Настройки"
    override val feedback = "Обратна връзка"
    override val howAreWeDoing = "Как се справяме?"
    override val transportData = "Транспортни данни"
    override val refreshStopsAndRoutes = "Обнови данни за спирки и маршрути"
    override val lastLocalUpdate = "Последно обновяване на устройството"
    override val lastServerUpdate = "Последно обновяване на сървъра"
    override val localDataStale = "Локалните данни са стари – обновете"
    override val serverDataNewer = "Налични са по-нови данни на сървъра"
    override val never = "никога"
    override val language = "Език"
    override val newsAndAlerts = "Новини и известия"
    override val viewNewsAndAlerts = "Виж Новини и Известия"
    override val autoNewsNotifications = "Автоматични известия за новини"
    override val autoNewsNotificationsHint = "Известия за новини и промени по любимите линии"
    override val premium = "ПРЕМИУМ"
    override val checkFrequency = "Честота на проверка"
    override val mapAppearance = "Вид на картата"
    override val baseMap = "Основна карта"
    override val mapStyle = "Стил на картата"
    override val darkMode = "Тъмен режим"
    override val keepFiltersOnRestart = "Запазване на филтрите след рестарт"
    override val initialZoom = "Начален zoom"
    override val hideButtons = "Скриване на бутони от началния екран"
    override val hideAttractions = "Забележителности"
    override val hidePin = "Щипка (запазени места)"
    override val hidePremiumButton = "Корона (премиум)"
    override val hideVehicleArrow = "Стрелка към превозното средство"
    override val mapStart = "Начална позиция на картата"
    override val keepScreenOn = "Дръж екрана включен"
    override val showServiceStops = "Показвай временни/служебни спирки"
    override val haptics = "Хаптична обратна връзка"
    override val version = "Версия"
    override val timetable = "Разписание"
    override val holiday = "Празник"
    override val stop = "Спирка"
    override val back = "Назад"
    override val noDepartures = "Няма тръгвания за този ден"
    override val hour = "Час"
    override val minutes = "Минути"
    override val premiumFeature = "Това е премиум функция"
    override val comingSoon = "Този раздел предстои"
    override val shareApp = "Сподели Sofia Bus Pro"
    override val favorites = "Любими"
    override val savedPlaces = "Запазени места"
    override val attractions = "Музеи и забележителности"
    override val compass = "Компас / моята локация"
    override val scheduleComingSoon = "Разписанията предстоят"
    override val followIsPremium = "Следенето е премиум функция"
    override val reportComingSoon = "Формата за сигнал предстои"
    override val mockRefresh = "Демо данните се обновяват автоматично"
}

private val En = object : AppStrings {
    override val isEnglish = true
    override val appTitle = "Sofia Bus Pro"
    override val demoSubtitle = "DEMO · updates every 4 sec"
    override val settings = "Settings"
    override val feedback = "Feedback"
    override val howAreWeDoing = "How are we doing?"
    override val transportData = "Transport data"
    override val refreshStopsAndRoutes = "Refresh stops and routes data"
    override val lastLocalUpdate = "Last device update"
    override val lastServerUpdate = "Last server update"
    override val localDataStale = "Local data is stale – refresh it"
    override val serverDataNewer = "Newer data is available on the server"
    override val never = "never"
    override val language = "Language"
    override val newsAndAlerts = "News and alerts"
    override val viewNewsAndAlerts = "View News and Alerts"
    override val autoNewsNotifications = "Automatic news notifications"
    override val autoNewsNotificationsHint = "Alerts about news and changes to favorite lines"
    override val premium = "PREMIUM"
    override val checkFrequency = "Check frequency"
    override val mapAppearance = "Map appearance"
    override val baseMap = "Base map"
    override val mapStyle = "Map style"
    override val darkMode = "Dark mode"
    override val keepFiltersOnRestart = "Keep filters after restart"
    override val initialZoom = "Initial zoom"
    override val hideButtons = "Hide buttons from the main screen"
    override val hideAttractions = "Attractions"
    override val hidePin = "Pin (saved places)"
    override val hidePremiumButton = "Crown (premium)"
    override val hideVehicleArrow = "Vehicle direction arrow"
    override val mapStart = "Map start position"
    override val keepScreenOn = "Keep screen on"
    override val showServiceStops = "Show temporary/service stops"
    override val haptics = "Haptic feedback"
    override val version = "Version"
    override val timetable = "Timetable"
    override val holiday = "Holiday"
    override val stop = "Stop"
    override val back = "Back"
    override val noDepartures = "No departures for this day"
    override val hour = "Hour"
    override val minutes = "Minutes"
    override val premiumFeature = "This is a premium feature"
    override val comingSoon = "This section is coming soon"
    override val shareApp = "Share Sofia Bus Pro"
    override val favorites = "Favorites"
    override val savedPlaces = "Saved places"
    override val attractions = "Museums and attractions"
    override val compass = "Compass / my location"
    override val scheduleComingSoon = "Timetables are coming soon"
    override val followIsPremium = "Vehicle following is a premium feature"
    override val reportComingSoon = "Report form is coming soon"
    override val mockRefresh = "Demo data refreshes automatically"
}

fun appStrings(language: AppLanguage): AppStrings = when (language) {
    AppLanguage.BG -> Bg
    AppLanguage.EN -> En
}
