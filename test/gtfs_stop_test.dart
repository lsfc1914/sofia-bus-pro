import 'package:flutter_test/flutter_test.dart';
import 'package:sofia_bus_pro/data/gtfs_stop.dart';

void main() {
  test('parses valid GTFS stop rows', () {
    const csv = 'stop_id,stop_code,stop_name,stop_lat,stop_lon\n'
        '100,100,Орлов мост,42.6859,23. મૂ';
    // Keep coordinates valid and numeric.
    const validCsv = 'stop_id,stop_code,stop_name,stop_lat,stop_lon\n'
        '100,100,Орлов мост,42.6859,23.3342\n'
        'bad,,Missing coords,,';
    final stops = GtfsStop.parseStopsCsv(validCsv);
    expect(stops, hasLength(1));
    expect(stops.first.stopId, '100');
    expect(stops.first.stopName, 'Орлов мост');
    expect(stops.first.latitude, 42.6859);
    expect(stops.first.longitude, 23.3342);
  });

  test('throws when required GTFS columns are missing', () {
    expect(
      () => GtfsStop.parseStopsCsv('stop_id,stop_name\n1,Name'),
      throwsFormatException,
    );
  });
}
