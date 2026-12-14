import 'package:gtfs_realtime_bindings/gtfs_realtime_bindings.dart';
import 'package:http/http.dart' as http;

/// Reads Sofia Traffic's public GTFS-Realtime protobuf feeds.
/// Predictions and coordinates are only shown when they are present in the
/// upstream feed; this service does not invent GPS locations or arrival times.
class GtfsRealtimeService {
  static const vehiclePositionsUrl =
      'https://gtfs.sofiatraffic.bg/api/v1/vehicle-positions';
  static const tripUpdatesUrl =
      'https://gtfs.sofiatraffic.bg/api/v1/trip-updates';
  static const alertsUrl = 'https://gtfs.sofiatraffic.bg/api/v1/alerts';

  Future<FeedMessage> _fetchFeed(String url) async {
    final response = await http
        .get(Uri.parse(url), headers: const {'Accept': 'application/x-protobuf'})
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('GTFS-RT request failed: HTTP ${response.statusCode}');
    }
    return FeedMessage.fromBuffer(response.bodyBytes);
  }

  Future<List<RealtimeVehicle>> fetchVehicles() async {
    final feed = await _fetchFeed(vehiclePositionsUrl);
    final vehicles = <RealtimeVehicle>[];
    for (final entity in feed.entity) {
      if (!entity.hasVehicle()) continue;
      final vehicle = entity.vehicle;
      if (!vehicle.hasPosition()) continue;
      final tripId = vehicle.hasTrip() && vehicle.trip.hasTripId()
          ? vehicle.trip.tripId
          : null;
      final routeId = vehicle.hasTrip() && vehicle.trip.hasRouteId()
          ? vehicle.trip.routeId
          : null;
      final vehicleId = vehicle.hasVehicle() && vehicle.vehicle.hasId()
          ? vehicle.vehicle.id
          : entity.id;
      vehicles.add(RealtimeVehicle(
        id: vehicleId,
        tripId: tripId,
        routeId: routeId,
        latitude: vehicle.position.latitude,
        longitude: vehicle.position.longitude,
        bearing: vehicle.position.hasBearing() ? vehicle.position.bearing : null,
        speedMetersPerSecond:
            vehicle.position.hasSpeed() ? vehicle.position.speed : null,
        timestamp: vehicle.hasTimestamp()
            ? DateTime.fromMillisecondsSinceEpoch(
                vehicle.timestamp.toInt() * 1000,
                isUtc: true,
              )
            : null,
      ));
    }
    return vehicles;
  }

  Future<List<RealtimeArrivalPrediction>> fetchTripUpdates() async {
    final feed = await _fetchFeed(tripUpdatesUrl);
    final predictions = <RealtimeArrivalPrediction>[];
    for (final entity in feed.entity) {
      if (!entity.hasTripUpdate()) continue;
      final update = entity.tripUpdate;
      final tripId = update.hasTrip() && update.trip.hasTripId()
          ? update.trip.tripId
          : null;
      final routeId = update.hasTrip() && update.trip.hasRouteId()
          ? update.trip.routeId
          : null;
      for (final stopUpdate in update.stopTimeUpdate) {
        final stopId = stopUpdate.hasStopId() ? stopUpdate.stopId : null;
        final stopSequence =
            stopUpdate.hasStopSequence() ? stopUpdate.stopSequence : null;
        final arrivalTime = stopUpdate.hasArrival() &&
                stopUpdate.arrival.hasTime()
            ? DateTime.fromMillisecondsSinceEpoch(
                stopUpdate.arrival.time.toInt() * 1000,
                isUtc: true,
              )
            : null;
        final departureTime = stopUpdate.hasDeparture() &&
                stopUpdate.departure.hasTime()
            ? DateTime.fromMillisecondsSinceEpoch(
                stopUpdate.departure.time.toInt() * 1000,
                isUtc: true,
              )
            : null;
        final arrivalDelay = stopUpdate.hasArrival() &&
                stopUpdate.arrival.hasDelay()
            ? stopUpdate.arrival.delay
            : null;
        final departureDelay = stopUpdate.hasDeparture() &&
                stopUpdate.departure.hasDelay()
            ? stopUpdate.departure.delay
            : null;
        if (stopId == null &&
            stopSequence == null &&
            arrivalTime == null &&
            departureTime == null &&
            arrivalDelay == null &&
            departureDelay == null) {
          continue;
        }
        predictions.add(RealtimeArrivalPrediction(
          tripId: tripId,
          routeId: routeId,
          stopId: stopId,
          stopSequence: stopSequence,
          arrivalTimeUtc: arrivalTime,
          departureTimeUtc: departureTime,
          arrivalDelaySeconds: arrivalDelay,
          departureDelaySeconds: departureDelay,
        ));
      }
    }
    return predictions;
  }

  Future<FeedMessage> fetchAlertsFeed() => _fetchFeed(alertsUrl);
}

class RealtimeVehicle {
  const RealtimeVehicle({
    required this.id,
    this.tripId,
    this.routeId,
    required this.latitude,
    required this.longitude,
    this.bearing,
    this.speedMetersPerSecond,
    this.timestamp,
  });

  final String id;
  final String? tripId;
  final String? routeId;
  final double latitude;
  final double longitude;
  final double? bearing;
  final double? speedMetersPerSecond;
  final DateTime? timestamp;
}

class RealtimeArrivalPrediction {
  const RealtimeArrivalPrediction({
    this.tripId,
    this.routeId,
    this.stopId,
    this.stopSequence,
    this.arrivalTimeUtc,
    this.departureTimeUtc,
    this.arrivalDelaySeconds,
    this.departureDelaySeconds,
  });

  final String? tripId;
  final String? routeId;
  final String? stopId;
  final int? stopSequence;
  final DateTime? arrivalTimeUtc;
  final DateTime? departureTimeUtc;
  final int? arrivalDelaySeconds;
  final int? departureDelaySeconds;
}
