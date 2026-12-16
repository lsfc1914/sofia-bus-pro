package com.sofiabuspro.nativeapp.ui

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.sofiabuspro.nativeapp.data.AppSettings
import com.sofiabuspro.nativeapp.data.AppLanguage
import com.sofiabuspro.nativeapp.data.SettingsRepository
import com.sofiabuspro.nativeapp.data.TransitRepository
import com.sofiabuspro.nativeapp.data.TransitUiState
import dagger.hilt.android.lifecycle.HiltViewModel
import javax.inject.Inject
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

@HiltViewModel
class TransitViewModel @Inject constructor(
    private val settingsRepository: SettingsRepository,
    repository: TransitRepository
) : ViewModel() {
    private val _uiState = MutableStateFlow(TransitUiState())
    val uiState = _uiState.asStateFlow()

    private val _settings = MutableStateFlow(AppSettings())
    val settings = _settings.asStateFlow()

    init {
        viewModelScope.launch {
            repository.observeVehicles().collect { vehicles ->
                _uiState.update { it.copy(vehicles = vehicles) }
            }
        }
        viewModelScope.launch {
            settingsRepository.settings.collect { settings ->
                _settings.value = settings
            }
        }
    }

    fun selectVehicle(vehicleId: String?) {
        _uiState.update { it.copy(selectedVehicleId = vehicleId) }
    }

    fun setSelectedLines(lines: Set<String>) {
        _uiState.update { it.copy(selectedLines = lines, selectedVehicleId = null) }
    }

    fun toggleFavorite(vehicleId: String) {
        _uiState.update { state ->
            val favorites = state.favoriteVehicleIds.toMutableSet()
            if (!favorites.add(vehicleId)) favorites.remove(vehicleId)
            state.copy(favoriteVehicleIds = favorites)
        }
    }

    fun updateSettings(transform: (AppSettings) -> AppSettings) {
        viewModelScope.launch {
            settingsRepository.edit(transform)
        }
    }

    fun toggleLanguage() {
        updateSettings { settings ->
            settings.copy(
                language = if (settings.language == AppLanguage.BG) AppLanguage.EN else AppLanguage.BG
            )
        }
    }
}
