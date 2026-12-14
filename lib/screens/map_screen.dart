import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:latlong2/latlong.dart';
import '../data/gtfs_service.dart';
import '../data/gtfs_stop.dart';
import 'stop_detail_screen.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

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

  @override
  void initState() {
    super.initState();
    _stopsFuture = _gtfsService.fetchStops();
    _vehiclesFuture = _gtfsService.fetchLiveVehicles();
    _vehicleRefreshTimer = Timer.periodic(const Duration(seconds: 30), (_) => _refreshVehicles());
    _searchController.addListener(() {
      if (mounted) setState(() => _search = _searchController.text.trim().toLowerCase());
    });
  }

  void _refreshVehicles() {
    if (!mounted) return;
    setState(() => _vehiclesFuture = _gtfsService.fetchLiveVehicles());
  }

  @override
  void dispose() {
    _vehicleRefreshTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _stopsFuture = _gtfsService.fetchStops();
      _vehiclesFuture = _gtfsService.fetchLiveVehicles();
    });
  }


  void _showVehicleDetails(GtfsLiveVehicle vehicle) {
    final updatedAt = vehicle.timestamp == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(vehicle.timestamp! * 1000).toLocal();
    final timeText = updatedAt == null
        ? 'Няма времеви печат'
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
    final bearingText = vehicle.bearing == null
        ? null
        : '${vehicle.bearing!.round()}° (${_compassDirection(vehicle.bearing!)})';
    final speedKmh = vehicle.speed == null ? null : vehicle.speed! * 3.6;
    final speedText = speedKmh == null
        ? null
        : speedKmh < 0 || speedKmh > 120
            ? 'Ненадеждна стойност'
            : '${speedKmh.toStringAsFixed(1)} km/h';
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(sheetContext).size.height * 0.82),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
              Row(children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFE5F0FF),
                  child: Icon(Icons.directions_bus_filled_rounded, color: Color(0xFF1565C0)),
                ),
                const SizedBox(width: 12),
                const Expanded(child: Text('Превозно средство', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700))),
                IconButton(onPressed: () => Navigator.pop(sheetContext), icon: const Icon(Icons.close_rounded)),
              ]),
              const SizedBox(height: 12),
              _vehicleInfoRow('Статус на позицията', freshness),
              _vehicleInfoRow('Номер на превозното средство', vehicle.vehicleLabel),
              _vehicleInfoRow('Вътрешен ID на превозното средство', vehicle.vehicleId),
              _vehicleInfoRow('ID на линия', vehicle.routeId),
              _vehicleInfoRow('ID на курс', vehicle.tripId),
              _vehicleInfoRow('Посока на движение', bearingText),
              _vehicleInfoRow('Скорост', speedText),
              _vehicleInfoRow('Последна актуализация', timeText),
              _vehicleInfoRow('Данните са на възраст', age == null ? null : age.inSeconds < 0 ? 'неизвестна' : '${age.inSeconds} сек.'),
              const SizedBox(height: 12),
              const Text(
                'Позицията е получена от потока на градския транспорт в реално време. Някои данни може да не се предоставят за всяко превозно средство.',
                style: TextStyle(color: Colors.black54, fontSize: 12),
              ),
              ],
            ),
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
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        Expanded(child: Text(label, style: const TextStyle(color: Colors.black54))),
        const SizedBox(width: 12),
        Flexible(child: Text(shown, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w600))),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Карта на София'),
        backgroundColor: const Color(0xFF176B54),
        foregroundColor: Colors.white,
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
                        child: const Icon(
                          Icons.location_on_rounded,
                          color: Color(0xFF176B54),
                          size: 31,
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
                          child: const Icon(
                            Icons.directions_bus_filled_rounded,
                            color: Color(0xFF1565C0),
                            size: 28,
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
                  elevation: 4,
                  borderRadius: BorderRadius.circular(14),
                  color: Colors.white,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Търси спирка, код или име…',
                      prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF176B54)),
                      suffixIcon: _search.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Изчисти търсенето',
                              onPressed: _searchController.clear,
                              icon: const Icon(Icons.close_rounded),
                            ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 15),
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
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: Text(_search.isEmpty
                          ? 'Заредени спирки: ' + stops.length.toString()
                          : 'Намерени спирки: ' + filteredStops.length.toString()),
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
