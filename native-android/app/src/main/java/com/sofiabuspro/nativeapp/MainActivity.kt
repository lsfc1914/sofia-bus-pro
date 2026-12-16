package com.sofiabuspro.nativeapp

import android.os.Bundle
import android.view.WindowManager
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.ui.graphics.Color
import androidx.hilt.navigation.compose.hiltViewModel
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import com.sofiabuspro.nativeapp.ui.SofiaTransitApp
import com.sofiabuspro.nativeapp.ui.TransitViewModel
import com.sofiabuspro.nativeapp.ui.strings.appStrings
import dagger.hilt.android.AndroidEntryPoint

private val SofiaDarkColors = darkColorScheme(
    primary = Color(0xFF8FDB6A),
    onPrimary = Color(0xFF10200A),
    secondary = Color(0xFF8FDB6A),
    background = Color(0xFF101410),
    surface = Color(0xFF1A201A),
    surfaceVariant = Color(0xFF293129),
    onSurface = Color(0xFFE7EDE5),
    onSurfaceVariant = Color(0xFFB7C2B3),
    error = Color(0xFFFF6B6B)
)

@AndroidEntryPoint
class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val appVersion = try {
            packageManager.getPackageInfo(packageName, 0).versionName ?: "0.2.0"
        } catch (exception: Exception) {
            "0.2.0"
        }
        setContent {
            MaterialTheme(colorScheme = SofiaDarkColors) {
                val viewModel: TransitViewModel = hiltViewModel()
                val state by viewModel.uiState.collectAsStateWithLifecycle()
                val settings by viewModel.settings.collectAsStateWithLifecycle()
                val keepScreenOn = settings.keepScreenOn
                LaunchedEffect(keepScreenOn) {
                    if (keepScreenOn) {
                        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    } else {
                        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
                    }
                }
                SofiaTransitApp(
                    state = state,
                    settings = settings,
                    strings = appStrings(settings.language),
                    onSelectVehicle = viewModel::selectVehicle,
                    onSetSelectedLines = viewModel::setSelectedLines,
                    onToggleFavorite = viewModel::toggleFavorite,
                    onToggleLanguage = viewModel::toggleLanguage,
                    onUpdateSettings = viewModel::updateSettings,
                    appVersion = appVersion
                )
            }
        }
    }
}
