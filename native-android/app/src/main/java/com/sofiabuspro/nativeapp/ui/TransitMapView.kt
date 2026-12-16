package com.sofiabuspro.nativeapp.ui

import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.Drawable
import android.graphics.Rect
import android.content.Context
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberUpdatedState
import androidx.compose.runtime.mutableStateOf
import androidx.compose.ui.Modifier
import androidx.compose.ui.viewinterop.AndroidView
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import androidx.lifecycle.compose.LocalLifecycleOwner
import com.sofiabuspro.nativeapp.data.MapStartPosition
import com.sofiabuspro.nativeapp.data.MapStyleId
import com.sofiabuspro.nativeapp.data.TransitVehicle
import com.sofiabuspro.nativeapp.data.sampleMapStops
import org.osmdroid.config.Configuration
import org.osmdroid.tileprovider.tilesource.XYTileSource
import org.osmdroid.util.GeoPoint
import org.osmdroid.views.MapView
import org.osmdroid.views.overlay.Marker

private val SofiaCenter = GeoPoint(42.6977, 23.3219)

@Composable
fun TransitMap(
    vehicles: List<TransitVehicle>,
    centerRequest: Int,
    mapStyle: MapStyleId,
    initialZoom: Int,
    startPosition: MapStartPosition,
    showVehicleArrow: Boolean,
    modifier: Modifier = Modifier,
    onVehicleClick: (String) -> Unit
) {
    val lifecycle = LocalLifecycleOwner.current.lifecycle
    val latestOnVehicleClick = rememberUpdatedState(onVehicleClick)
    val latestVehicles = rememberUpdatedState(vehicles)
    val latestArrowVisible = rememberUpdatedState(showVehicleArrow)
    val mapView = remember { mutableStateOf<TransitOsmMapView?>(null) }

    AndroidView(
        modifier = modifier,
        factory = { context ->
            TransitOsmMapView(context).also { view ->
                mapView.value = view
                view.applyInitialZoom(initialZoom)
                view.applyStartPosition(startPosition)
                view.renderVehicles(latestVehicles.value, latestArrowVisible.value) { id ->
                    latestOnVehicleClick.value(id)
                }
            }
        },
        update = { view ->
            mapView.value = view
            if (view.currentStyleId != mapStyle.id) {
                view.setMapStyle(mapStyle)
            }
            view.renderVehicles(latestVehicles.value, latestArrowVisible.value) { id ->
                latestOnVehicleClick.value(id)
            }
        }
    )

    LaunchedEffect(centerRequest, mapView.value) {
        if (centerRequest > 0) mapView.value?.controller?.animateTo(SofiaCenter)
    }

    DisposableEffect(lifecycle) {
        val observer = LifecycleEventObserver { _, event ->
            when (event) {
                Lifecycle.Event.ON_RESUME -> mapView.value?.onResume()
                Lifecycle.Event.ON_PAUSE -> mapView.value?.onPause()
                else -> Unit
            }
        }
        lifecycle.addObserver(observer)
        onDispose {
            lifecycle.removeObserver(observer)
            mapView.value?.onDetach()
        }
    }
}

private class TransitOsmMapView(context: Context) : MapView(context) {
    private val vehicleMarkers = mutableMapOf<String, Marker>()
    private var vehicleClick: (String) -> Unit = {}
    var currentStyleId: String = MapStyleId.DARK.id
        private set

    init {
        Configuration.getInstance().userAgentValue = context.packageName
        setMapStyle(MapStyleId.DARK)
        setMultiTouchControls(true)
        setBuiltInZoomControls(false)
        controller.setZoom(15.0)
        controller.setCenter(SofiaCenter)
        sampleMapStops.forEach { stop ->
            Marker(this).apply {
                position = GeoPoint(stop.latitude, stop.longitude)
                title = stop.name
                setAnchor(Marker.ANCHOR_CENTER, Marker.ANCHOR_CENTER)
                icon = StopMarkerDrawable(context).apply {
                    setBounds(0, 0, intrinsicWidth, intrinsicHeight)
                }
                overlays.add(this)
            }
        }
    }

    fun setMapStyle(style: MapStyleId) {
        currentStyleId = style.id
        setTileSource(mapTileSource(style, context))
        invalidate()
    }

