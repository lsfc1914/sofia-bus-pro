import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:http/http.dart' as http;
import 'package:gtfs_realtime_bindings/gtfs_realtime_bindings.dart';
import 'gtfs_route.dart';
import 'gtfs_stop.dart';
import 'gtfs_stop_time.dart';
import 'gtfs_trip.dart';

class GtfsLiveVehicle {
  const GtfsLiveVehicle({required this.latitude, required this.longitude, this.routeId, this.tripId, this.vehicleLabel, this.vehicleId, this.bearing, this.speed, this.timestamp});
  final double latitude;
  final double longitude;
  final String? routeId;
  final String? tripId;
  final String? vehicleLabel;
  final String? vehicleId;
  final double? bearing;
  final double? speed;
  final int? timestamp;
}

class GtfsService {
  static const feedUrl = 'https://gtfs.sofiatraffic.bg/api/v1/static';
  static const vehiclePositionsUrl = 'https://gtfs.sofiatraffic.bg/api/v1/vehicle-positions';
  static const tripUpdatesUrl = 'https://gtfs.sofiatraffic.bg/api/v1/trip-updates';

  Future<List<GtfsLiveVehicle>> fetchLiveVehicles() async {
    final response = await http.get(Uri.parse(vehiclePositionsUrl)).timeout(const Duration(seconds: 25));
    if (response.statusCode != 200) throw Exception('GTFS-RT vehicles HTTP ${response.statusCode}');
    final feed = FeedMessage.fromBuffer(response.bodyBytes);
    final vehicles = <GtfsLiveVehicle>[];
    for (final entity in feed.entity) {
      if (!entity.hasVehicle()) continue;
      final vehicle = entity.vehicle;
      if (!vehicle.hasPosition()) continue;
      final latitude = vehicle.position.latitude;
      final longitude = vehicle.position.longitude;
      if (latitude < -90 || latitude > 90 || longitude < -180 || longitude > 180) continue;
      vehicles.add(GtfsLiveVehicle(
        latitude: latitude,
        longitude: longitude,
        routeId: vehicle.hasTrip() ? vehicle.trip.routeId : null,
        tripId: vehicle.hasTrip() ? vehicle.trip.tripId : null,
        vehicleLabel: vehicle.hasVehicle() ? vehicle.vehicle.label : null,
        vehicleId: vehicle.hasVehicle() ? vehicle.vehicle.id : null,
        bearing: vehicle.position.hasBearing() ? vehicle.position.bearing : null,
        speed: vehicle.position.hasSpeed() ? vehicle.position.speed : null,
        timestamp: vehicle.hasTimestamp() ? vehicle.timestamp.toInt() : null,
      ));
    }
    return vehicles;
  }

  Future<Map<String, int>> fetchRealtimeArrivals(String stopId) async {
    final response = await http.get(Uri.parse(tripUpdatesUrl)).timeout(const Duration(seconds: 25));
    if (response.statusCode != 200) {
      throw Exception('GTFS-RT trip updates HTTP ${response.statusCode}');
    }
    final feed = FeedMessage.fromBuffer(response.bodyBytes);
    final arrivals = <String, int>{};
    for (final entity in feed.entity) {
      if (!entity.hasTripUpdate()) continue;
      final update = entity.tripUpdate;
      final tripId = update.trip.tripId;
      if (tripId.isEmpty) continue;
      for (final stopUpdate in update.stopTimeUpdate) {
        if (stopUpdate.stopId != stopId) continue;
        final event = stopUpdate.hasArrival() ? stopUpdate.arrival
            : stopUpdate.hasDeparture() ? stopUpdate.departure : null;
        if (event == null || !event.hasTime()) continue;
        arrivals[tripId] = event.time.toInt();
      }
    }
    return arrivals;
  }

  Future<Map<String, dynamic>> fetchRealtimeSummary() async {
    final response = await http.get(Uri.parse(tripUpdatesUrl)).timeout(const Duration(seconds: 25));
    if (response.statusCode != 200) throw Exception('GTFS-RT trip updates HTTP ${response.statusCode}');
    final feed = FeedMessage.fromBuffer(response.bodyBytes);
    return {'entities': feed.entity.length, 'timestamp': feed.header.timestamp.toInt()};
  }

  Future<Map<String, List<int>>> _downloadTxtFiles() async {
    final response = await http.get(Uri.parse(feedUrl)).timeout(const Duration(seconds: 45));
    if (response.statusCode != 200) throw Exception('GTFS download failed: HTTP ${response.statusCode}');
    final archive = ZipDecoder().decodeBytes(response.bodyBytes);
    final files = <String, List<int>>{};
    const requiredNames = ['stops.txt', 'routes.txt', 'stop_times.txt', 'trips.txt'];
    for (final entry in archive.files) {
      if (entry.isFile && requiredNames.any((name) => entry.name.endsWith(name))) {
        files[entry.name.split('/').last] = entry.content as List<int>;
      }
    }
    for (final name in requiredNames) {
      if (!files.containsKey(name)) throw FormatException('GTFS archive missing $name');
    }
    return files;
  }

  Future<List<GtfsStop>> fetchStops() async {
    final files = await _downloadTxtFiles();
    return GtfsStop.parseStopsCsv(utf8.decode(files['stops.txt']!, allowMalformed: true));
  }
  Future<List<GtfsRoute>> fetchRoutes() async {
    final files = await _downloadTxtFiles();
    return GtfsRoute.parseRoutesCsv(utf8.decode(files['routes.txt']!, allowMalformed: true));
  }
  Future<List<GtfsStopTime>> fetchStopTimes() async {
    final files = await _downloadTxtFiles();
    return GtfsStopTime.parseCsv(utf8.decode(files['stop_times.txt']!, allowMalformed: true));
  }
  Future<List<GtfsTrip>> fetchTrips() async {
    final files = await _downloadTxtFiles();
    return GtfsTrip.parseCsv(utf8.decode(files['trips.txt']!, allowMalformed: true));
  }
  Future<Map<String, dynamic>> fetchNetwork() async {
    final files = await _downloadTxtFiles();
    return {
      'stops': GtfsStop.parseStopsCsv(utf8.decode(files['stops.txt']!, allowMalformed: true)),
      'routes': GtfsRoute.parseRoutesCsv(utf8.decode(files['routes.txt']!, allowMalformed: true)),
      'stopTimes': GtfsStopTime.parseCsv(utf8.decode(files['stop_times.txt']!, allowMalformed: true)),
      'trips': GtfsTrip.parseCsv(utf8.decode(files['trips.txt']!, allowMalformed: true)),
    };
  }
}