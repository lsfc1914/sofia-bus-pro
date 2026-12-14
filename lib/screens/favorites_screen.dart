import 'package:flutter/material.dart';
import '../data/favorites_store.dart';
import '../data/gtfs_stop.dart';
import 'stop_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}
class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<List<GtfsStop>> _future;
  @override
  void initState() {
    super.initState();
    _future = FavoritesStore.load();
  }
  Future<void> _reload() async {
    setState(() => _future = FavoritesStore.load());
  }
  Future<void> _remove(GtfsStop stop) async {
    await FavoritesStore.remove(stop.stopId);
    await _reload();
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Любими спирки')),
    body: FutureBuilder<List<GtfsStop>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final stops = snapshot.data ?? const <GtfsStop>[];
        if (stops.isEmpty) {
          return const Center(child: Padding(
            padding: EdgeInsets.all(28),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.star_outline_rounded, size: 54, color: Color(0xFF176B54)),
              SizedBox(height: 12),
              Text('Все още нямаш любими спирки.', textAlign: TextAlign.center,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
              SizedBox(height: 8),
              Text('Отвори спирка от картата и натисни звездата, за да получаваш известия.',
                textAlign: TextAlign.center),
            ]),
          ));
        }
        return RefreshIndicator(
          onRefresh: _reload,
          child: ListView.separated(
            itemCount: stops.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final stop = stops[index];
              return ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFE7F0EA),
                  child: Icon(Icons.location_on_rounded, color: Color(0xFF176B54)),
                ),
                title: Text(stop.stopName),
                subtitle: Text('Код: ' + (stop.stopCode ?? stop.stopId) + ' • Известия при приближаване'),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => StopDetailScreen(stop: stop),
                )).then((_) => _reload()),
                trailing: IconButton(
                  tooltip: 'Премахни от любими',
                  icon: const Icon(Icons.star_rounded, color: Color(0xFF176B54)),
                  onPressed: () => _remove(stop),
                ),
              );
            },
          ),
        );
      },
    ),
  );
}
