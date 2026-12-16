package com.sofiabuspro.nativeapp.ui

import android.content.Intent
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.WindowInsets
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBars
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.DirectionsBus
import androidx.compose.material.icons.filled.FilterAlt
import androidx.compose.material.icons.filled.MyLocation
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material.icons.filled.Place
import androidx.compose.material.icons.filled.PushPin
import androidx.compose.material.icons.filled.ReportProblem
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.Route
import androidx.compose.material.icons.filled.Schedule
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.filled.Share
import androidx.compose.material.icons.filled.Star
import androidx.compose.material.icons.filled.WorkspacePremium
import androidx.compose.material3.AssistChip
import androidx.compose.material3.Button
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.ModalBottomSheet
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Scaffold
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import androidx.compose.material3.Surface
import androidx.compose.material3.Tab
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.material3.rememberModalBottomSheetState
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.hapticfeedback.HapticFeedbackType
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalHapticFeedback
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.sofiabuspro.nativeapp.data.AppSettings
import com.sofiabuspro.nativeapp.data.TransitLine
import com.sofiabuspro.nativeapp.data.TransitType
import com.sofiabuspro.nativeapp.data.TransitUiState
import com.sofiabuspro.nativeapp.data.TransitVehicle
import com.sofiabuspro.nativeapp.data.sampleLines
import com.sofiabuspro.nativeapp.data.sampleStops
import com.sofiabuspro.nativeapp.ui.strings.AppStrings
import kotlinx.coroutines.launch

