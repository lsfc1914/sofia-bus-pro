import 'package:flutter/material.dart';

/// First map screen placeholder. Actual Sofia stop/route layers will be
/// integrated once the official GTFS dataset is connected.
class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Карта на София')),
      body: Stack(
        children: [
          Container(
            color: const Color(0xFFE7EEE9),
            child: CustomPaint(
              painter: _MapGridPainter(),
              size: Size.infinite,
            ),
          ),
          const Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.map_rounded, size: 48, color: Color(0xFF176B54)),
                    SizedBox(height: 12),
                    Text(
                      'Карта на София',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Следва: реални спирки и линии от GTFS',
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 7
      ..style = PaintingStyle.stroke;
    final minor = Paint()
      ..color = const Color(0xFFD1DED5)
      ..strokeWidth = 1.5;

    for (double y = 0; y < size.height; y += 42) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y + 18), minor);
    }
    for (double x = -size.height; x < size.width; x += 95) {
      canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), minor);
    }
    final path = Path()
      ..moveTo(size.width * .08, size.height * .78)
      ..lineTo(size.width * .35, size.height * .45)
      ..lineTo(size.width * .55, size.height * .58)
      ..lineTo(size.width * .9, size.height * .2);
    canvas.drawPath(path, road);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
