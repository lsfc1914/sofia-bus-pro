import 'package:flutter/material.dart';
import '../data/gtfs_stop.dart';
import '../data/gtfs_stop_time.dart';
import '../data/gtfs_service.dart';

class StopDetailScreen extends StatefulWidget {
  const StopDetailScreen({super.key, required this.stop});
  final GtfsStop stop;

  @override
  State<StopDetailScreen> createState() => _StopDetailScreenState();
}

class _StopDetailScreenState extends State<StopDetailScreen> {
  late Future<List<GtfsStopTime>> _future;

  @override
  void initState() {
    super.initState();
    _future = GtfsService().fetchStopTimes();
  }

  String _displayTime(String value) {
    final parts = value.split(':');
    if (parts.length != 3) return value;
    return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.stop.stopName),
      backgroundColor: const Color(0xFF176B54), foregroundColor: Colors.white,
      actions: [IconButton(onPressed: () => setState(() => _future = GtfsService().fetchStopTimes()),
        icon: const Icon(Icons.refresh_rounded))]),
    body: FutureBuilder<List<GtfsStopTime>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Padding(padding: const EdgeInsets.all(24),
            child: Text('Не успях да заредя разписанието. Провери интернет.\n${snapshot.error}',
              textAlign: TextAlign.center)));
        }
        final rows = (snapshot.data ?? const <GtfsStopTime>[])
          .where((time) => time.stopId == widget.stop.stopId).toList()
          ..sort((a,b) => a.departureTime.compareTo(b.departureTime));
        return Column(children: [
          Container(width: double.infinity, padding: const EdgeInsets.all(16),
            color: const Color(0xFFE7F0EA),
            child: Text('Код на спирката: ${widget.stop.stopCode ?? widget.stop.stopId}\n'
              'Разписани времена от GTFS (планови)', style: const TextStyle(fontWeight: FontWeight.w600))),
          if (rows.isEmpty) const Expanded(child: Center(child: Text('Няма времена за тази спирка в изтегления GTFS архив.')))
          else Expanded(child: ListView.separated(
            itemCount: rows.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final row = rows[index];
              return ListTile(
                leading: CircleAvatar(backgroundColor: const Color(0xFF176B54),
                  child: Text((index + 1).toString(), style: const TextStyle(color: Colors.white))),
                title: Text(_displayTime(row.departureTime), style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Линия/курс: ${row.tripId}${row.headsign == null || row.headsign!.isEmpty ? '' : '\nПосока: ${row.headsign}'}'),
              );
            },
          )),
        ]);
      },
    ),
  );
}
