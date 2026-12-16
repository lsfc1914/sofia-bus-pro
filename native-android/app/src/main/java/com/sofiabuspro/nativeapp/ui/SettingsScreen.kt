package com.sofiabuspro.nativeapp.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.ArrowBack
import androidx.compose.material.icons.filled.Chat
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ExposedDropdownMenuBox
import androidx.compose.material3.ExposedDropdownMenuDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Slider
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.sofiabuspro.nativeapp.data.AppSettings
import com.sofiabuspro.nativeapp.data.AppLanguage
import com.sofiabuspro.nativeapp.data.MapStartPosition
import com.sofiabuspro.nativeapp.data.MapStyleId
import com.sofiabuspro.nativeapp.data.NewsCheckFrequency
import com.sofiabuspro.nativeapp.ui.strings.AppStrings
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

private val Accent = Color(0xFF8FDB6A)
private val AccentDeep = Color(0xFF2F7A2B)
private val DarkSurface = Color(0xFF1A201A)
private val Muted = Color(0xFFB7C2B3)
private val Warning = Color(0xFFE8A13C)

private const val STALE_DATA_THRESHOLD_MS = 7L * 24 * 60 * 60 * 1000

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SettingsScreen(
    settings: AppSettings,
    appVersion: String,
    strings: AppStrings,
    onBack: () -> Unit,
    onUpdate: ((AppSettings) -> AppSettings) -> Unit,
    onMessage: (String) -> Unit
) {
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .verticalScroll(rememberScrollState())
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .background(AccentDeep)
                .padding(horizontal = 6.dp, vertical = 10.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            IconButton(onClick = onBack) {
                Icon(
                    Icons.AutoMirrored.Filled.ArrowBack,
                    contentDescription = strings.back,
                    tint = Color(0xFF10200A)
                )
            }
            Text(
                strings.settings,
                color = Color.White,
                style = MaterialTheme.typography.titleLarge,
                fontWeight = FontWeight.Bold
            )
        }

        Column(
            modifier = Modifier.padding(horizontal = 16.dp),
            verticalArrangement = Arrangement.spacedBy(14.dp)
        ) {
            Spacer(Modifier.height(4.dp))

            SettingsCard(title = strings.feedback) {
                Button(
                    onClick = { onMessage(strings.howAreWeDoing) },
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Icon(Icons.Default.Chat, contentDescription = null, modifier = Modifier.size(18.dp))
                    Spacer(Modifier.width(8.dp))
                    Text(strings.howAreWeDoing)
                }
            }

            SettingsCard(title = strings.transportData) {
                Button(
                    onClick = {
                        val now = System.currentTimeMillis()
                        onUpdate { it.copy(lastLocalDataUpdate = now, lastServerDataUpdate = now) }
                    },
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text(strings.refreshStopsAndRoutes)
                }
                DataRow(
                    label = strings.lastLocalUpdate,
                    value = formatTimestamp(settings.lastLocalDataUpdate, strings.never)
                )
                DataRow(
                    label = strings.lastServerUpdate,
                    value = formatTimestamp(settings.lastServerDataUpdate, strings.never)
                )
                if (settings.lastLocalDataUpdate in 1 until settings.lastServerDataUpdate) {
                    WarningRow(strings.serverDataNewer)
                }
                if (settings.lastLocalDataUpdate > 0 &&
                    System.currentTimeMillis() - settings.lastLocalDataUpdate > STALE_DATA_THRESHOLD_MS
                ) {
                    WarningRow(strings.localDataStale)
                }
                if (settings.lastLocalDataUpdate == 0L) {
                    WarningRow(strings.localDataStale)
                }
            }

            SettingsCard(title = strings.language) {
                Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                    AppLanguage.entries.forEach { language ->
                        val selected = settings.language == language
                        Surface(
                            onClick = { onUpdate { it.copy(language = language) } },
                            shape = RoundedCornerShape(12.dp),
                            color = if (selected) Accent else DarkSurface,
                            contentColor = if (selected) Color(0xFF10200A) else Muted,
                            border = androidx.compose.foundation.BorderStroke(1.dp, Accent.copy(alpha = 0.6f))
                        ) {
                            Text(
                                language.label,
                                modifier = Modifier.padding(horizontal = 22.dp, vertical = 10.dp),
                                fontWeight = FontWeight.Bold
                            )
                        }
                    }
                }
            }

            SettingsCard(title = strings.newsAndAlerts) {
                OutlinedButton(
                    onClick = { onMessage(strings.newsAndAlerts) },
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text(strings.viewNewsAndAlerts)
                }
                SettingSwitchRow(
                    label = "${strings.autoNewsNotifications} · ${strings.premium}",
                    checked = settings.autoNewsNotifications,
                    onChange = { value ->
                        if (value) {
                            onMessage(strings.premiumFeature)
                        } else {
                            onUpdate { it.copy(autoNewsNotifications = false) }
                        }
                    }
                )
                Text(
                    strings.autoNewsNotificationsHint,
                    style = MaterialTheme.typography.bodySmall,
                    color = Muted
                )
                DropdownSetting(
                    label = strings.checkFrequency,
                    value = frequencyLabel(settings.newsCheckFrequency, strings),
                    options = NewsCheckFrequency.entries.map { frequencyLabel(it, strings) },
                    onSelect = { index ->
                        onUpdate { it.copy(newsCheckFrequency = NewsCheckFrequency.entries[index]) }
                    }
                )
            }

            SettingsCard(title = strings.mapAppearance) {
                DropdownSetting(
                    label = strings.mapStyle,
                    value = styleLabel(settings.mapStyle, strings),
                    options = MapStyleId.entries.map { styleLabel(it, strings) },
                    onSelect = { index ->
                        onUpdate { it.copy(mapStyle = MapStyleId.entries[index]) }
                    }
                )
                SettingSwitchRow(
                    label = strings.darkMode,
                    checked = settings.darkMode,
                    onChange = { value -> onUpdate { it.copy(darkMode = value) } }
                )
                SettingSwitchRow(
                    label = strings.keepFiltersOnRestart,
                    checked = settings.keepFiltersOnRestart,
                    onChange = { value -> onUpdate { it.copy(keepFiltersOnRestart = value) } }
                )
                Column {
                    Text(
                        "${strings.initialZoom}: ${settings.initialZoom}",
                        fontWeight = FontWeight.SemiBold
                    )
                    var zoomValue by remember(settings.initialZoom) {
                        mutableStateOf(settings.initialZoom.toFloat())
                    }
                    Slider(
                        value = zoomValue,
                        onValueChange = { value -> zoomValue = value },
                        onValueChangeFinished = {
                            onUpdate { it.copy(initialZoom = zoomValue.toInt()) }
                        },
                        valueRange = 12f..18f,
                        steps = 5
                    )
                }
            }

            SettingsCard(title = strings.hideButtons) {
                SettingSwitchRow(
                    label = strings.hideAttractions,
                    checked = settings.hideAttractionsButton,
                    onChange = { value -> onUpdate { it.copy(hideAttractionsButton = value) } }
                )
                SettingSwitchRow(
                    label = strings.hidePin,
                    checked = settings.hidePinButton,
                    onChange = { value -> onUpdate { it.copy(hidePinButton = value) } }
                )
                SettingSwitchRow(
                    label = strings.hidePremiumButton,
                    checked = settings.hidePremiumButton,
                    onChange = { value -> onUpdate { it.copy(hidePremiumButton = value) } }
                )
                SettingSwitchRow(
                    label = strings.hideVehicleArrow,
                    checked = settings.hideVehicleArrow,
                    onChange = { value -> onUpdate { it.copy(hideVehicleArrow = value) } }
                )
            }

            SettingsCard(title = strings.mapStart) {
                DropdownSetting(
                    label = strings.mapStart,
                    value = positionLabel(settings.startPosition, strings),
                    options = MapStartPosition.entries.map { positionLabel(it, strings) },
                    onSelect = { index ->
                        onUpdate { it.copy(startPosition = MapStartPosition.entries[index]) }
                    }
                )
            }

            SettingsCard(title = strings.settings) {
                SettingSwitchRow(
                    label = strings.keepScreenOn,
                    checked = settings.keepScreenOn,
                    onChange = { value -> onUpdate { it.copy(keepScreenOn = value) } }
                )
                SettingSwitchRow(
                    label = strings.showServiceStops,
                    checked = settings.showServiceStops,
                    onChange = { value -> onUpdate { it.copy(showServiceStops = value) } }
                )
                SettingSwitchRow(
                    label = strings.haptics,
                    checked = settings.hapticsEnabled,
                    onChange = { value -> onUpdate { it.copy(hapticsEnabled = value) } }
                )
            }

            Text(
                "${strings.version} $appVersion",
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(vertical = 14.dp),
                color = Muted,
                style = MaterialTheme.typography.labelMedium,
                textAlign = androidx.compose.ui.text.style.TextAlign.Center
            )
        }
    }
}

