import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'data/favorites_store.dart';
import 'data/gtfs_service.dart';
import 'services/bus_notification_service.dart';
import 'screens/map_screen.dart';
import 'screens/routes_screen.dart';
import 'screens/favorites_screen.dart';
import 'widgets/home_favorite_stops.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await BusNotificationService.instance.initialize();
  runApp(const SofiaBusProApp());
}

class SofiaBusProApp extends StatelessWidget {
  const SofiaBusProApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Sofia Bus Pro',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF174B38), brightness: Brightness.light),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF3F6F4),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF10251F),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 0.2),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF10251F),
        indicatorColor: const Color(0xFF28513E),
        elevation: 8,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) => TextStyle(
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected) ? FontWeight.w800 : FontWeight.w500,
          color: states.contains(WidgetState.selected) ? const Color(0xFFB7F36B) : const Color(0xFFB7C7BD),
        )),
        iconTheme: WidgetStateProperty.resolveWith((states) => IconThemeData(
          color: states.contains(WidgetState.selected) ? const Color(0xFFB7F36B) : const Color(0xFFB7C7BD),
          size: 22,
        )),
      ),
    ),
    home: const HomeScreen(),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int index = 0;
  String _pendingSearch = '';
  Timer? _alertTimer;
  bool _checkingAlerts = false;
  final GtfsService _gtfsService = GtfsService();

  @override
  void initState() {
    super.initState();
    _alertTimer = Timer.periodic(const Duration(seconds: 30), (_) => _checkFavoriteStopAlerts());
  }

  @override
  void dispose() {
    _alertTimer?.cancel();
    super.dispose();
  }

  Future<void> _checkFavoriteStopAlerts() async {
    if (_checkingAlerts) return;
    _checkingAlerts = true;
    try {
      final favorites = await FavoritesStore.load();
      if (favorites.isEmpty) return;
      final vehicles = await _gtfsService.fetchLiveVehicles();
      final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      for (final stop in favorites) {
        for (final vehicle in vehicles) {
          if (vehicle.timestamp == null || now - vehicle.timestamp! > 180) continue;
          final dLat = (vehicle.latitude - stop.latitude) * math.pi / 180;
          final dLon = (vehicle.longitude - stop.longitude) * math.pi / 180;
          final lat1 = stop.latitude * math.pi / 180;
          final lat2 = vehicle.latitude * math.pi / 180;
          final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
              math.cos(lat1) * math.cos(lat2) *
              math.sin(dLon / 2) * math.sin(dLon / 2);
          final distance = 6371000 * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
          final vehicleKey = vehicle.vehicleId ?? vehicle.tripId ?? vehicle.routeId ?? 'vehicle';
          final alertKey = stop.stopId + '_' + vehicleKey;
          final previousDistance = await FavoritesStore.previousDistance(alertKey);
          await FavoritesStore.saveDistance(alertKey, distance);
          if (distance > 300) continue;
          if (previousDistance != null && distance > previousDistance - 15) continue;
          if (!await FavoritesStore.canAlert(alertKey)) continue;
          await FavoritesStore.markAlerted(alertKey);
          await BusNotificationService.instance.showApproaching(
            id: alertKey.hashCode & 0x7fffffff,
            line: vehicle.routeId ?? 'градски транспорт',
            stopName: stop.stopName,
            distanceMeters: distance.round(),
          );
        }
      }
    } catch (_) {
      // Retry on the next cycle if the realtime feed is unavailable.
    } finally {
      _checkingAlerts = false;
    }
  }
  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _HomeTab(openMap: () => setState(() { _pendingSearch = ''; index = 1; }),
        search: (query) => setState(() { _pendingSearch = query; index = 1; }),
        openRoutes: () => setState(() => index = 2)),
      MapScreen(initialSearch: _pendingSearch),
      const RoutesScreen(),
      const FavoritesScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded), label: 'Начало'),
          NavigationDestination(icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map_rounded), label: 'Карта'),
          NavigationDestination(icon: Icon(Icons.schedule_rounded),
            label: 'Разписания'),
          NavigationDestination(icon: Icon(Icons.star_outline_rounded),
            selectedIcon: Icon(Icons.star_rounded), label: 'Любими'),
        ],
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.openMap, required this.search, required this.openRoutes});
  final VoidCallback openMap;
  final ValueChanged<String> search;
  final VoidCallback openRoutes;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sofia Bus Pro',
      style: TextStyle(fontWeight: FontWeight.w800)),
      actions: [IconButton(tooltip: 'Известия', onPressed: () {},
        icon: const Icon(Icons.notifications_none_rounded))]),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF174B38), Color(0xFF10251F)]),
          borderRadius: BorderRadius.circular(26),
          boxShadow: const [BoxShadow(color: Color(0x2210241F), blurRadius: 18, offset: Offset(0, 8))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Здравей! 👋', style: TextStyle(color: Colors.white70)),
            SizedBox(height: 8),
            Text('Накъде пътуваш?', style: TextStyle(color: Colors.white,
              fontSize: 25, fontWeight: FontWeight.bold)),
            SizedBox(height: 18),
            _SearchBox(onSearch: search, onTap: openMap),
          ])),
      const SizedBox(height: 24),
      const _Header('Бърз достъп'),
      const SizedBox(height: 12),
      Row(children: [
        Expanded(child: _ActionCard(icon: Icons.map_outlined, title: 'Карта',
          subtitle: 'Спирки и линии', onTap: openMap)),
        const SizedBox(width: 12),
        Expanded(child: _ActionCard(icon: Icons.route_rounded,
          title: 'Маршрути', subtitle: 'Път от А до Б', onTap: openRoutes)),
      ]),
      const SizedBox(height: 24),
      const _Header('Любими спирки'),
      const SizedBox(height: 12),
      const HomeFavoriteStops(),
      const SizedBox(height: 24),
      const _Header('Транспорт в София'),
      const SizedBox(height: 12),
      InkWell(onTap: openMap, borderRadius: BorderRadius.circular(20),
        child: Container(height: 150,
          decoration: BoxDecoration(color: const Color(0xFFE2ECE6),
            borderRadius: BorderRadius.circular(20)),
          child: const Center(child: Column(mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.location_on_outlined, size: 38,
                color: Color(0xFF176B54)),
              SizedBox(height: 8),
              Text('Отвори картата със спирките',
                style: TextStyle(fontWeight: FontWeight.w600)),
            ])))),
    ]),
  );
}