private val Accent = Color(0xFF8FDB6A)
private val MapPill = Color(0xFF3D87E8)
private val DarkSurface = Color(0xFF1A201A)
private val Muted = Color(0xFFB7C2B3)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SofiaTransitApp(
    state: TransitUiState,
    settings: AppSettings,
    strings: AppStrings,
    onSelectVehicle: (String?) -> Unit,
    onSetSelectedLines: (Set<String>) -> Unit,
    onToggleFavorite: (String) -> Unit,
    onToggleLanguage: () -> Unit,
    onUpdateSettings: ((AppSettings) -> AppSettings) -> Unit,
    appVersion: String
) {
    var showFilters by rememberSaveable { mutableStateOf(false) }
    var showSettings by rememberSaveable { mutableStateOf(false) }
    var scheduleVehicle by remember { mutableStateOf<TransitVehicle?>(null) }
    var selectedTab by rememberSaveable { mutableIntStateOf(0) }
    var centerMapRequest by rememberSaveable { mutableIntStateOf(0) }
    val snackbarHostState = remember { SnackbarHostState() }
    val scope = rememberCoroutineScope()
    val context = LocalContext.current
    val haptics = LocalHapticFeedback.current
    val english = settings.isEnglish
    fun tap() {
        if (settings.hapticsEnabled) {
            haptics.performHapticFeedback(HapticFeedbackType.TextHandleMove)
        }
    }

    if (showSettings) {
        Scaffold(
            containerColor = Color(0xFF101410),
            snackbarHost = { SnackbarHost(snackbarHostState) }
        ) { padding ->
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(padding)
            ) {
                SettingsScreen(
                    settings = settings,
                    appVersion = appVersion,
                    strings = strings,
                    onBack = {
                        showSettings = false
                        selectedTab = 0
                    },
                    onUpdate = onUpdateSettings,
                    onMessage = { message -> scope.launch { snackbarHostState.showSnackbar(message) } }
                )
            }
        }
        return
    }

    Scaffold(
        containerColor = Color(0xFF101410),
        snackbarHost = { SnackbarHost(snackbarHostState) },
        bottomBar = {
            TransitBottomBar(
                selectedTab = selectedTab,
                english = english,
                onSelect = { index ->
                    tap()
                    selectedTab = index
                    when (index) {
                        0 -> Unit
                        1 -> {
                            onSelectVehicle(null)
                            showFilters = true
                        }
                        4 -> showSettings = true
                        else -> scope.launch {
                            snackbarHostState.showSnackbar(strings.comingSoon)
                        }
                    }
                }
            )
        }
    ) { padding ->
        Box(
            modifier = Modifier
                .fillMaxSize()
                .padding(padding)
        ) {
            TransitMap(
                vehicles = state.visibleVehicles,
                centerRequest = centerMapRequest,
                mapStyle = settings.mapStyle,
                initialZoom = settings.initialZoom,
                startPosition = settings.startPosition,
                showVehicleArrow = !settings.hideVehicleArrow,
                modifier = Modifier.fillMaxSize(),
                onVehicleClick = { id ->
                    showFilters = false
                    onSelectVehicle(id)
                }
            )

            Column(
                modifier = Modifier
                    .align(Alignment.TopCenter)
                    .fillMaxWidth()
                    .padding(horizontal = 14.dp, vertical = 12.dp),
                verticalArrangement = Arrangement.spacedBy(10.dp)
            ) {
                MapHeader(
                    strings = strings,
                    onToggleLanguage = onToggleLanguage
                )
                if (state.selectedLines.isNotEmpty()) {
                    val activeLines = sampleLines.filter { it.key in state.selectedLines }
                    Surface(
                        color = MapPill,
                        shape = RoundedCornerShape(24.dp),
                        modifier = Modifier
                            .align(Alignment.Start)
                            .clickable { onSetSelectedLines(emptySet()) }
                    ) {
                        Row(
                            modifier = Modifier.padding(horizontal = 14.dp, vertical = 9.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Text(
                                "${if (english) "Lines" else "Линии"}: ${activeLines.joinToString { "${it.type.emoji} ${it.number}" }}",
                                color = Color.White,
                                style = MaterialTheme.typography.labelLarge
                            )
                            Spacer(Modifier.width(10.dp))
                            Text("×", color = Color.White, fontWeight = FontWeight.Bold)
                        }
                    }
                }
            }

            Column(
                modifier = Modifier
                    .align(Alignment.CenterEnd)
                    .padding(end = 14.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                if (!settings.hidePremiumButton) {
                    MapActionButton(
                        icon = Icons.Default.WorkspacePremium,
                        description = strings.premium,
                        onClick = {
                            tap()
                            scope.launch { snackbarHostState.showSnackbar(strings.premiumFeature) }
                        }
                    )
                }
                MapActionButton(
                    icon = Icons.Default.Share,
                    description = strings.shareApp,
                    onClick = {
                        tap()
                        context.startActivity(
                            Intent.createChooser(
                                Intent(Intent.ACTION_SEND)
                                    .setType("text/plain")
                                    .putExtra(Intent.EXTRA_TEXT, strings.shareApp),
                                null
                            )
                        )
                    }
                )
                MapActionButton(
                    icon = Icons.Default.MyLocation,
                    description = strings.compass,
                    onClick = {
                        tap()
                        centerMapRequest++
                    }
                )
                if (!settings.hideAttractionsButton) {
                    MapActionButton(
                        icon = Icons.Default.Place,
                        description = strings.attractions,
                        onClick = {
                            tap()
                            scope.launch { snackbarHostState.showSnackbar(strings.comingSoon) }
                        }
                    )
                }
                if (!settings.hidePinButton) {
                    MapActionButton(
                        icon = Icons.Default.PushPin,
                        description = strings.savedPlaces,
                        onClick = {
                            tap()
                            scope.launch { snackbarHostState.showSnackbar(strings.comingSoon) }
                        }
                    )
                }
                MapActionButton(
                    icon = Icons.Default.Star,
                    description = strings.favorites,
                    onClick = {
                        tap()
                        scope.launch { snackbarHostState.showSnackbar(strings.comingSoon) }
                    }
                )
                MapActionButton(
                    icon = Icons.Default.FilterAlt,
                    description = if (english) "Filter lines" else "Филтрирай линии",
                    onClick = {
                        tap()
                        onSelectVehicle(null)
                        showFilters = true
                    }
                )
            }

            Surface(
                modifier = Modifier
                    .align(Alignment.BottomStart)
                    .padding(10.dp),
                color = Color(0xCC101410),
                shape = RoundedCornerShape(8.dp)
            ) {
                Text(
                    "© OpenStreetMap contributors · © CARTO",
                    modifier = Modifier.padding(horizontal = 8.dp, vertical = 5.dp),
                    color = Color(0xFFCDD7CC),
                    style = MaterialTheme.typography.labelSmall
                )
            }
        }
    }

    if (showFilters) {
        ModalBottomSheet(
            onDismissRequest = { showFilters = false },
            sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
        ) {
            LineFilterSheet(
                selectedLines = state.selectedLines,
                english = english,
                onApply = { lines ->
                    onSetSelectedLines(lines)
                    showFilters = false
                    selectedTab = 0
                }
            )
        }
    }

    state.selectedVehicle?.let { vehicle ->
        ModalBottomSheet(
            onDismissRequest = { onSelectVehicle(null) },
            sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
        ) {
            VehicleDetailsSheet(
                vehicle = vehicle,
                isFavorite = vehicle.id in state.favoriteVehicleIds,
                isFiltered = vehicle.lineKey in state.selectedLines,
                english = english,
                onToggleFavorite = { onToggleFavorite(vehicle.id) },
                onFilter = {
                    val newSelection = if (vehicle.lineKey in state.selectedLines) {
                        state.selectedLines - vehicle.lineKey
                    } else {
                        setOf(vehicle.lineKey)
                    }
                    onSetSelectedLines(newSelection)
                    onSelectVehicle(null)
                },
                onShare = {
                    val shareText = "${vehicle.type.labelBg} ${vehicle.lineNumber} · ${vehicle.destination}"
                    context.startActivity(
                        Intent.createChooser(
                            Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, shareText),
                            if (english) "Share line" else "Споделяне на линия"
                        )
                    )
                },
                onSchedule = {
                    scheduleVehicle = state.selectedVehicle
                    onSelectVehicle(null)
                },
                onMessage = { message ->
                    scope.launch { snackbarHostState.showSnackbar(message) }
                }
            )
        }
    }

    scheduleVehicle?.let { vehicle ->
        ModalBottomSheet(
            onDismissRequest = { scheduleVehicle = null },
            sheetState = rememberModalBottomSheetState(skipPartiallyExpanded = true)
        ) {
            ScheduleScreen(
                vehicle = vehicle,
                strings = strings,
                onBack = { scheduleVehicle = null }
            )
        }
    }
}

