package com.sofiabuspro.nativeapp

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.compose.runtime.getValue
import androidx.hilt.navigation.compose.hiltViewModel
import com.sofiabuspro.nativeapp.ui.SofiaTransitApp
import com.sofiabuspro.nativeapp.ui.TransitViewModel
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
        setContent {
            MaterialTheme(colorScheme = SofiaDarkColors) {
                val viewModel: TransitViewModel = hiltViewModel()
                val state by viewModel.uiState.collectAsStateWithLifecycle()
                SofiaTransitApp(
                    state = state,
                    onSelectVehicle = viewModel::selectVehicle,
                    onSetSelectedLines = viewModel::setSelectedLines,
                    onToggleFavorite = viewModel::toggleFavorite
                )
            }
        }
    }
}