private fun formatTimestamp(timestamp: Long, never: String): String {
    if (timestamp <= 0L) return never
    val format = SimpleDateFormat("dd.MM.yyyy HH:mm", Locale.getDefault())
    return format.format(Date(timestamp))
}

private fun frequencyLabel(frequency: NewsCheckFrequency, strings: AppStrings): String =
    if (strings.isEnglish) frequency.labelEn else frequency.labelBg

private fun styleLabel(style: MapStyleId, strings: AppStrings): String =
    if (strings.isEnglish) style.labelEn else style.labelBg

private fun positionLabel(position: MapStartPosition, strings: AppStrings): String =
    if (strings.isEnglish) position.labelEn else position.labelBg

@Composable
private fun SettingsCard(title: String, content: @Composable androidx.compose.foundation.layout.ColumnScope.() -> Unit) {
    Card(colors = CardDefaults.cardColors(containerColor = DarkSurface)) {
        Column(
            modifier = Modifier.padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(12.dp)
        ) {
            Text(title, fontWeight = FontWeight.Bold, color = Accent)
            content()
        }
    }
}

@Composable
private fun DataRow(label: String, value: String) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(label, modifier = Modifier.weight(1f), style = MaterialTheme.typography.bodyMedium)
        Text(value, style = MaterialTheme.typography.bodyMedium, color = Muted)
    }
}