    fun renderVehicles(
        vehicles: List<TransitVehicle>,
        showArrow: Boolean,
        onVehicleClick: (String) -> Unit
    ) {
        vehicleClick = onVehicleClick
        val visibleIds = vehicles.mapTo(mutableSetOf()) { it.id }
        (vehicleMarkers.keys - visibleIds).forEach { id ->
            vehicleMarkers.remove(id)?.let(overlays::remove)
        }

        vehicles.forEach { vehicle ->
            val marker = vehicleMarkers.getOrPut(vehicle.id) {
                Marker(this).apply {
                    setAnchor(Marker.ANCHOR_CENTER, Marker.ANCHOR_CENTER)
                    setOnMarkerClickListener { tapped, _ ->
                        vehicleClick(vehicle.id)
                        true
                    }
                    overlays.add(this)
                }
            }
            marker.position = GeoPoint(vehicle.latitude, vehicle.longitude)
            marker.title = "${vehicle.type.labelBg} ${vehicle.lineNumber}"
            marker.snippet = vehicle.destination
            marker.icon = VehicleMarkerDrawable(context, vehicle, showArrow).apply {
                setBounds(0, 0, intrinsicWidth, intrinsicHeight)
            }
        }
        invalidate()
    }
}

private class StopMarkerDrawable(context: Context) : Drawable() {
    private val size = (24 * context.resources.displayMetrics.density).toInt()
    private val density = context.resources.displayMetrics.density
    private val fill = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = Color.rgb(64, 144, 229) }
    private val outline = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.WHITE
        style = Paint.Style.STROKE
        strokeWidth = 2 * density
    }

    override fun draw(canvas: Canvas) {
        val radius = 6 * density
        canvas.drawCircle(bounds.exactCenterX(), bounds.exactCenterY(), radius, fill)
        canvas.drawCircle(bounds.exactCenterX(), bounds.exactCenterY(), radius, outline)
    }

    override fun setAlpha(alpha: Int) = Unit
    override fun setColorFilter(colorFilter: android.graphics.ColorFilter?) = Unit
    override fun getOpacity(): Int = PixelFormat.TRANSLUCENT
    override fun getIntrinsicWidth(): Int = size
    override fun getIntrinsicHeight(): Int = size
    override fun onBoundsChange(bounds: Rect) = Unit
}

private class VehicleMarkerDrawable(
    context: Context,
    private val vehicle: TransitVehicle,
    private val showArrow: Boolean
) : Drawable() {
    private val density = context.resources.displayMetrics.density
    private val markerSize = (64 * density).toInt()
    private val circlePaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.rgb(27, 35, 29)
        setShadowLayer(5 * density, 0f, 2 * density, 0xAA000000.toInt())
    }
    private val ringPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = vehicle.type.color
        style = Paint.Style.STROKE
        strokeWidth = 3 * density
    }
    private val emojiPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        textSize = 19 * density
        textAlign = Paint.Align.CENTER
    }
    private val labelPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.WHITE
        textSize = 13 * density
        textAlign = Paint.Align.CENTER
        typeface = Typeface.create("sans-serif-medium", Typeface.BOLD)
    }
    private val alertPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = Color.rgb(232, 71, 71)
        textSize = 13 * density
        textAlign = Paint.Align.CENTER
        typeface = Typeface.create("sans-serif", Typeface.BOLD)
    }
    private val arrowPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        color = vehicle.type.color
        style = Paint.Style.FILL
    }

    override fun draw(canvas: Canvas) {
        val bounds = bounds
        val centerX = bounds.exactCenterX()
        val centerY = bounds.exactCenterY()
        val radius = 25 * density
        canvas.drawCircle(centerX, centerY, radius, circlePaint)
        canvas.drawCircle(centerX, centerY, radius, ringPaint)

        if (showArrow) {
            val arrow = Path().apply {
                moveTo(centerX, centerY - radius - 7 * density)
                lineTo(centerX - 5 * density, centerY - radius + 1 * density)
                lineTo(centerX + 5 * density, centerY - radius + 1 * density)
                close()
            }
            canvas.save()
            canvas.rotate(vehicle.heading, centerX, centerY)
            canvas.drawPath(arrow, arrowPaint)
            canvas.restore()
        }

        canvas.drawText(vehicle.type.emoji, centerX, centerY - 1 * density, emojiPaint)
        canvas.drawText(vehicle.lineNumber, centerX, centerY + 18 * density, labelPaint)
        if (vehicle.delayMinutes > 0) {
            canvas.drawCircle(centerX + radius * 0.78f, centerY - radius * 0.78f, 9 * density, alertPaint)
            alertPaint.color = Color.WHITE
            canvas.drawText("!", centerX + radius * 0.78f, centerY - radius * 0.78f + 5 * density, alertPaint)
            alertPaint.color = Color.rgb(232, 71, 71)
        }
    }

    override fun setAlpha(alpha: Int) = Unit
    override fun setColorFilter(colorFilter: android.graphics.ColorFilter?) = Unit
    override fun getOpacity(): Int = PixelFormat.TRANSLUCENT
    override fun getIntrinsicWidth(): Int = markerSize
    override fun getIntrinsicHeight(): Int = markerSize
    override fun onBoundsChange(bounds: Rect) = Unit
}
