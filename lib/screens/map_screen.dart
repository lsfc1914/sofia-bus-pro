import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:latlong2/latlong.dart';
import '../data/gtfs_service.dart';
import '../data/gtfs_stop.dart';
import 'stop_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key, this.initialSearch = ''});
  final String initialSearch;

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const LatLng _sofiaCenter = LatLng(42.6977, 23.3219);
  final GtfsService _gtfsService = GtfsService();
  final TextEditingController _searchController = TextEditingController();
  late Future<List<GtfsStop>> _stopsFuture;
  late Future<List<GtfsLiveVehicle>> _vehiclesFuture;
  String _search = '';
  Timer? _vehicleRefreshTimer;
  Timer? _searchDebounceTimer;
  Timer? _vehicleStatusTimer;
  DateTime? _lastVehicleRefresh;
  bool _vehicleRefreshError = false;
  bool _vehicleRefreshInProgress = false;

  @override
  void initState() {
    super.initState();
    _stopsFuture = _gtfsService.fetchStops();
    _vehiclesFuture = _loadInitialVehicles();
    _vehicleRefreshTimer = Timer.periodic(const Duration(seconds: 20), (_) => _refreshVehicles());
    _vehicleStatusTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _lastVehicleRefresh != null) setState(() {});
    });
    _searchController.text = widget.initialSearch;
    _search = widget.initialSearch.trim().toLowerCase();
    _searchController.addListener(() {
      _searchDebounceTimer?.cancel();
      _searchDebounceTimer = Timer(const Duration(milliseconds: 250), () {
        if (!mounted) return;
        setState(() => _search = _searchController.text.trim().toLowerCase());
      });
    });
  }

  @override
  void didUpdateWidget(covariant MapScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialSearch != widget.initialSearch &&
        _searchController.text != widget.initialSearch) {
      _searchController.text = widget.initialSearch;
      setState(() => _search = widget.initialSearch.trim().toLowerCase());
    }
  }

  Future<List<GtfsLiveVehicle>> _loadInitialVehicles() async {
    try {
      final vehicles = await _gtfsService.fetchLiveVehicles();
      if (mounted) setState(() {
        _lastVehicleRefresh = DateTime.now();
        _vehicleRefreshError = false;
      });
      return vehicles;
    } catch (_) {
      if (mounted) setState(() => _vehicleRefreshError = true);
      rethrow;
    }
  }

  Future<void> _refreshVehicles() async {
    if (!mounted || _vehicleRefreshInProgress) return;
    _vehicleRefreshInProgress = true;
    try {
      final vehicles = await _gtfsService.fetchLiveVehicles();
      if (!mounted) return;
      setState(() {
        _vehiclesFuture = Future.value(vehicles);
        _lastVehicleRefresh = DateTime.now();
        _vehicleRefreshError = false;
      });
    } catch (_) {
      if (mounted) setState(() => _vehicleRefreshError = true);
      // Keep the last successful vehicle snapshot visible if a refresh fails.
    } finally {
      _vehicleRefreshInProgress = false;
    }
  }

  @override
  void dispose() {
    _vehicleRefreshTimer?.cancel();
    _vehicleStatusTimer?.cancel();
    _searchDebounceTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() => _stopsFuture = _gtfsService.fetchStops());
    _refreshVehicles();
  }


  void _showVehicleDetails(GtfsLiveVehicle vehicle) {
    final updatedAt = vehicle.timestamp == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(vehicle.timestamp! * 1000).toLocal();
    final timeText = updatedAt == null
        ? null
        : '${updatedAt.hour.toString().padLeft(2, '0')}:${updatedAt.minute.toString().padLeft(2, '0')}:${updatedAt.second.toString().padLeft(2, '0')}';
    final age = updatedAt == null ? null : DateTime.now().difference(updatedAt);
    final freshness = age == null
        ? 'Неизвестен статус'
        : age.inSeconds < 0
            ? 'Часовникът на източника е неточен'
            : age.inSeconds <= 30
                ? 'Актуална позиция'
                : age.inMinutes < 3
                    ? 'Леко забавени данни'
                    : 'Остаряла позиция';
    final freshnessColor = age == null || age.inSeconds < 0
        ? const Color(0xFFCFD8DC)
        : age.inSeconds <= 30
            ? const Color(0xFFB9F6CA)
            : age.inMinutes < 3
                ? const Color(0xFFFFE082)
                : const Color(0xFFFF8A80);
    final bearingText = vehicle.bearing == null ||
            !vehicle.bearing!.isFinite || vehicle.bearing! < 0 || vehicle.bearing! >= 360
        ? 'Не се подава от GPS'
        : '${vehicle.bearing!.round()}° (${_compassDirection(vehicle.bearing!)})';
    final speedKmh = vehicle.speed == null || !vehicle.speed!.isFinite
        ? null
        : vehicle.speed! * 3.6;
    final speedText = speedKmh == null
        ? 'Не се подава от GPS'
        : speedKmh < 0 || speedKmh > 120
            ? 'Извън надеждния диапазон'
            : '${speedKmh.toStringAsFixed(1)} km/h';
    final prominentId = vehicle.vehicleLabel?.trim().isNotEmpty == true
        ? vehicle.vehicleLabel!.trim()
        : vehicle.vehicleId?.trim().isNotEmpty == true
            ? vehicle.vehicleId!.trim()
            : 'Няма идентификатор';
    final prominentLabel = vehicle.vehicleLabel?.trim().isNotEmpty == true
        ? 'Номер на превозното средство'
        : 'Вътрешен ID';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => SafeArea(
        top: false,
        child: DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.38,
          maxChildSize: 0.92,
          expand: false,
          builder: (context, scrollController) => Container(
            decoration: const BoxDecoration(
              color: Color(0xFFF4F7F5),
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(children: [
              const SizedBox(height: 10),
              Container(width: 42, height: 5,
                decoration: BoxDecoration(color: Colors.black26,
                  borderRadius: BorderRadius.circular(8))),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
                child: Row(children: [
                  const CircleAvatar(backgroundColor: Color(0xFFE2ECE6),
                    child: Icon(Icons.directions_bus_filled_rounded,
                      color: Color(0xFF176B54))),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('Превозно средство',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800))),
                  IconButton(tooltip: 'Затвори',
                    onPressed: () => Navigator.pop(sheetContext),
                    icon: const Icon(Icons.close_rounded)),
                ]),
              ),
              Expanded(child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(color: const Color(0xFF176B54),
                      borderRadius: BorderRadius.circular(22)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(prominentLabel,
                          style: const TextStyle(color: Colors.white70, fontSize: 13)),
                        const SizedBox(height: 6),
                        Text(prominentId,
                          style: const TextStyle(color: Colors.white,
                            fontSize: 26, fontWeight: FontWeight.w800),
                          softWrap: true),
                        if (vehicle.routeId?.trim().isNotEmpty == true) ...[
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                            decoration: BoxDecoration(color: Colors.white24,
                              borderRadius: BorderRadius.circular(12)),
                            child: Text('ЛИНИЯ ${vehicle.routeId!.trim()}',
                              style: const TextStyle(color: Colors.white,
                                fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                          ),
                        ],
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(color: Colors.white24,
                            borderRadius: BorderRadius.circular(20)),
                          child: Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.circle, size: 8, color: freshnessColor),
                            const SizedBox(width: 7),
                            Flexible(child: Text(freshness,
                              style: const TextStyle(color: Colors.white,
                                fontWeight: FontWeight.w600))),
                          ]),
                        ),
                      ]),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white,
                      borderRadius: BorderRadius.circular(20)),
                    child: Column(children: [
                      _vehicleInfoRow('ID на курс', vehicle.tripId),
                      if (vehicle.vehicleLabel?.trim().isNotEmpty == true &&
                          vehicle.vehicleId?.trim().isNotEmpty == true &&
                          vehicle.vehicleId!.trim() != prominentId)
                        _vehicleInfoRow('Вътрешен ID', vehicle.vehicleId),
                      _vehicleInfoRow('Посока на движение (GPS)', bearingText),
                      _vehicleInfoRow('Скорост (GPS)', speedText),
                      _vehicleInfoRow('Последна актуализация', timeText),
                      _vehicleInfoRow('Възраст на данните',
                        age == null || age.inSeconds < 0 ? null : '${age.inSeconds} сек.'),
                    ]),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: const Color(0xFFE2ECE6),
                      borderRadius: BorderRadius.circular(16)),
                    child: const Row(crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline_rounded, color: Color(0xFF176B54)),
                        SizedBox(width: 10),
                        Expanded(child: Text(
                          'Данните идват от потока на градския транспорт в реално време. Номерът на превозното средство се показва само когато операторът го предоставя.',
                          style: TextStyle(color: Color(0xFF38564A), fontSize: 12))),
                      ]),
                  ),
                ],
              )),
            ]),
          ),
        ),
      ),
    );
  }

  String _compassDirection(double bearing) {
    const directions = ['С', 'СИ', 'И', 'ЮИ', 'Ю', 'ЮЗ', 'З', 'СЗ'];
    final normalized = (bearing % 360 + 360) % 360;
    return directions[((normalized + 22.5) ~/ 45) % 8];
  }

  Widget _vehicleInfoRow(String label, String? value) {
    final shown = value == null || value.trim().isEmpty ? 'Няма данни' : value;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(flex: 5,
          child: Text(label, style: const TextStyle(color: Colors.black54, fontSize: 13))),
        const SizedBox(width: 12),
        Expanded(flex: 6,
          child: Text(shown, textAlign: TextAlign.end, softWrap: true,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14))),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Карта на София'),
        backgroundColor: const Color(0xFF10251F),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 19,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
        actions: [
          IconButton(
            tooltip: 'Обнови спирките',
            onPressed: _reload,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: FutureBuilder<List<GtfsStop>>(
        future: _stopsFuture,
        builder: (context, snapshot) {
          final stops = snapshot.data ?? const <GtfsStop>[];
          final filteredStops = _search.isEmpty
              ? stops
              : stops.where((stop) =>
                  stop.stopName.toLowerCase().contains(_search) ||
                  (stop.stopCode?.toLowerCase().contains(_search) ?? false) ||
                  stop.stopId.toLowerCase().contains(_search)).toList();
          return Stack(
            children: [
              FlutterMap(
                options: const MapOptions(
                  initialCenter: _sofiaCenter,
                  initialZoom: 13,
                  minZoom: 5,
                  maxZoom: 18,
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.lsfc1914.sofia_bus_pro',
                  ),
                  MarkerLayer(
                    markers: filteredStops.map((stop) => Marker(
                      point: LatLng(stop.latitude, stop.longitude),
                      width: 42,
                      height: 42,
                      child: GestureDetector(
                        onTap: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => StopDetailScreen(stop: stop),
                        )),
                        child: Tooltip(
                        message: stop.stopName + (stop.stopCode == null || stop.stopCode!.isEmpty ? '' : '\nКод: ' + stop.stopCode!),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF174B38),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2.5),
                            boxShadow: const [
                              BoxShadow(color: Color(0x33000000), blurRadius: 7, offset: Offset(0, 2)),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: const Icon(Icons.directions_transit_filled_rounded,
                            color: Color(0xFFB7F36B), size: 18),
                        ),
                        ),
                      ),
                    )).toList(),
                  ),
                  FutureBuilder<List<GtfsLiveVehicle>>(
                    future: _vehiclesFuture,
                    builder: (context, liveSnapshot) {
                      final vehicles = liveSnapshot.data ?? const <GtfsLiveVehicle>[];
                      final vehicleMarkers = vehicles.map((vehicle) => Marker(
                        point: LatLng(vehicle.latitude, vehicle.longitude),
                        width: 38,
                        height: 38,
                        child: GestureDetector(
                          onTap: () => _showVehicleDetails(vehicle),
                          child: Tooltip(
                          message: 'Превозно средство в реално време'
                              + (vehicle.vehicleLabel == null || vehicle.vehicleLabel!.isEmpty ? '' : '\nНомер: ${vehicle.vehicleLabel}')
                              + (vehicle.routeId == null || vehicle.routeId!.isEmpty ? '' : '\nЛиния: ${vehicle.routeId}'),
                          child: Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF10251F),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2.5),
                              boxShadow: const [
                                BoxShadow(color: Color(0x44000000), blurRadius: 8, offset: Offset(0, 2)),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: const Icon(Icons.directions_bus_filled_rounded,
                              color: Color(0xFFB7F36B), size: 20),
                          ),
                        ),
                      ))).toList();

                      return MarkerClusterLayerWidget(
                        options: MarkerClusterLayerOptions(
                          markers: vehicleMarkers,
                          maxClusterRadius: 64,
                          disableClusteringAtZoom: 17,
                          size: const Size(48, 48),
                          zoomToBoundsOnClick: true,
                          builder: (context, clusteredMarkers) {
                            return Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF0D5DB8),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2.5),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Color(0x33000000),
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                clusteredMarkers.length.toString(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                  RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution('© OpenStreetMap contributors'),
                    ],
                  ),
                ],
              ),
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: Material(
                  elevation: 8,
                  borderRadius: BorderRadius.circular(18),
                  color: const Color(0xFF10251F),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Търси спирка, линия или код…',
                      hintStyle: const TextStyle(color: Color(0xFFB7C7BD), fontSize: 14),
                      prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFFB7F36B)),
                      suffixIcon: _search.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Изчисти търсенето',
                              onPressed: _searchController.clear,
                              icon: const Icon(Icons.close_rounded),
                            ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      suffixIconColor: const Color(0xFFB7F36B),
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Align(
                  alignment: Alignment.topCenter,
                  child: LinearProgressIndicator(),
                ),
              if (snapshot.hasError)
                Positioned(
                  top: 76,
                  left: 12,
                  right: 12,
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        'Не успях да заредя спирките. Провери интернет и натисни обновяване. (' + snapshot.error.toString() + ')',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ),
                ),
              if (snapshot.hasData)
                Positioned(
                  left: 12,
                  bottom: 12,
                  child: Card(
                    color: const Color(0xEE10251F),
                    elevation: 8,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(_search.isEmpty
                              ? 'СПИРКИ  ·  ' + stops.length.toString()
                              : 'РЕЗУЛТАТИ  ·  ' + filteredStops.length.toString(),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12, letterSpacing: 0.5)),
                          const SizedBox(height: 4),
                          Row(mainAxisSize: MainAxisSize.min, children: [
                            Icon(Icons.circle, size: 8,
                              color: _vehicleRefreshError
                                  ? Colors.red
                                  : _lastVehicleRefresh == null
                                      ? Colors.orange
                                      : Colors.green),
                            const SizedBox(width: 6),
                            Text(_vehicleRefreshError
                                ? 'Проблем с обновяването на автобусите'
                                : _lastVehicleRefresh == null
                                    ? 'Зареждане на автобусите…'
                                    : 'Обновено преди ${DateTime.now().difference(_lastVehicleRefresh!).inSeconds} сек.',
                              style: const TextStyle(fontSize: 11, color: Color(0xFFD4E1D8), fontWeight: FontWeight.w500)),
                          ]),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