@Composable
private fun MapHeader(strings: AppStrings, onToggleLanguage: () -> Unit) {
    Card(
        colors = CardDefaults.cardColors(containerColor = DarkSurface.copy(alpha = 0.96f)),
        shape = RoundedCornerShape(20.dp)
    ) {
        Row(
            modifier = Modifier
                .fillMaxWidth()
                .padding(horizontal = 16.dp, vertical = 12.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Icon(Icons.Default.DirectionsBus, null, tint = Accent, modifier = Modifier.size(28.dp))
            Spacer(Modifier.width(10.dp))
            Column {
                Text(strings.appTitle, fontWeight = FontWeight.Bold)
                Text(
                    strings.demoSubtitle,
                    style = MaterialTheme.typography.labelSmall,
                    color = Accent
                )
            }
            Spacer(Modifier.weight(1f))
            TextButton(onClick = onToggleLanguage) {
                Text(if (strings.isEnglish) "EN" else "БГ", color = Accent)
            }
        }
    }
}

@Composable
private fun MapActionButton(icon: ImageVector, description: String, onClick: () -> Unit) {
    Surface(
        onClick = onClick,
        shape = CircleShape,
        color = DarkSurface.copy(alpha = 0.96f),
        contentColor = Accent,
        shadowElevation = 6.dp
    ) {
        Icon(
            icon,
            contentDescription = description,
            modifier = Modifier.padding(14.dp).size(24.dp)
        )
    }
}

@Composable
private fun TransitBottomBar(
    selectedTab: Int,
    english: Boolean,
    onSelect: (Int) -> Unit
) {
    val labels = if (english) {
        listOf("Stops", "Lines", "Alerts", "Route", "Settings")
    } else {
        listOf("Спирки", "Линии", "Известия", "Маршрут", "Настройки")
    }
    val icons = listOf(
        Icons.Default.Place,
        Icons.Default.DirectionsBus,
        Icons.Default.Notifications,
        Icons.Default.Route,
        Icons.Default.Settings
    )
    NavigationBar(
        containerColor = Color(0xFF151B15),
        windowInsets = WindowInsets.navigationBars
    ) {
        labels.forEachIndexed { index, label ->
            NavigationBarItem(
                selected = selectedTab == index,
                onClick = { onSelect(index) },
                icon = {
                    Box(
                        modifier = Modifier
                            .size(34.dp)
                            .clip(CircleShape)
                            .background(if (selectedTab == index) Accent.copy(alpha = 0.18f) else Color(0xFF263126)),
                        contentAlignment = Alignment.Center
                    ) {
                        Icon(
                            icons[index],
                            contentDescription = label,
                            tint = if (selectedTab == index) Accent else Muted,
                            modifier = Modifier.size(19.dp)
                        )
                    }
                },
                label = { Text(label, maxLines = 1) },
                alwaysShowLabel = true
            )
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun LineFilterSheet(
    selectedLines: Set<String>,
    english: Boolean,
    onApply: (Set<String>) -> Unit
) {
    var draft by remember(selectedLines) { mutableStateOf(selectedLines) }
    var query by rememberSaveable { mutableStateOf("") }
    var activeType by remember { mutableStateOf<TransitType?>(null) }
    var selectedTab by remember { mutableIntStateOf(0) }
    val visibleLines = sampleLines.filter {
        (activeType == null || it.type == activeType) &&
            (query.isBlank() || it.number.contains(query, ignoreCase = true) ||
                it.name.contains(query, ignoreCase = true))
    }

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp)
            .padding(bottom = 26.dp),
        verticalArrangement = Arrangement.spacedBy(12.dp)
    ) {
        Text(
            if (english) "Filter lines" else "Филтрирай линии",
            style = MaterialTheme.typography.headlineSmall,
            fontWeight = FontWeight.Bold
        )
        Row(horizontalArrangement = Arrangement.spacedBy(18.dp)) {
            listOf(if (english) "Filters" else "Филтри", if (english) "My filters · PREMIUM" else "Моите филтри · ПРЕМИУМ")
                .forEachIndexed { index, label ->
                    Tab(
                        selected = selectedTab == index,
                        onClick = { selectedTab = index },
                        text = { Text(label, maxLines = 1) }
                    )
                }
        }
        if (selectedTab == 1) {
            Card(colors = CardDefaults.cardColors(containerColor = DarkSurface)) {
                Text(
                    if (english) "Saved filters are a premium feature." else "Запазените филтри са премиум функция.",
                    modifier = Modifier.padding(18.dp),
                    color = Muted
                )
            }
        } else {
            OutlinedTextField(
                value = query,
                onValueChange = { query = it },
                modifier = Modifier.fillMaxWidth(),
                singleLine = true,
                label = { Text(if (english) "Search lines" else "Търси линии") }
            )
            Row(
                modifier = Modifier.horizontalScroll(rememberScrollState()),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                listOf(null, TransitType.METRO, TransitType.TRAM, TransitType.TROLLEY, TransitType.BUS)
                    .forEach { type ->
                        val label = when (type) {
                            null -> if (english) "All" else "Всички"
                            else -> if (english) type.labelEn else type.labelBg
                        }
                        FilterChip(
                            selected = activeType == type,
                            onClick = { activeType = type },
                            label = { Text(label) }
                        )
                    }
            }

            TransitType.entries.forEach { type ->
                val lines = visibleLines.filter { it.type == type }
                if (lines.isNotEmpty()) {
                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            Text(type.emoji, modifier = Modifier.padding(end = 8.dp))
                            Text(
                                if (english) type.labelEn else type.labelBg,
                                fontWeight = FontWeight.SemiBold
                            )
                            Spacer(Modifier.width(6.dp))
                            Text("(${lines.size})", color = Muted)
                        }
                        lines.chunked(4).forEach { rowLines ->
                            Row(
                                modifier = Modifier.fillMaxWidth(),
                                horizontalArrangement = Arrangement.spacedBy(8.dp)
                            ) {
                                rowLines.forEach { line ->
                                    LineNumberButton(
                                        line = line,
                                        selected = line.key in draft,
                                        modifier = Modifier.weight(1f),
                                        onClick = {
                                            draft = if (line.key in draft) {
                                                draft - line.key
                                            } else {
                                                draft + line.key
                                            }
                                        }
                                    )
                                }
                                repeat(4 - rowLines.size) { Spacer(Modifier.weight(1f)) }
                            }
                        }
                    }
                }
            }
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text(
                    if (english) "Selected (${draft.size})" else "Избрани (${draft.size})",
                    fontWeight = FontWeight.SemiBold
                )
                Spacer(Modifier.weight(1f))
                TextButton(onClick = { draft = emptySet() }) {
                    Text(if (english) "Clear" else "Изчисти", color = Accent)
                }
            }
            if (draft.isNotEmpty()) {
                Row(
                    modifier = Modifier.horizontalScroll(rememberScrollState()),
                    horizontalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    draft.sorted().forEach { number ->
                        AssistChip(
                            onClick = { draft = draft - number },
                            label = {
                                val line = sampleLines.firstOrNull { it.key == number }
                                Text(if (line == null) number else "${line.type.emoji} ${line.number}")
                            }
                        )
                    }
                }
            }
            Button(
                onClick = { onApply(draft) },
                modifier = Modifier.fillMaxWidth().height(54.dp),
                contentPadding = PaddingValues(12.dp)
            ) {
                Text(
                    if (english) "Show ${draft.size} on map" else "Покажи ${draft.size} на картата",
                    fontWeight = FontWeight.Bold
                )
            }
        }
    }
}

