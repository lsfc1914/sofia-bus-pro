package com.sofiabuspro.nativeapp.data

import android.content.Context
import androidx.datastore.preferences.core.booleanPreferencesKey
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.intPreferencesKey
import androidx.datastore.preferences.core.longPreferencesKey
import androidx.datastore.preferences.core.stringPreferencesKey
import androidx.datastore.preferences.preferencesDataStore
import dagger.hilt.android.qualifiers.ApplicationContext
import javax.inject.Inject
import javax.inject.Singleton
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map

private val Context.settingsDataStore by preferencesDataStore(name = "sofia_bus_settings")

@Singleton
class SettingsRepository @Inject constructor(
    @ApplicationContext private val context: Context
) {
    private object Keys {
        val language = stringPreferencesKey("language")
        val mapStyle = stringPreferencesKey("map_style")
        val darkMode = booleanPreferencesKey("dark_mode")
        val keepFiltersOnRestart = booleanPreferencesKey("keep_filters_on_restart")
        val initialZoom = intPreferencesKey("initial_zoom")
        val startPosition = stringPreferencesKey("start_position")
        val hideAttractionsButton = booleanPreferencesKey("hide_attractions_button")
        val hidePinButton = booleanPreferencesKey("hide_pin_button")
        val hidePremiumButton = booleanPreferencesKey("hide_premium_button")
        val hideVehicleArrow = booleanPreferencesKey("hide_vehicle_arrow")
        val keepScreenOn = booleanPreferencesKey("keep_screen_on")
        val showServiceStops = booleanPreferencesKey("show_service_stops")
        val hapticsEnabled = booleanPreferencesKey("haptics_enabled")
        val autoNewsNotifications = booleanPreferencesKey("auto_news_notifications")
        val newsCheckFrequency = stringPreferencesKey("news_check_frequency")
        val lastLocalDataUpdate = longPreferencesKey("last_local_data_update")
        val lastServerDataUpdate = longPreferencesKey("last_server_data_update")
    }

    val settings: Flow<AppSettings> = context.settingsDataStore.data.map { prefs ->
        AppSettings(
            language = prefs[Keys.language]?.let { code ->
                AppLanguage.entries.firstOrNull { it.code == code }
            } ?: AppLanguage.BG,
            mapStyle = MapStyleId.fromId(prefs[Keys.mapStyle] ?: MapStyleId.DARK.id),
            darkMode = prefs[Keys.darkMode] ?: true,
            keepFiltersOnRestart = prefs[Keys.keepFiltersOnRestart] ?: false,
            initialZoom = prefs[Keys.initialZoom] ?: 16,
            startPosition = prefs[Keys.startPosition]?.let { value ->
                MapStartPosition.entries.firstOrNull { it.name == value }
            } ?: MapStartPosition.CITY_CENTER,
            hideAttractionsButton = prefs[Keys.hideAttractionsButton] ?: false,
            hidePinButton = prefs[Keys.hidePinButton] ?: false,
            hidePremiumButton = prefs[Keys.hidePremiumButton] ?: false,
            hideVehicleArrow = prefs[Keys.hideVehicleArrow] ?: false,
            keepScreenOn = prefs[Keys.keepScreenOn] ?: false,
            showServiceStops = prefs[Keys.showServiceStops] ?: true,
            hapticsEnabled = prefs[Keys.hapticsEnabled] ?: true,
            autoNewsNotifications = prefs[Keys.autoNewsNotifications] ?: false,
            newsCheckFrequency = prefs[Keys.newsCheckFrequency]?.let { value ->
                NewsCheckFrequency.entries.firstOrNull { it.name == value }
            } ?: NewsCheckFrequency.TWO_HOURS,
            lastLocalDataUpdate = prefs[Keys.lastLocalDataUpdate] ?: 0L,
            lastServerDataUpdate = prefs[Keys.lastServerDataUpdate] ?: 0L
        )
    }

    suspend fun edit(transform: (AppSettings) -> AppSettings) {
        context.settingsDataStore.edit { prefs ->
            val current = AppSettings(
                language = prefs[Keys.language]?.let { code ->
                    AppLanguage.entries.firstOrNull { it.code == code }
                } ?: AppLanguage.BG,
                mapStyle = MapStyleId.fromId(prefs[Keys.mapStyle] ?: MapStyleId.DARK.id),
                darkMode = prefs[Keys.darkMode] ?: true,
                keepFiltersOnRestart = prefs[Keys.keepFiltersOnRestart] ?: false,
                initialZoom = prefs[Keys.initialZoom] ?: 16,
                startPosition = prefs[Keys.startPosition]?.let { value ->
                    MapStartPosition.entries.firstOrNull { it.name == value }
                } ?: MapStartPosition.CITY_CENTER,
                hideAttractionsButton = prefs[Keys.hideAttractionsButton] ?: false,
                hidePinButton = prefs[Keys.hidePinButton] ?: false,
                hidePremiumButton = prefs[Keys.hidePremiumButton] ?: false,
                hideVehicleArrow = prefs[Keys.hideVehicleArrow] ?: false,
                keepScreenOn = prefs[Keys.keepScreenOn] ?: false,
                showServiceStops = prefs[Keys.showServiceStops] ?: true,
                hapticsEnabled = prefs[Keys.hapticsEnabled] ?: true,
                autoNewsNotifications = prefs[Keys.autoNewsNotifications] ?: false,
                newsCheckFrequency = prefs[Keys.newsCheckFrequency]?.let { value ->
                    NewsCheckFrequency.entries.firstOrNull { it.name == value }
                } ?: NewsCheckFrequency.TWO_HOURS,
                lastLocalDataUpdate = prefs[Keys.lastLocalDataUpdate] ?: 0L,
                lastServerDataUpdate = prefs[Keys.lastServerDataUpdate] ?: 0L
            )
            val updated = transform(current)
            prefs[Keys.language] = updated.language.code
            prefs[Keys.mapStyle] = updated.mapStyle.id
            prefs[Keys.darkMode] = updated.darkMode
            prefs[Keys.keepFiltersOnRestart] = updated.keepFiltersOnRestart
            prefs[Keys.initialZoom] = updated.initialZoom
            prefs[Keys.startPosition] = updated.startPosition.name
            prefs[Keys.hideAttractionsButton] = updated.hideAttractionsButton
            prefs[Keys.hidePinButton] = updated.hidePinButton
            prefs[Keys.hidePremiumButton] = updated.hidePremiumButton
            prefs[Keys.hideVehicleArrow] = updated.hideVehicleArrow
            prefs[Keys.keepScreenOn] = updated.keepScreenOn
            prefs[Keys.showServiceStops] = updated.showServiceStops
            prefs[Keys.hapticsEnabled] = updated.hapticsEnabled
            prefs[Keys.autoNewsNotifications] = updated.autoNewsNotifications
            prefs[Keys.newsCheckFrequency] = updated.newsCheckFrequency.name
            prefs[Keys.lastLocalDataUpdate] = updated.lastLocalDataUpdate
            prefs[Keys.lastServerDataUpdate] = updated.lastServerDataUpdate
        }
    }
}
