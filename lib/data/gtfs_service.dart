import 'dart:convert';
import 'package:archive/archive.dart';
import 'package:http/http.dart' as http;
import 'gtfs_stop.dart';

/// Downloads the public Sofia GTFS static ZIP and parses stops.txt.
/// Feed source: https://gtfs.sofiatraffic.bg/api/v1/static
class GtfsService {
  static const feedUrl = 'https://gtfs.sofiatraffic.bg/api/v1/static';

  Future<List<GtfsStop>> fetchStops() async {
    final response = await http.get(Uri.parse(feedUrl)).timeout(
      const Duration(seconds: 30),
    );
    if (response.statusCode != 200) {
      throw Exception('GTFS feed download failed: HTTP ${response.statusCode}');
    }

    final archive = ZipDecoder().decodeBytes(response.bodyBytes);
    final stopsFile = archive.files.where((file) => file.name.endsWith('stops.txt')).firstOrNull;
    if (stopsFile == null) {
      throw const FormatException('GTFS archive does not contain stops.txt');
    }

    final bytes = stopsFile.content;
    if (bytes is! List<int>) {
      throw const FormatException('Could not read GTFS stops.txt');
    }
    return GtfsStop.parseStopsCsv(utf8.decode(bytes, allowMalformed: true));
  }
}
