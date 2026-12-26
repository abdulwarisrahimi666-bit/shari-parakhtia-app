import 'dart:math' as math;
import 'package:flutter/material.dart';

class LandPoint {
  final double xMeters; // Easting offset in meters (Kandahar local grid)
  final double yMeters; // Northing offset in meters
  final Offset screenOffset;

  LandPoint({
    required this.xMeters,
    required this.yMeters,
    required this.screenOffset,
  });
}

class OfflineLandMapScreen extends StatefulWidget {
  final String lang;

  const OfflineLandMapScreen({super.key, required this.lang});

  @override
  State<OfflineLandMapScreen> createState() => _OfflineLandMapScreenState();
}

class _OfflineLandMapScreenState extends State<OfflineLandMapScreen> {
  final List<LandPoint> _points = [];
  double _metersPerPixel = 0.5; // Default scale: 1 pixel = 0.5 meters

  // Standard Afghan Land Units:
  // 1 Biswa = 100 sq.m (or 97.68 sq.m in some regions; 100 sq.m is standard municipal/engineering)
  // 1 Jerib = 20 Biswa = 2000 sq.m
  static const double sqMetersPerBiswa = 100.0;
  static const double sqMetersPerJerib = 2000.0;

  String _tr(String ps, String fa, String en) {
    if (widget.lang == 'fa') return fa;
    if (widget.lang == 'en') return en;
    return ps;
  }

  void _addPoint(TapDownDetails details) {
    final Offset local = details.localPosition;
    setState(() {
      _points.add(
        LandPoint(
          xMeters: local.dx * _metersPerPixel,
          yMeters: local.dy * _metersPerPixel,
          screenOffset: local,
        ),
      );
    });
  }

  double _calculatePolygonAreaSqMeters() {
    if (_points.length < 3) return 0.0;
    double area = 0.0;
    for (int i = 0; i < _points.length; i++) {
      final int j = (i + 1) % _points.length;
      area += _points[i].xMeters * _points[j].yMeters;
      area -= _points[j].xMeters * _points[i].yMeters;
    }
    return area.abs() / 2.0;
  }

  double _calculatePerimeterMeters() {
    if (_points.length < 2) return 0.0;
    double perimeter = 0.0;
    for (int i = 0; i < _points.length; i++) {
      final int j = (i + 1) % _points.length;
      if (_points.length == 2 && i == 1) break;
      final double dx = _points[j].xMeters - _points[i].xMeters;
      final double dy = _points[j].yMeters - _points[i].yMeters;
      perimeter += math.sqrt(dx * dx + dy * dy);
    }
    return perimeter;
  }

