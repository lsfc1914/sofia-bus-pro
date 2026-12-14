import 'package:flutter/material.dart';
import 'screens/map_screen.dart';\nimport 'screens/routes_screen.dart';

void main() => runApp(const SofiaBusProApp());

class SofiaBusProApp extends StatelessWidget {
  const SofiaBusProApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Sofia Bus Pro',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B54)),
      useMaterial3: true,
      scaffoldBackgroundColor: const Color(0xFFF4F7F5),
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
  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _HomeTab(openMap: () => setState(() => index = 1),
        openRoutes: () => setState(() => index = 2)),
      const MapScreen(),
      const _InfoTab(title: 'Разписания', icon: Icons.schedule_rounded,
        message: 'Следва да добавим линиите, часовете на тръгване и пристигане.'),
      const _InfoTab(title: 'Любими', icon: Icons.star_rounded,
        message: 'Тук ще се показват запазените спирки и линии.'),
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
  const _HomeTab({required this.openMap, required this.openRoutes});
  final VoidCallback openMap;
  final VoidCallback openRoutes;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sofia Bus Pro',
      style: TextStyle(fontWeight: FontWeight.w800)),
      actions: [IconButton(tooltip: 'Известия', onPressed: () {},
        icon: const Icon(Icons.notifications_none_rounded))]),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      Container(padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: const Color(0xFF176B54),
          borderRadius: BorderRadius.circular(24)),
        child: const Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Здравей! 👋', style: TextStyle(color: Colors.white70)),
            SizedBox(height: 8),
            Text('Накъде пътуваш?', style: TextStyle(color: Colors.white,
              fontSize: 25, fontWeight: FontWeight.bold)),
            SizedBox(height: 18),
            _SearchBox(),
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
      Container(padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE5ECE8))),
        child: const Row(children: [
          Icon(Icons.star_outline_rounded, color: Color(0xFF176B54)),
          SizedBox(width: 12),
          Expanded(child: Text('Добави спирка за бърз достъп')),
          Icon(Icons.chevron_right_rounded),
        ])),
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

class _InfoTab extends StatelessWidget {
  const _InfoTab({required this.title, required this.icon,
    required this.message});
  final String title;
  final IconData icon;
  final String message;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: Center(child: Padding(padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 56, color: const Color(0xFF176B54)),
        const SizedBox(height: 16),
        Text(message, textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 17)),
      ]))),
  );
}

class _SearchBox extends StatelessWidget {
  const _SearchBox();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    decoration: BoxDecoration(color: Colors.white,
      borderRadius: BorderRadius.circular(16)),
    child: const Row(children: [
      Icon(Icons.search_rounded, color: Color(0xFF176B54)),
      SizedBox(width: 10),
      Text('Спирка, линия или адрес',
        style: TextStyle(color: Colors.black54)),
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