class _SearchBox extends StatefulWidget {
  const _SearchBox({required this.onSearch, required this.onTap});
  final ValueChanged<String> onSearch;
  final VoidCallback onTap;
  @override
  State<_SearchBox> createState() => _SearchBoxState();
}

class _SearchBoxState extends State<_SearchBox> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() => widget.onSearch(_controller.text.trim());

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: BoxDecoration(color: Colors.white,
      borderRadius: BorderRadius.circular(16)),
    child: Row(children: [
      IconButton(
        tooltip: 'Търси на картата',
        onPressed: _submit,
        icon: const Icon(Icons.search_rounded, color: Color(0xFF176B54)),
      ),
      Expanded(child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => _submit(),
        onTap: widget.onTap,
        decoration: const InputDecoration(
          hintText: 'Спирка, линия или адрес',
          border: InputBorder.none,
          isDense: true,
        ),
      )),
      if (_controller.text.isNotEmpty)
        IconButton(
          tooltip: 'Изчисти',
          onPressed: () => setState(() => _controller.clear()),
          icon: const Icon(Icons.close_rounded),
        ),
    ]),
  );
}

class _Header extends StatelessWidget {
  const _Header(this.title);
  final String title;
  @override
  Widget build(BuildContext context) => Text(title,
    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800));
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.icon, required this.title,
    required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Container(padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5ECE8))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, size: 28, color: const Color(0xFF176B54)),
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: Colors.black54,
          fontSize: 12)),
      ])),
  );
}
