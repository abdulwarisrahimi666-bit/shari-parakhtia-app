import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class OfflineMapScreen extends StatefulWidget {
  const OfflineMapScreen({super.key});

  @override
  State<OfflineMapScreen> createState() => _OfflineMapScreenState();
}

class _OfflineMapScreenState extends State<OfflineMapScreen> {
  final MapController _mapController = MapController();

  // د کندهار ښار مرکز (شهیدانو چوک)
  static const LatLng _kandaharCenter = LatLng(31.6133, 65.7101);

  final List<LatLng> _points = [];
  bool _isLocating = false;
  String _selectedAreaPreset = 'کندهار ښار (مرکز)';

  final Map<String, LatLng> _kandaharAreas = {
    'کندهار ښار (مرکز)': const LatLng(31.6133, 65.7101),
    'عینو مېنه (Aino Mina)': const LatLng(31.6485, 65.8142),
    'دامان ولسوالي': const LatLng(31.5650, 65.8450),
    'ډنډ ولسوالي': const LatLng(31.5520, 65.6750),
    'ارغنداب': const LatLng(31.6620, 65.6450),
    'پنجوايي': const LatLng(31.5480, 65.4550),
    'سپین بولدک': const LatLng(31.0120, 66.3950),
  };

  // د ځمکې مساحت محاسبه (په متر مربع کې - Spherical Excess / Shoelace Formula)
  double _calculateAreaSqMeters(List<LatLng> coords) {
    if (coords.length < 3) return 0.0;
    const double earthRadius = 6378137.0; // متر
    double total = 0.0;

    for (int i = 0; i < coords.length; i++) {
      LatLng p1 = coords[i];
      LatLng p2 = coords[(i + 1) % coords.length];

      double lat1 = p1.latitude * math.pi / 180.0;
      double lon1 = p1.longitude * math.pi / 180.0;
      double lat2 = p2.latitude * math.pi / 180.0;
      double lon2 = p2.longitude * math.pi / 180.0;

      total += (lon2 - lon1) * (2 + math.sin(lat1) + math.sin(lat2));
    }

    return (total * earthRadius * earthRadius / 2.0).abs();
  }

  // د ځمکې د څلورو خواوو مجموعي اوږدوالی (محیط په متر)
  double _calculatePerimeterMeters(List<LatLng> coords) {
    if (coords.length < 2) return 0.0;
    const Distance distance = Distance();
    double perimeter = 0.0;
    for (int i = 0; i < coords.length; i++) {
      LatLng p1 = coords[i];
      LatLng p2 = coords[(i + 1) % coords.length];
      if (coords.length == 2 && i == 1) break;
      perimeter += distance.as(LengthUnit.Meter, p1, p2);
    }
    return perimeter;
  }

