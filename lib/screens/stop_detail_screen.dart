import 'dart:async';
import 'package:flutter/material.dart';
import '../data/gtfs_stop.dart';
import '../data/gtfs_stop_time.dart';
import '../data/gtfs_trip.dart';
import '../data/gtfs_route.dart';
import '../data/gtfs_service.dart';
import '../data/favorites_store.dart';
import '../services/bus_notification_service.dart';

class StopDetailScreen extends StatefulWidget {
  const StopDetailScreen({super.key, required this.stop});
  final GtfsStop stop;
  @override
  State<StopDetailScreen> createState() => _StopDetailScreenState();
}

class _StopDetailScreenState extends State<StopDetailScreen> {
  late Future<_StopSchedule> _future;
  final _service = GtfsService();
  Timer? _arrivalRefreshTimer;
  bool _isFavorite = false;
  bool _arrivalRefreshInProgress = false;
  @override
  void initState() {
    super.initState();
    _future = _load();
    _loadFavoriteState();
    _arrivalRefreshTimer = Timer.periodic(const Duration(seconds: 30), (_) => _refreshArrivals());
  }

  Future<void> _loadFavoriteState() async {
    final saved = await FavoritesStore.contains(widget.stop.stopId);
    if (mounted) setState(() => _isFavorite = saved);
  }

