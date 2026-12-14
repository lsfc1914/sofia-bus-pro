import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:http/http.dart' as http;
import 'gtfs_route.dart';
import 'gtfs_stop.dart';

class GtfsService {
  static const feedUrl = 'https://gtfs.sofiatraffic.bg/api/v1/static';

  Future<Map<String, List<int>>> _downloadTxtFiles() async {
    final response = await http.get(Uri.parse(feedUrl)).timeout(const Duration(seconds: 45));
    if (response.statusCode != 200) {
      throw Exception('GTFS download failed: HTTP ${response.statusCode}');
    }
    final archive = ZipDecoder().decodeBytes(response.bodyBytes);
    final files = <String, List<int>>{};
    for (final entry in archive.files) {
      if (entry.isFile && (entry.name.endsWith('stops.txt') || entry.name.endsWith('routes.txt'))) {
        final bytes = entry.content;
        if (bytes is List<int>) files[entry.name.split('/').last] = bytes;
      }
    }
    if (!files.containsKey('stops.txt')) throw const FormatException('GTFS archive missing stops.txt');
    if (!files.containsKey('routes.txt')) throw const FormatException('GTFS archive missing routes.txt');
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

  Future<Map<String, dynamic>> fetchNetwork() async {
    final files = await _downloadTxtFiles();
    return {
      'stops': GtfsStop.parseStopsCsv(utf8.decode(files['stops.txt']!, allowMalformed: true)),
      'routes': GtfsRoute.parseRoutesCsv(utf8.decode(files['routes.txt']!, allowMalformed: true)),
    };
  }
}