  // د GPS له لارې زما اوسنی موقعیت موندل (بې له انټرنیټه هم کار کوي)
  Future<void> _goToCurrentLocation() async {
    setState(() => _isLocating = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnack('مهرباني وکړئ د موبایل GPS / Location چالان کړئ.');
        setState(() => _isLocating = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showSnack('د موقعیت اجازه ورنکړل شوه.');
          setState(() => _isLocating = false);
          return;
        }
      }

      Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      LatLng myLatLng = LatLng(pos.latitude, pos.longitude);
      _mapController.move(myLatLng, 17.5);
    } catch (e) {
      _showSnack('موقعیت ونه موندل شو: GPS وګورئ.');
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  void _addCurrentGpsCorner() async {
    try {
      Position pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      setState(() {
        _points.add(LatLng(pos.latitude, pos.longitude));
      });
      _mapController.move(LatLng(pos.latitude, pos.longitude), 18.0);
    } catch (_) {
      _showSnack('د GPS نقطه ثبت نشوه، لومړی GPS چالان کړئ.');
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg, textDirection: TextDirection.rtl)),
    );
  }

  @override
  Widget build(BuildContext context) {
    double sqMeters = _calculateAreaSqMeters(_points);
    double biswa = sqMeters / 100.0; // ۱ بسوه = ۱۰۰ متر مربع
    double jerib = sqMeters / 2000.0; // ۱ جریب = ۲۰۰۰ متر مربع (۲۰ بسوې)
    double perimeter = _calculatePerimeterMeters(_points);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF0D1B2A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1B263B),
          title: const Text(
            'نقشه او د ځمکې متراژ',
            style: TextStyle(
              color: Color(0xFFE0A96D),
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          actions: [
            if (_points.isNotEmpty)
              IconButton(
                tooltip: 'وروستۍ نقطه پاکول',
                icon: const Icon(Icons.undo, color: Colors.white),
                onPressed: () => setState(() => _points.removeLast()),
              ),
            if (_points.isNotEmpty)
              IconButton(
                tooltip: 'ټول پاکول',
                icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
                onPressed: () => setState(() => _points.clear()),
              ),
          ],
        ),
        body: Column(
          children: [
            // د کندهار د مشهورو سیمو چټک انتخاب
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              color: const Color(0xFF1B263B),
              child: Row(
                children: [
                  const Icon(Icons.location_city, color: Color(0xFFE0A96D), size: 20),
                  const SizedBox(width: 8),
                  const Text('سیمه:', style: TextStyle(color: Colors.white70)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButton<String>(
                      value: _selectedAreaPreset,
                      isExpanded: true,
                      dropdownColor: const Color(0xFF1B263B),
                      style: const TextStyle(color: Colors.white, fontSize: 14),
                      underline: const SizedBox(),
                      items: _kandaharAreas.keys.map((String area) {
                        return DropdownMenuItem<String>(
                          value: area,
                          child: Text(area),
                        );
                      }).toList(),
                      onChanged: (String? newVal) {
                        if (newVal != null) {
                          setState(() => _selectedAreaPreset = newVal);
                          _mapController.move(_kandaharAreas[newVal]!, 15.0);
                        }
                      },
                    ),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE0A96D),
                      foregroundColor: const Color(0xFF0D1B2A),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    ),
                    onPressed: _isLocating ? null : _goToCurrentLocation,
                    icon: const Icon(Icons.my_location, size: 18),
                    label: const Text('زما ځای', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),

            // نقشه (آنلاین خلاصېږي او آفلاین هم د GPS نقطو متراژ کوي)
            Expanded(
              child: Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _kandaharCenter,
                      initialZoom: 14.0,
                      onTap: (tapPosition, point) {
                        setState(() {
                          _points.add(point);
                        });
                      },
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.shariparakhtia.app',
                      ),
                      if (_points.length >= 3)
                        PolygonLayer(
                          polygons: [
                            Polygon(
                              points: _points,
                              color: const Color(0xFFE0A96D).withOpacity(0.35),
                              borderColor: const Color(0xFFE0A96D),
                              borderStrokeWidth: 3,
                            ),
                          ],
                        ),
                      if (_points.length == 2)
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: _points,
                              color: const Color(0xFFE0A96D),
                              strokeWidth: 3,
                            ),
                          ],
                        ),
                      MarkerLayer(
                        markers: _points.asMap().entries.map((entry) {
                          int idx = entry.key + 1;
                          return Marker(
                            point: entry.value,
                            width: 34,
                            height: 34,
                            child: Container(
                              decoration: BoxDecoration(
                                color: const Color(0xFF0D1B2A),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFFE0A96D), width: 2),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '$idx',
                                style: const TextStyle(
                                  color: Color(0xFFE0A96D),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0D1B2A).withOpacity(0.85),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'پر نقشه د ځمکې پر کونجونو ګوته ووهئ یا پر ځمکه وګرځئ او "د GPS کونج ثبت" ووهئ.',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: FloatingActionButton.extended(
                      backgroundColor: const Color(0xFFE0A96D),
                      foregroundColor: const Color(0xFF0D1B2A),
                      onPressed: _addCurrentGpsCorner,
                      icon: const Icon(Icons.add_location_alt),
                      label: const Text(
                        'د GPS کونج ثبت',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // د متراژ او مساحت پایلې (متر مربع، بسوه، جریب او محیط)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: Color(0xFF1B263B),
                border: Border(top: BorderSide(color: Color(0xFFE0A96D), width: 1.5)),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatBox('متر مربع (m²)', sqMeters.toStringAsFixed(1)),
                      _buildStatBox('بسوه', biswa.toStringAsFixed(2)),
                      _buildStatBox('جریب', jerib.toStringAsFixed(3)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'د ځمکې د څلورو خواوو مجموعي اوږدوالی (محیط): ${perimeter.toStringAsFixed(1)} متر',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFFE0A96D),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}
