import 'package:flutter_test/flutter_test.dart';
import 'package:sofia_bus_pro/data/gtfs_route.dart';

void main() {
  test('parses GTFS routes and maps vehicle types', () {
    const csv = 'route_id,route_short_name,route_long_name,route_type,route_color,route_text_color\n'
        'b1,1,Център - квартал,3,176B54,FFFFFF\n'
        'm1,M1,Метро линия,1,FFCC00,000000\n'
        't1,5,Трамвайна линия,0,CC0000,FFFFFF\n'
        'tb1,2,Тролейбусна линия,11,009999,FFFFFF';
    final routes = GtfsRoute.parseRoutesCsv(csv);
    expect(routes, hasLength(4));
    expect(routes[0].modeName, 'Автобус');
    expect(routes[1].modeName, 'Метро');
    expect(routes[2].modeName, 'Трамвай');
    expect(routes[3].modeName, 'Тролейбус');
  });
}
