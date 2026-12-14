import 'package:flutter/material.dart';
import '../data/gtfs_route.dart';
import '../data/gtfs_service.dart';

class RoutesScreen extends StatefulWidget {
  const RoutesScreen({super.key});
  @override
  State<RoutesScreen> createState() => _RoutesScreenState();
}

class _RoutesScreenState extends State<RoutesScreen> {
  final service = GtfsService();
  late Future<List<GtfsRoute>> future;
  String filter = 'Всички';

  @override
  void initState() {
    super.initState();
    future = service.fetchRoutes();
  }

  String groupFor(GtfsRoute route) {
    switch (route.routeType) {
      case 0: return 'Трамвай';
      case 1: return 'Метро';
      case 3: return 'Автобус';
      case 11: return 'Тролейбус';
      default: return 'Други';
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Транспортни линии'),
      actions: [IconButton(onPressed: () => setState(() => future = service.fetchRoutes()),
        icon: const Icon(Icons.refresh_rounded))]),
    body: FutureBuilder<List<GtfsRoute>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Padding(padding: const EdgeInsets.all(24),
            child: Text('Неуспешно зареждане на линиите. Провери интернет и опитай отново.\n${snapshot.error}',
              textAlign: TextAlign.center)));
        }
        final all = snapshot.data ?? const <GtfsRoute>[];
        final visible = all.where((route) => filter == 'Всички' || groupFor(route) == filter).toList()
          ..sort((a,b) => a.shortName.toLowerCase().compareTo(b.shortName.toLowerCase()));
        return Column(children: [
          Padding(padding: const EdgeInsets.all(12),
            child: DropdownButtonFormField<String>(
              value: filter,
              decoration: const InputDecoration(labelText: 'Вид транспорт', border: OutlineInputBorder()),
              items: const ['Всички','Автобус','Трамвай','Тролейбус','Метро','Други']
                .map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
              onChanged: (value) => setState(() => filter = value ?? 'Всички'),
            )),
          Padding(padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Align(alignment: Alignment.centerLeft,
              child: Text('Линии: ${visible.length}', style: const TextStyle(fontWeight: FontWeight.w700)))),
          Expanded(child: ListView.separated(
            itemCount: visible.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final route = visible[index];
              final colorHex = route.color;
              Color badgeColor = const Color(0xFF176B54);
              if (colorHex != null && RegExp(r'^[0-9A-Fa-f]{6}$').hasMatch(colorHex)) {
                badgeColor = Color(int.parse('FF$colorHex', radix: 16));
              }
              return ListTile(
                leading: CircleAvatar(backgroundColor: badgeColor,
                  child: Text(route.shortName.isEmpty ? '?' : route.shortName,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                title: Text(route.longName.isEmpty ? route.modeName : route.longName,
                  maxLines: 2, overflow: TextOverflow.ellipsis),
                subtitle: Text(route.modeName),
                trailing: const Icon(Icons.chevron_right_rounded),
              );
            },
          )),
        ]);
      },
    ),
  );
}
