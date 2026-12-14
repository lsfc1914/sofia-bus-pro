import 'package:flutter/material.dart';
import '../data/favorites_store.dart';
import '../data/gtfs_stop.dart';
import '../screens/stop_detail_screen.dart';

class HomeFavoriteStops extends StatefulWidget {
  const HomeFavoriteStops({super.key});
  @override
  State<HomeFavoriteStops> createState() => _HomeFavoriteStopsState();
}

class _HomeFavoriteStopsState extends State<HomeFavoriteStops> {
  late Future<List<GtfsStop>> _future;

  @override
  void initState() {
    super.initState();
    _future = FavoritesStore.load();
  }

  Future<void> _reload() async {
    setState(() => _future = FavoritesStore.load());
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<GtfsStop>>(
    future: _future,
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.waiting) {
        return const Center(child: Padding(
          padding: EdgeInsets.all(16), child: CircularProgressIndicator()));
      }
      final stops = snapshot.data ?? const <GtfsStop>[];
      if (stops.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE5ECE8))),
          child: const Row(children: [
            Icon(Icons.star_outline_rounded, color: Color(0xFF176B54)),
            SizedBox(width: 12),
            Expanded(child: Text('Добави спирка за бърз достъп от картата.')),
            Icon(Icons.chevron_right_rounded),
          ]),
        );
      }
      return SizedBox(height: 112, child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: stops.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final stop = stops[index];
          return SizedBox(width: 220, child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => StopDetailScreen(stop: stop),
              )).then((_) => _reload()),
              child: Padding(padding: const EdgeInsets.all(14),
                child: Row(children: [
                  const Icon(Icons.location_on_rounded,
                    color: Color(0xFF176B54), size: 28),
                  const SizedBox(width: 10),
                  Expanded(child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(stop.stopName, maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text('Код: ${stop.stopCode ?? stop.stopId}',
                        style: const TextStyle(color: Colors.black54, fontSize: 12)),
                    ],
                  )),
                ]),
              ),
            ),
          ));
        },
      ));
    },
  );
}