@Composable
private fun WarningRow(message: String) {
    Text(
        message,
        color = Warning,
        style = MaterialTheme.typography.bodySmall,
        fontWeight = FontWeight.SemiBold
    )
}

@Composable
private fun SettingSwitchRow(
    label: String,
    checked: Boolean,
    onChange: (Boolean) -> Unit
) {
    Row(
        modifier = Modifier.fillMaxWidth(),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(label, modifier = Modifier.weight(1f))
        Switch(checked = checked, onCheckedChange = onChange)
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun DropdownSetting(
    label: String,
    value: String,
    options: List<String>,
    onSelect: (Int) -> Unit
) {
    var expanded by remember { mutableStateOf(false) }
    ExposedDropdownMenuBox(
        expanded = expanded,
        onExpandedChange = { expanded = it }
    ) {
        OutlinedTextField(
            value = value,
            onValueChange = {},
            readOnly = true,
            label = { Text(label) },
            trailingIcon = { ExposedDropdownMenuDefaults.TrailingIcon(expanded = expanded) },
            modifier = Modifier
                .fillMaxWidth()
                .menuAnchor()
        )
        ExposedDropdownMenu(
            expanded = expanded,
            onDismissRequest = { expanded = false }
        ) {
            options.forEachIndexed { index, option ->
                DropdownMenuItem(
                    text = { Text(option) },
                    onClick = {
                        onSelect(index)
                        expanded = false
                    }
                )
            }
        }
    }
}
