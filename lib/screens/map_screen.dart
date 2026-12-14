import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../data/gtfs_service.dart';
import '../data/gtfs_stop.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const LatLng _sofiaCenter = LatLng(42.6977, 23.3219);
  final GtfsService _gtfsService = GtfsService();
  late Future<List<GtfsStop>> _stopsFuture;

  @override
  void initState() {
    super.initState();
    _stopsFuture = _gtfsService.fetchStops();
  }

  void _reload() {
    setState(() => _stopsFuture = _gtfsService.fetchStops());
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
                    markers: stops.map((stop) => Marker(
                      point: LatLng(stop.latitude, stop.longitude),
                      width: 38,
                      height: 38,
                      child: Tooltip(
                        message: stop.stopName,
                        child: const Icon(
                          Icons.directions_bus_rounded,
                          color: Color(0xFF176B54),
                          size: 25,
                        ),
                      ),
                    )).toList(),
                  ),
                  RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution('© OpenStreetMap contributors'),
                    ],
                  ),
                ],
              ),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Align(
                  alignment: Alignment.topCenter,
                  child: LinearProgressIndicator(),
                ),
              if (snapshot.hasError)
                Align(
                  alignment: Alignment.topCenter,
                  child: Material(
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        'Не успях да заредя спирките. Провери интернет и натисни обновяване. (${snapshot.error})',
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
                      child: Text('Заредени спирки: ${stops.length}'),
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
