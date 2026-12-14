import 'package:csv/csv.dart';

class GtfsStopTime {
  const GtfsStopTime({
    required this.tripId,
    required this.stopId,
    required this.arrivalTime,
    required this.departureTime,
    required this.stopSequence,
    this.headsign,
  });

  final String tripId;
  final String stopId;
  final String arrivalTime;
  final String departureTime;
  final int stopSequence;
  final String? headsign;

  static List<GtfsStopTime> parseCsv(String text) {
    final rows = const CsvToListConverter(eol: '\n').convert(text);
    if (rows.isEmpty) return const [];
    final headers = rows.first.map((v) => v.toString().trim()).toList();
    int idx(String key) => headers.indexOf(key);
    final trip = idx('trip_id'), stop = idx('stop_id');
    final arrival = idx('arrival_time'), departure = idx('departure_time');
    final sequence = idx('stop_sequence'), headsign = idx('stop_headsign');
    if ([trip, stop, arrival, departure, sequence].any((i) => i < 0)) {
      throw const FormatException('GTFS stop_times.txt missing required columns');
    }
    final result = <GtfsStopTime>[];
    for (final row in rows.skip(1)) {
      final max = [trip, stop, arrival, departure, sequence].reduce((a,b) => a>b?a:b);
      if (row.length <= max) continue;
      final tripId = row[trip].toString().trim();
      final stopId = row[stop].toString().trim();
      final arr = row[arrival].toString().trim();
      final dep = row[departure].toString().trim();
      final seq = int.tryParse(row[sequence].toString().trim());
      if (tripId.isEmpty || stopId.isEmpty || seq == null) continue;
      result.add(GtfsStopTime(tripId: tripId, stopId: stopId,
        arrivalTime: arr, departureTime: dep, stopSequence: seq,
        headsign: headsign >= 0 && row.length > headsign ? row[headsign].toString().trim() : null));
    }
    return result;
  }
}