  @override
  Widget build(BuildContext context) {
    final double areaSqM = _calculatePolygonAreaSqMeters();
    final double areaBiswa = areaSqM / sqMetersPerBiswa;
    final double areaJerib = areaSqM / sqMetersPerJerib;
    final double perimeter = _calculatePerimeterMeters();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          color: Colors.teal.shade50,
          child: Row(
            children: [
              const Icon(Icons.offline_pin, color: Colors.teal),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _tr(
                    'آفلاین نقشه (کندهار) - د ځمکې کونجونه په نقشه کې لمس کړئ',
                    'نقشه آفلاین (قندهار) - گوشه‌های زمین را روی نقشه لمس کنید',
                    'Offline Map (Kandahar) - Tap plot corners on the grid',
                  ),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                tooltip: _tr('وروستی ټکی پاکول', 'حذف آخرین نقطه', 'Undo Point'),
                icon: const Icon(Icons.undo, color: Colors.orange),
                onPressed: _points.isEmpty
                    ? null
                    : () => setState(() => _points.removeLast()),
              ),
              IconButton(
                tooltip: _tr('ټول پاکول', 'پاک کردن همه', 'Clear All'),
                icon: const Icon(Icons.delete_forever, color: Colors.red),
                onPressed: _points.isEmpty
                    ? null
                    : () => setState(() => _points.clear()),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Row(
            children: [
              Text(
                _tr('مقیاس (Scale):', 'مقیاس (Scale):', 'Map Scale:'),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              Expanded(
                child: Slider(
                  value: _metersPerPixel,
                  min: 0.1,
                  max: 2.0,
                  divisions: 19,
                  label: '${_metersPerPixel.toStringAsFixed(1)} m/px',
                  onChanged: (val) {
                    setState(() {
                      _metersPerPixel = val;
                      for (int i = 0; i < _points.length; i++) {
                        final off = _points[i].screenOffset;
                        _points[i] = LandPoint(
                          xMeters: off.dx * _metersPerPixel,
                          yMeters: off.dy * _metersPerPixel,
                          screenOffset: off,
                        );
                      }
                    });
                  },
                ),
              ),
              Text('${_metersPerPixel.toStringAsFixed(1)} m/px', style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
        Expanded(
          child: GestureDetector(
            onTapDown: _addPoint,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F5E9),
                border: Border.all(color: Colors.teal.shade700, width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: CustomPaint(
                painter: _OfflineLandPainter(
                  points: _points,
                  metersPerPixel: _metersPerPixel,
                ),
                size: Size.infinite,
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(14),
          margin: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _unitBox(
                    _tr('متر مربع', 'متر مربع', 'Sq. Meters'),
                    '${areaSqM.toStringAsFixed(2)} m²',
                    Colors.teal,
                  ),
                  _unitBox(
                    _tr('بسوه (100m²)', 'بسوه (100m²)', 'Biswa'),
                    areaBiswa.toStringAsFixed(3),
                    Colors.orange.shade800,
                  ),
                  _unitBox(
                    _tr('جریب (2000m²)', 'جریب (2000m²)', 'Jerib'),
                    areaJerib.toStringAsFixed(4),
                    Colors.indigo,
                  ),
                ],
              ),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _tr('د ځمکې محیط (Perimeter):', 'محیط زمین:', 'Perimeter:'),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '${perimeter.toStringAsFixed(2)} m',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _unitBox(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
        ),
      ],
    );
  }
}

class _OfflineLandPainter extends CustomPainter {
  final List<LandPoint> points;
  final double metersPerPixel;

  _OfflineLandPainter({required this.points, required this.metersPerPixel});

  @override
  void paint(Canvas canvas, Size size) {
    // Draw offline survey grid
    final Paint gridPaint = Paint()
      ..color = Colors.teal.withOpacity(0.18)
      ..strokeWidth = 1.0;

    const double step = 30.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Draw Kandahar Sector Watermark
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'KANDAHAR OFFLINE SURVEY GRID (31.6289° N, 65.7372° E)',
        style: TextStyle(color: Colors.teal.withOpacity(0.35), fontSize: 10, fontWeight: FontWeight.bold),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, const Offset(10, 10));

    if (points.isEmpty) return;

    // Draw Polygon Fill
    if (points.length >= 3) {
      final Path polygonPath = Path()
        ..moveTo(points.first.screenOffset.dx, points.first.screenOffset.dy);
      for (int i = 1; i < points.length; i++) {
        polygonPath.lineTo(points[i].screenOffset.dx, points[i].screenOffset.dy);
      }
      polygonPath.close();

      final Paint fillPaint = Paint()
        ..color = Colors.teal.withOpacity(0.25)
        ..style = PaintingStyle.fill;
      canvas.drawPath(polygonPath, fillPaint);
    }

    // Draw Boundary Lines and Segment Lengths
    final Paint linePaint = Paint()
      ..color = Colors.teal.shade900
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < points.length; i++) {
      final int j = (i + 1) % points.length;
      if (points.length == 1) break;
      if (points.length == 2 && i == 1) break;

      final Offset p1 = points[i].screenOffset;
      final Offset p2 = points[j].screenOffset;
      canvas.drawLine(p1, p2, linePaint);

      final double dx = points[j].xMeters - points[i].xMeters;
      final double dy = points[j].yMeters - points[i].yMeters;
      final double dist = math.sqrt(dx * dx + dy * dy);

      final Offset mid = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);
      final labelPainter = TextPainter(
        text: TextSpan(
          text: '${dist.toStringAsFixed(1)}m',
          style: const TextStyle(
            color: Colors.black,
            backgroundColor: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      labelPainter.layout();
      labelPainter.paint(canvas, mid);
    }

    // Draw Corner Markers
    final Paint pointPaint = Paint()..color = Colors.red.shade700;
    for (int i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i].screenOffset, 6.0, pointPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _OfflineLandPainter oldDelegate) => true;
}
