package com.sofiabuspro.nativeapp.ui

import android.content.Context
import androidx.compose.runtime.Composable
import androidx.compose.runtime.remember
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import com.sofiabuspro.nativeapp.data.MapStyleId
import com.sofiabuspro.nativeapp.data.TransitVehicle
import org.osmdroid.tileprovider.tilesource.XYTileSource
import org.osmdroid.util.GeoPoint
import org.osmdroid.views.MapView

private val SofiaCenter = GeoPoint(42.6977, 23.3219)

fun mapTileSource(style: MapStyleId, context: Context): XYTileSource {
    val hosts = listOf("a", "b", "c").map { sub ->
        style.url.replace("{s}", sub).removeSuffix("{z}/{x}/{y}.png")
    }
    return XYTileSource(
        style.id,
        0,
        19,
        256,
        ".png",
        hosts.toTypedArray()
    ).also {
        org.osmdroid.config.Configuration.getInstance().userAgentValue = context.packageName
    }
}

@Composable
fun rememberMapTileSource(style: MapStyleId): XYTileSource {
    val context = LocalContext.current
    return remember(style) { mapTileSource(style, context) }
}

fun MapView.applyMapStyle(style: MapStyleId, context: Context) {
    setTileSource(mapTileSource(style, context))
}

fun MapView.applyInitialZoom(zoom: Int) {
    controller.setZoom(zoom.toDouble())
}

fun MapView.applyStartPosition(startPosition: com.sofiabuspro.nativeapp.data.MapStartPosition) {
    when (startPosition) {
        com.sofiabuspro.nativeapp.data.MapStartPosition.MY_LOCATION -> controller.setCenter(SofiaCenter)
        com.sofiabuspro.nativeapp.data.MapStartPosition.CITY_CENTER -> controller.setCenter(SofiaCenter)
        com.sofiabuspro.nativeapp.data.MapStartPosition.SELECTED_STOP -> controller.setCenter(SofiaCenter)
    }
}

fun firstVehicleCenter(vehicles: List<TransitVehicle>): GeoPoint? =
    vehicles.firstOrNull()?.let { GeoPoint(it.latitude, it.longitude) }
