package com.sofiabuspro.nativeapp.ui

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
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
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.ExposedDropdownMenuBox
import androidx.compose.material3.ExposedDropdownMenuDefaults
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.sofiabuspro.nativeapp.data.Timetables
import com.sofiabuspro.nativeapp.data.TransitLine
import com.sofiabuspro.nativeapp.data.TransitVehicle
import com.sofiabuspro.nativeapp.data.sampleLines
import com.sofiabuspro.nativeapp.data.sampleStops
import com.sofiabuspro.nativeapp.ui.strings.AppStrings

private val Accent = Color(0xFF8FDB6A)
private val DarkSurface = Color(0xFF1A201A)
private val Muted = Color(0xFFB7C2B3)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ScheduleScreen(
    vehicle: TransitVehicle,
    strings: AppStrings,
    onBack: () -> Unit
) {
    var holiday by rememberSaveable { mutableStateOf(false) }
    var stopIndex by rememberSaveable { mutableIntStateOf(vehicle.currentStop) }
    var stopMenuOpen by remember { mutableStateOf(false) }
    val line = sampleLines.firstOrNull { it.key == vehicle.lineKey }
        ?: TransitLine(vehicle.lineNumber, vehicle.type, vehicle.routeName)
    val timetable = Timetables.timetableFor(line.key, stopIndex, holiday)

    Column(
        modifier = Modifier
            .fillMaxWidth()
            .verticalScroll(rememberScrollState())
            .padding(horizontal = 20.dp)
            .padding(bottom = 24.dp),
        verticalArrangement = Arrangement.spacedBy(14.dp)
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            IconButton(onClick = onBack) {
                Icon(
                    Icons.AutoMirrored.Filled.ArrowBack,
                    contentDescription = strings.back,
                    tint = Accent
                )
            }
            Surface(
                color = Color(line.type.color),
                shape = RoundedCornerShape(12.dp)
            ) {
                Text(
                    line.number,
                    modifier = Modifier.padding(horizontal = 13.dp, vertical = 8.dp),
                    color = Color.White,
                    fontWeight = FontWeight.Bold
                )
            }
            Spacer(Modifier.width(10.dp))
            Text(line.type.emoji, style = MaterialTheme.typography.titleLarge)
            Spacer(Modifier.width(10.dp))
            Text(
                line.name,
                modifier = Modifier.weight(1f),
                fontWeight = FontWeight.Bold,
                maxLines = 2
            )
        }

        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(strings.holiday, fontWeight = FontWeight.SemiBold)
            Spacer(Modifier.weight(1f))
            Switch(checked = holiday, onCheckedChange = { holiday = it })
        }

        ExposedDropdownMenuBox(
            expanded = stopMenuOpen,
            onExpandedChange = { stopMenuOpen = it }
        ) {
            OutlinedTextField(
                value = sampleStops.getOrElse(stopIndex) { sampleStops.first() },
                onValueChange = {},
                readOnly = true,
                label = { Text(strings.stop) },
                trailingIcon = { ExposedDropdownMenuDefaults.TrailingIcon(expanded = stopMenuOpen) },
                modifier = Modifier
                    .fillMaxWidth()
                    .menuAnchor()
            )
            ExposedDropdownMenu(
                expanded = stopMenuOpen,
                onDismissRequest = { stopMenuOpen = false }
            ) {
                sampleStops.forEachIndexed { index, stopName ->
                    DropdownMenuItem(
                        text = { Text(stopName) },
                        onClick = {
                            stopIndex = index
                            stopMenuOpen = false
                        }
                    )
                }
            }
        }

        if (timetable.rows.isEmpty()) {
            Card(colors = CardDefaults.cardColors(containerColor = DarkSurface)) {
                Text(
                    strings.noDepartures,
                    modifier = Modifier.padding(18.dp),
                    color = Muted
                )
            }
        } else {
            Card(colors = CardDefaults.cardColors(containerColor = DarkSurface)) {
                Column(
                    modifier = Modifier.padding(14.dp),
                    verticalArrangement = Arrangement.spacedBy(8.dp)
                ) {
                    Row(modifier = Modifier.fillMaxWidth()) {
                        Text(
                            strings.hour,
                            modifier = Modifier.width(56.dp),
                            fontWeight = FontWeight.Bold,
                            color = Accent
                        )
                        Text(strings.minutes, fontWeight = FontWeight.Bold, color = Accent)
                    }
                    timetable.rows.forEach { row ->
                        Row(modifier = Modifier.fillMaxWidth()) {
                            Box(
                                modifier = Modifier
                                    .width(44.dp)
                                    .height(28.dp)
                                    .background(Accent.copy(alpha = 0.16f), RoundedCornerShape(6.dp)),
                                contentAlignment = Alignment.Center
                            ) {
                                Text(
                                    "%02d".format(row.hour),
                                    color = Accent,
                                    fontWeight = FontWeight.Bold
                                )
                            }
                            Spacer(Modifier.width(12.dp))
                            Text(
                                row.minutes.joinToString("  ") { "%02d".format(it) },
                                style = MaterialTheme.typography.bodyMedium
                            )
                        }
                    }
                }
            }
        }
    }
}