  Future<void> _toggleFavorite() async {
    if (_isFavorite) {
      await FavoritesStore.remove(widget.stop.stopId);
    } else {
      await FavoritesStore.add(widget.stop);
      await BusNotificationService.instance.requestPermission();
    }
    if (!mounted) return;
    setState(() => _isFavorite = !_isFavorite);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(_isFavorite
          ? 'Спирката е добавена в Любими. Ще получаваш известие при автобус на до 300 м.'
          : 'Спирката е премахната от Любими.'),
    ));
  }

  Future<void> _refreshArrivals() async {
    if (!mounted || _arrivalRefreshInProgress) return;
    _arrivalRefreshInProgress = true;
    try {
      final arrivals = await _service.fetchRealtimeArrivals(widget.stop.stopId);
      if (!mounted) return;
      setState(() {
        _future = _future.then((current) => current.copyWith(realtimeArrivals: arrivals));
      });
    } catch (_) {
      // Keep the last known arrivals if the realtime feed is temporarily unavailable.
    } finally {
      _arrivalRefreshInProgress = false;
    }
  }

  @override
  void dispose() {
    _arrivalRefreshTimer?.cancel();
    super.dispose();
  }
  Future<_StopSchedule> _load() async {
    final values = await Future.wait([
      _service.fetchStopTimes(), _service.fetchTrips(), _service.fetchRoutes(),
      _service.fetchRealtimeArrivals(widget.stop.stopId).catchError((_) => <String, int>{})
    ]);
    return _StopSchedule(
      times: values[0] as List<GtfsStopTime>,
      trips: {for (final trip in values[1] as List<GtfsTrip>) trip.tripId: trip},
      routes: {for (final route in values[2] as List<GtfsRoute>) route.routeId: route},
      realtimeArrivals: values[3] as Map<String, int>,
    );
  }
  int? _minutesOfDay(String value) {
    final parts = value.split(':');
    if (parts.length != 3) return null;
    final hours = int.tryParse(parts[0]);
    final minutes = int.tryParse(parts[1]);
    if (hours == null || minutes == null) return null;
    return hours * 60 + minutes;
  }

  String _time(String value) {
    final parts = value.split(':');
    if (parts.length != 3) return value;
    return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.stop.stopName),
      backgroundColor: const Color(0xFF176B54), foregroundColor: Colors.white,
      actions: [
        IconButton(
          tooltip: _isFavorite ? 'Премахни от любими' : 'Добави в любими и включи известия',
          onPressed: _toggleFavorite,
          icon: Icon(_isFavorite ? Icons.star_rounded : Icons.star_outline_rounded),
        ),
        IconButton(onPressed: () => setState(() => _future = _load()),
          icon: const Icon(Icons.refresh_rounded)),
      ]),
    body: FutureBuilder<_StopSchedule>(future: _future, builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
      if (snapshot.hasError) return Center(child: Padding(padding: const EdgeInsets.all(24),
        child: Text('Не успях да заредя разписанието. Провери интернет.\n${snapshot.error}',textAlign: TextAlign.center)));
      final data = snapshot.data!;
      final now = DateTime.now();
      final nowMinutes = now.hour * 60 + now.minute;
      final rows = data.times.where((t) {
        if (t.stopId != widget.stop.stopId) return false;
        final realtimeEpoch = data.realtimeArrivals[t.tripId];
        if (realtimeEpoch != null) {
          return DateTime.fromMillisecondsSinceEpoch(realtimeEpoch * 1000).isAfter(now.subtract(const Duration(minutes: 1)));
        }
        final scheduledMinutes = _minutesOfDay(t.departureTime);
        return scheduledMinutes != null && scheduledMinutes >= nowMinutes;
      }).toList()
        ..sort((a,b) {
          DateTime sortTime(GtfsStopTime item) {
            final epoch = data.realtimeArrivals[item.tripId];
            if (epoch != null) return DateTime.fromMillisecondsSinceEpoch(epoch * 1000);
            final parts = item.departureTime.split(':').map((v) => int.tryParse(v) ?? 0).toList();
            return DateTime(now.year, now.month, now.day).add(Duration(
              hours: parts.isNotEmpty ? parts[0] : 0,
              minutes: parts.length > 1 ? parts[1] : 0,
              seconds: parts.length > 2 ? parts[2] : 0,
            ));
          }
          return sortTime(a).compareTo(sortTime(b));
        });
      final upcomingRows = rows.take(30).toList();
      return Column(children: [
        Container(width: double.infinity,padding: const EdgeInsets.all(16),color: const Color(0xFFE7F0EA),
          child: Text('Код на спирката: ${widget.stop.stopCode ?? widget.stop.stopId}\nРеално време, когато има налични данни; иначе планово GTFS',
            style: const TextStyle(fontWeight: FontWeight.w600))),
        if (upcomingRows.isEmpty) const Expanded(child: Center(child: Text('Няма времена за тази спирка в GTFS.')))
        else Expanded(child: ListView.separated(itemCount: upcomingRows.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context,index) {
            final row=upcomingRows[index]; final trip=data.trips[row.tripId]; final route=trip==null?null:data.routes[trip.routeId];
            final line=(route?.shortName.isNotEmpty==true)?route!.shortName:(route?.longName.isNotEmpty==true?route!.longName:'Курс');
            final destination=(trip?.headsign?.isNotEmpty==true)?trip!.headsign:row.headsign;
            Color color=const Color(0xFF176B54);
            final hex=route?.color;
            if(hex!=null && RegExp(r'^[0-9A-Fa-f]{6}$').hasMatch(hex)) color=Color(int.parse('FF$hex',radix:16));
            final realtimeEpoch = data.realtimeArrivals[row.tripId];
            final realtimeAt = realtimeEpoch == null
                ? null
                : DateTime.fromMillisecondsSinceEpoch(realtimeEpoch * 1000);
            final minutes = realtimeAt == null ? null : (realtimeAt.difference(DateTime.now()).inSeconds / 60).ceil();
            final isRealtime = realtimeAt != null;
            final arrivalLabel = isRealtime
                ? (minutes! <= 0 ? 'Сега' : 'след $minutes мин.')
                : _time(row.departureTime);
            final arrivalColor = isRealtime && minutes != null
                ? (minutes <= 2
                    ? const Color(0xFF2E7D32)
                    : minutes <= 5
                        ? const Color(0xFFEF6C00)
                        : const Color(0xFF1565C0))
                : const Color(0xFF546E7A);
            final arrivalBackground = isRealtime && minutes != null
                ? (minutes <= 2
                    ? const Color(0xFFE8F5E9)
                    : minutes <= 5
                        ? const Color(0xFFFFF3E0)
                        : const Color(0xFFE3F2FD))
                : const Color(0xFFF1F3F4);
            return ListTile(
              leading: CircleAvatar(backgroundColor:color,child:Text(line,style:const TextStyle(color:Colors.white,fontWeight:FontWeight.bold))),
              title: Align(alignment: Alignment.centerLeft, child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: arrivalBackground,
                  borderRadius: BorderRadius.circular(10)),
                child: Text(arrivalLabel,style:TextStyle(fontWeight:FontWeight.w800,color:arrivalColor)))),
              subtitle: Text('${route?.modeName ?? 'Транспорт'}${destination==null||destination.isEmpty?'':' • Посока: $destination'}${isRealtime ? ' • В реално време' : ' • По разписание'}'),
              trailing: Text(line,style:const TextStyle(fontWeight:FontWeight.w700)),
            );
          })),
      ]);
    }),
  );
}
class _StopSchedule {
  const _StopSchedule({required this.times,required this.trips,required this.routes,required this.realtimeArrivals});
  _StopSchedule copyWith({Map<String,int>? realtimeArrivals}) => _StopSchedule(
    times: times, trips: trips, routes: routes,
    realtimeArrivals: realtimeArrivals ?? this.realtimeArrivals,
  );
  final List<GtfsStopTime> times;
  final Map<String,GtfsTrip> trips;
  final Map<String,GtfsRoute> routes;
  final Map<String,int> realtimeArrivals;
}