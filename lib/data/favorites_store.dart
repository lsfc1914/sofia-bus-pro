import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'gtfs_stop.dart';

class FavoritesStore {
  static const _key = 'favorite_stops_v1';
  static Future<List<GtfsStop>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final values = prefs.getStringList(_key) ?? const <String>[];
    return values.map((value) {
      final item = jsonDecode(value) as Map<String, dynamic>;
      return GtfsStop(
        stopId: item['stopId'] as String,
        stopName: item['stopName'] as String,
        latitude: (item['latitude'] as num).toDouble(),
        longitude: (item['longitude'] as num).toDouble(),
        stopCode: item['stopCode'] as String?,
      );
    }).toList();
  }
  static Future<bool> contains(String stopId) async =>
      (await load()).any((stop) => stop.stopId == stopId);
  static Future<void> add(GtfsStop stop) async {
    final stops = await load();
    if (stops.any((item) => item.stopId == stop.stopId)) return;
    stops.add(stop);
    await _save(stops);
  }
  static Future<void> remove(String stopId) async {
    final stops = await load();
    stops.removeWhere((item) => item.stopId == stopId);
    await _save(stops);
  }
  static Future<void> _save(List<GtfsStop> stops) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, stops.map((stop) => jsonEncode({
      'stopId': stop.stopId, 'stopName': stop.stopName,
      'latitude': stop.latitude, 'longitude': stop.longitude,
      'stopCode': stop.stopCode,
    })).toList());
  }
  static Future<bool> canAlert(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final last = prefs.getInt('alert_' + key) ?? 0;
    return DateTime.now().millisecondsSinceEpoch - last > 10 * 60 * 1000;
  }
  static Future<double?> previousDistance(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble('distance_' + key);
  }
  static Future<void> saveDistance(String key, double meters) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('distance_' + key, meters);
  }
  static Future<void> markAlerted(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('alert_' + key, DateTime.now().millisecondsSinceEpoch);
  }
}
