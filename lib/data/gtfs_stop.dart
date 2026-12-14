import 'package:csv/csv.dart';

/// Parsed stop record from the GTFS stops.txt file.
class GtfsStop {
  const GtfsStop({
    required this.stopId,
    required this.stopName,
    required this.latitude,
    required this.longitude,
    this.stopCode,
  });

  final String stopId;
  final String stopName;
  final double latitude;
  final double longitude;
  final String? stopCode;

  /// Parses GTFS CSV content. Invalid/incomplete rows are skipped.
  static List<GtfsStop> parseStopsCsv(String csvText) {
    final rows = const CsvToListConverter(eol: '\n').convert(csvText);
    if (rows.isEmpty) return const [];

    final headers = rows.first.map((value) => value.toString().trim()).toList();
    int indexOf(String key) => headers.indexOf(key);

    final idIndex = indexOf('stop_id');
    final nameIndex = indexOf('stop_name');
    final latIndex = indexOf('stop_lat');
    final lonIndex = indexOf('stop_lon');
    final codeIndex = indexOf('stop_code');

    if (idIndex < 0 || nameIndex < 0 || latIndex < 0 || lonIndex < 0) {
      throw const FormatException('GTFS stops.txt is missing required columns.');
    }

    final parsed = <GtfsStop>[];
    for (final row in rows.skip(1)) {
      if (row.length <= [idIndex, nameIndex, latIndex, lonIndex].reduce((a, b) => a > b ? a : b)) {
        continue;
      }

      final id = row[idIndex].toString().trim();
      final name = row[nameIndex].toString().trim();
      final lat = double.tryParse(row[latIndex].toString().trim());
      final lon = double.tryParse(row[lonIndex].toString().trim());

      if (id.isEmpty || name.isEmpty || lat == null || lon == null) continue;
      if (lat < -90 || lat > 90 || lon < -180 || lon > 180) continue;

      parsed.add(
        GtfsStop(
          stopId: id,
          stopName: name,
          latitude: lat,
          longitude: lon,
          stopCode: codeIndex >= 0 && row.length > codeIndex
              ? row[codeIndex].toString().trim()
              : null,
        ),
      );
    }
    return parsed;
  }
}
