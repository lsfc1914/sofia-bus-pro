import 'package:csv/csv.dart';

class GtfsTrip {
  const GtfsTrip({required this.tripId, required this.routeId, this.headsign});
  final String tripId;
  final String routeId;
  final String? headsign;

  static List<GtfsTrip> parseCsv(String text) {
    final rows = const CsvToListConverter(eol: '\n').convert(text);
    if (rows.isEmpty) return const [];
    final headers = rows.first.map((v) => v.toString().trim()).toList();
    int idx(String key) => headers.indexOf(key);
    final route = idx('route_id'), trip = idx('trip_id'), headsign = idx('trip_headsign');
    if (route < 0 || trip < 0) throw const FormatException('GTFS trips.txt missing required columns');
    final result = <GtfsTrip>[];
    for (final row in rows.skip(1)) {
      if (row.length <= route || row.length <= trip) continue;
      final routeId = row[route].toString().trim();
      final tripId = row[trip].toString().trim();
      if (routeId.isEmpty || tripId.isEmpty) continue;
      result.add(GtfsTrip(tripId: tripId, routeId: routeId,
        headsign: headsign >= 0 && row.length > headsign ? row[headsign].toString().trim() : null));
    }
    return result;
  }
}