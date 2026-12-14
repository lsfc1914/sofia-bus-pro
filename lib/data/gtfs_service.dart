import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:http/http.dart' as http;
import 'gtfs_route.dart';
import 'gtfs_stop.dart';
import 'gtfs_stop_time.dart';
import 'gtfs_trip.dart';

class GtfsService {
  static const feedUrl = 'https://gtfs.sofiatraffic.bg/api/v1/static';

  Future<Map<String, List<int>>> _downloadTxtFiles() async {
    final response = await http.get(Uri.parse(feedUrl)).timeout(const Duration(seconds: 45));
    if (response.statusCode != 200) {
      throw Exception('GTFS download failed: HTTP ${response.statusCode}');
    }
    final archive = ZipDecoder().decodeBytes(response.bodyBytes);
    final files = <String, List<int>>{};
    const requiredNames = ['stops.txt', 'routes.txt', 'stop_times.txt', 'trips.txt'];
    for (final entry in archive.files) {
      if (entry.isFile && requiredNames.any((name) => entry.name.endsWith(name))) {
        final bytes = entry.content;
        if (bytes is List<int>) files[entry.name.split('/').last] = bytes;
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