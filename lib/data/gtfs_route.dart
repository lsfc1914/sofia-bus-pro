import 'package:csv/csv.dart';

class GtfsRoute {
  const GtfsRoute({
    required this.routeId,
    required this.shortName,
    required this.longName,
    required this.routeType,
    this.color,
    this.textColor,
  });

  final String routeId;
  final String shortName;
  final String longName;
  final int routeType;
  final String? color;
  final String? textColor;

  String get modeName {
    switch (routeType) {
      case 0: return 'Трамвай';
      case 1: return 'Метро';
      case 2: return 'Влак';
      case 3: return 'Автобус';
      case 4: return 'Ферибот';
      case 11: return 'Тролейбус';
      case 12: return 'Монорелса';
      default: return 'Друг транспорт';
    }
  }

  static List<GtfsRoute> parseRoutesCsv(String csvText) {
    final rows = const CsvToListConverter(eol: '\n').convert(csvText);
    if (rows.isEmpty) return const [];
    final headers = rows.first.map((v) => v.toString().trim()).toList();
    int idx(String field) => headers.indexOf(field);
    final idI = idx('route_id');
    final shortI = idx('route_short_name');
    final longI = idx('route_long_name');
    final typeI = idx('route_type');
    final colorI = idx('route_color');
    final textI = idx('route_text_color');
    if ([idI, shortI, longI, typeI].any((i) => i < 0)) {
      throw const FormatException('GTFS routes.txt missing required columns');
    }
    final result = <GtfsRoute>[];
    for (final row in rows.skip(1)) {
      if (row.length <= typeI) continue;
      final id = row[idI].toString().trim();
      final shortName = row[shortI].toString().trim();
      final longName = row[longI].toString().trim();
      final type = int.tryParse(row[typeI].toString().trim());
      if (id.isEmpty || type == null) continue;
      result.add(GtfsRoute(
        routeId: id,
        shortName: shortName,
        longName: longName,
        routeType: type,
        color: colorI >= 0 && row.length > colorI
            ? row[colorI].toString().trim() : null,
        textColor: textI >= 0 && row.length > textI
            ? row[textI].toString().trim() : null,
      ));
    }
    return result;
  }
}
