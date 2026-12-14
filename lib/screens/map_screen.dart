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

  @override
  void initState() {
    super.initState();
    _stopsFuture = _gtfsService.fetchStops();
    _vehiclesFuture = _gtfsService.fetchLiveVehicles();
    _searchController.addListener(() {
      if (mounted) setState(() => _search = _searchController.text.trim().toLowerCase());
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _reload() {
    setState(() {
      _stopsFuture = _gtfsService.fetchStops();
      _vehiclesFuture = _gtfsService.fetchLiveVehicles();
    });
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
                      )).toList();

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