@Composable
private fun LineNumberButton(
    line: TransitLine,
    selected: Boolean,
    modifier: Modifier,
    onClick: () -> Unit
) {
    val typeColor = Color(line.type.color)
    Surface(
        onClick = onClick,
        modifier = modifier.height(48.dp),
        shape = RoundedCornerShape(12.dp),
        color = if (selected) typeColor else typeColor.copy(alpha = 0.16f),
        contentColor = if (selected) Color.White else typeColor,
        border = androidx.compose.foundation.BorderStroke(1.dp, typeColor.copy(alpha = 0.7f))
    ) {
        Box(contentAlignment = Alignment.Center) {
            Text(line.number, fontWeight = FontWeight.Bold)
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun VehicleDetailsSheet(
    vehicle: TransitVehicle,
    isFavorite: Boolean,
    isFiltered: Boolean,
    english: Boolean,
    onToggleFavorite: () -> Unit,
    onFilter: () -> Unit,
    onShare: () -> Unit,
    onSchedule: () -> Unit,
    onMessage: (String) -> Unit
) {
    val progress = vehicle.currentStop.toFloat() / vehicle.totalStops
    Column(
        modifier = Modifier
            .fillMaxWidth()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp)
            .padding(bottom = 24.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Surface(
                color = Color(vehicle.type.color),
                shape = RoundedCornerShape(12.dp)
            ) {
                Text(
                    vehicle.lineNumber,
                    modifier = Modifier.padding(horizontal = 13.dp, vertical = 8.dp),
                    color = Color.White,
                    fontWeight = FontWeight.Bold
                )
            }
            Spacer(Modifier.width(10.dp))
            Text(vehicle.type.emoji, style = MaterialTheme.typography.titleLarge)
            Spacer(Modifier.width(10.dp))
            Column(modifier = Modifier.weight(1f)) {
                Text(vehicle.routeName, fontWeight = FontWeight.Bold)
                Text(
                    "${if (english) "Vehicle" else "Превозно средство"} ${vehicle.id} · ${vehicle.destination}",
                    style = MaterialTheme.typography.bodySmall,
                    color = Muted
                )
            }
        }
        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            OutlinedButton(
                onClick = {
                    onMessage(if (english) "Vehicle following is a premium feature" else "Следенето е премиум функция")
                },
                modifier = Modifier.weight(1f)
            ) {
                Text(if (english) "Follow · PREMIUM" else "Следи · ПРЕМИУМ")
            }
            Button(onClick = onFilter, modifier = Modifier.weight(1f)) {
                Text(
                    if (isFiltered) {
                        if (english) "Remove filter" else "Премахни филтър"
                    } else {
                        if (english) "Filter line" else "Филтрирай линия"
                    }
                )
            }
        }
        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.SpaceEvenly,
            verticalAlignment = Alignment.CenterVertically
        ) {
            DetailAction(Icons.Default.Star, if (english) "Favorite" else "Любима", isFavorite, onToggleFavorite)
            DetailAction(Icons.Default.Share, if (english) "Share" else "Сподели", false, onShare)
            DetailAction(Icons.Default.ReportProblem, if (english) "Report" else "Сигнал", false) {
                onMessage(if (english) "Report form is coming soon" else "Формата за сигнал предстои")
            }
            DetailAction(Icons.Default.Schedule, if (english) "Timetable" else "Разписание", false, onSchedule)
            DetailAction(Icons.Default.Refresh, if (english) "Refresh" else "Обнови", false) {
                onMessage(if (english) "Demo data refreshes automatically" else "Демо данните се обновяват автоматично")
            }
        }
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(
                if (english) "Stop ${vehicle.currentStop} of ${vehicle.totalStops}" else "Спирка ${vehicle.currentStop} от ${vehicle.totalStops}",
                fontWeight = FontWeight.SemiBold
            )
            Spacer(Modifier.weight(1f))
            Text("${(progress * 100).toInt()}%", color = Accent)
        }
        LinearProgressIndicator(
            progress = progress,
            modifier = Modifier.fillMaxWidth(),
            color = Accent,
            trackColor = Color(0xFF354035)
        )
        Text(if (english) "Stops on route" else "Спирки по маршрута", style = MaterialTheme.typography.titleMedium)
        sampleStops.forEachIndexed { index, stop ->
            val isNext = index == vehicle.currentStop
            Row(verticalAlignment = Alignment.CenterVertically) {
                Box(
                    modifier = Modifier
                        .size(if (isNext) 14.dp else 10.dp)
                        .clip(CircleShape)
                        .background(if (isNext) Accent else Color(0xFF667366))
                )
                Spacer(Modifier.width(12.dp))
                Text(stop, modifier = Modifier.weight(1f), color = if (isNext) Accent else MaterialTheme.colorScheme.onSurface)
                if (isNext) {
                    Text(if (english) "1 min" else "1 мин", color = Accent)
                } else {
                    Text(if (english) "Exit here" else "Слез тук", color = Accent, style = MaterialTheme.typography.labelSmall)
                }
            }
        }
    }
}

@Composable
private fun DetailAction(
    icon: ImageVector,
    label: String,
    selected: Boolean,
    onClick: () -> Unit
) {
    Column(
        modifier = Modifier
            .clip(RoundedCornerShape(12.dp))
            .clickable(onClick = onClick)
            .padding(horizontal = 7.dp, vertical = 4.dp),
        horizontalAlignment = Alignment.CenterHorizontally
    ) {
        Icon(
            icon,
            contentDescription = label,
            tint = if (selected) Accent else Muted,
            modifier = Modifier.size(23.dp)
        )
        Text(label, style = MaterialTheme.typography.labelSmall, color = Muted, maxLines = 1)
    }
}
