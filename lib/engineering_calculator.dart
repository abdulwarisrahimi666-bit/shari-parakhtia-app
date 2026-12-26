import 'package:flutter/material.dart';

class EngineeringCalculatorScreen extends StatefulWidget {
  final String lang;
  final bool hasSubscription;
  final VoidCallback onRequestSubscribe;

  const EngineeringCalculatorScreen({
    super.key,
    required this.lang,
    required this.hasSubscription,
    required this.onRequestSubscribe,
  });

  @override
  State<EngineeringCalculatorScreen> createState() =>
      _EngineeringCalculatorScreenState();
}

class _EngineeringCalculatorScreenState
    extends State<EngineeringCalculatorScreen> {
  String _selectedCategory = 'masonry'; // masonry, concrete, plaster, room

  final _lengthCtrl = TextEditingController(text: '10');
  final _widthCtrl = TextEditingController(text: '8');
  final _heightCtrl = TextEditingController(text: '3.2');
  final _thicknessCtrl = TextEditingController(text: '0.23');

  String _masonryType = 'brick'; // brick, block
  String _concreteType = 'rcc'; // rcc, pcc
  String _spaceType = 'room'; // room, hall, corridor, kitchen

  Map<String, String> _results = {};

  String _tr(String ps, String fa, String en) {
    if (widget.lang == 'fa') return fa;
    if (widget.lang == 'en') return en;
    return ps;
  }

  void _calculate() {
    if (!widget.hasSubscription) {
      widget.onRequestSubscribe();
      return;
    }

    final double l = double.tryParse(_lengthCtrl.text) ?? 0;
    final double w = double.tryParse(_widthCtrl.text) ?? 0;
    final double h = double.tryParse(_heightCtrl.text) ?? 0;
    final double t = double.tryParse(_thicknessCtrl.text) ?? 0;

    setState(() {
      _results.clear();

      if (_selectedCategory == 'masonry') {
        // Wall volume = Length * Height * Thickness
        final double volume = l * h * t;
        if (_masonryType == 'brick') {
          // Standard Afghan brick ~ 500 bricks per m3 with mortar
          final int bricks = (volume * 500).ceil();
          final double cementBags = volume * 0.25 * 1.33 / 5 * 28.8; // 1:4 mortar
          final double sandM3 = volume * 0.25 * 1.33 * 4 / 5;
          _results[_tr('د دیوال حجم', 'حجم دیوار', 'Wall Volume')] = '${volume.toStringAsFixed(2)} m³';
          _results[_tr('پخې خښتې', 'خشت پخته', 'Bricks Needed')] = '$bricks ${_tr('دانې', 'دانه', 'pcs')}';
          _results[_tr('سیمنټ (۵۰ کیلو)', 'سمنت (۵۰ کیلو)', 'Cement (50kg bags)')] = '${cementBags.ceil()} ${_tr('بوجۍ', 'بوجی', 'bags')}';
          _results[_tr('شګه', 'ریگ', 'Sand')] = '${sandM3.toStringAsFixed(2)} m³';
        } else {
          // Concrete block (40x20x20 cm) ~ 12.5 blocks per m2
          final double area = l * h;
          final int blocks = (area * 12.5).ceil();
          final double cementBags = area * 0.03 * 28.8 / 5;
          _results[_tr('د دیوال مساحت', 'مساحت دیوار', 'Wall Area')] = '${area.toStringAsFixed(2)} m²';
          _results[_tr('سمنټي بلاکونه', 'بلاک سمنتی', 'Concrete Blocks')] = '$blocks ${_tr('دانې', 'دانه', 'pcs')}';
          _results[_tr('سیمنټ', 'سمنت', 'Cement')] = '${cementBags.ceil()} ${_tr('بوجۍ', 'بوجی', 'bags')}';
        }
      } else if (_selectedCategory == 'concrete') {
        // Slab / Beam volume = Length * Width * Thickness
        final double wetVol = l * w * t;
        final double dryVol = wetVol * 1.54;

        if (_concreteType == 'rcc') {
          // M20 (1:1.5:3) -> sum = 5.5
          final double cementM3 = dryVol * (1 / 5.5);
          final int cementBags = (cementM3 * 28.8).ceil();
          final double sandM3 = dryVol * (1.5 / 5.5);
          final double crushM3 = dryVol * (3 / 5.5);
          final double steelKg = wetVol * 95; // ~95 kg/m3 average for slabs/beams

          _results[_tr('لوند کانکریټ (RCC)', 'کانکریت تر (RCC)', 'Wet Volume (RCC)')] = '${wetVol.toStringAsFixed(2)} m³';
          _results[_tr('سیمنټ (M20)', 'سمنت (M20)', 'Cement (M20)')] = '$cementBags ${_tr('بوجۍ', 'بوجی', 'bags')}';
          _results[_tr('شګه', 'ریگ', 'Sand')] = '${sandM3.toStringAsFixed(2)} m³';
          _results[_tr('جغل (کرش)', 'جغل (کرش)', 'Aggregate / Crush')] = '${crushM3.toStringAsFixed(2)} m³';
          _results[_tr('سیخ ګول (تقریبي)', 'سیخ گول (تقریبی)', 'Rebar Steel (Est.)')] = '${steelKg.toStringAsFixed(0)} kg';
        } else {
          // PCC M15 (1:2:4) -> sum = 7
          final double cementM3 = dryVol * (1 / 7.0);
          final int cementBags = (cementM3 * 28.8).ceil();
          final double sandM3 = dryVol * (2 / 7.0);
          final double crushM3 = dryVol * (4 / 7.0);

          _results[_tr('بې سیخه کانکریټ (PCC)', 'کانکریت بدون سیخ (PCC)', 'Wet Volume (PCC)')] = '${wetVol.toStringAsFixed(2)} m³';
          _results[_tr('سیمنټ (M15)', 'سمنت (M15)', 'Cement (M15)')] = '$cementBags ${_tr('بوجۍ', 'بوجی', 'bags')}';
          _results[_tr('شګه', 'ریگ', 'Sand')] = '${sandM3.toStringAsFixed(2)} m³';
          _results[_tr('جغل', 'جغل', 'Aggregate')] = '${crushM3.toStringAsFixed(2)} m³';
        }
      } else if (_selectedCategory == 'plaster') {
        // Plaster area = Length * Height
        final double area = l * h;
        final double wetMortar = area * t; // e.g., t = 0.015m (15mm)
        final double dryMortar = wetMortar * 1.33;
        // 1:4 Plaster ratio -> sum = 5
        final int cementBags = ((dryMortar * (1 / 5)) * 28.8).ceil();
        final double sandM3 = dryMortar * (4 / 5);

        _results[_tr('د پلستر مساحت', 'مساحت پلستر', 'Plaster Area')] = '${area.toStringAsFixed(2)} m²';
        _results[_tr('سیمنټ (1:4)', 'سمنت (1:4)', 'Cement (1:4)')] = '$cementBags ${_tr('بوجۍ', 'بوجی', 'bags')}';
        _results[_tr('میده شګه', 'ریگ میده', 'Fine Sand')] = '${sandM3.toStringAsFixed(2)} m³';
      } else if (_selectedCategory == 'room') {
        // Complete Room / Hall / Corridor / Kitchen package
        final double floorArea = l * w;
        final double perimeter = 2 * (l + w);
        final double wallArea = perimeter * h;
        final double wallVol = wallArea * 0.23; // 23cm standard wall
        final double roofVol = floorArea * 0.15; // 15cm RCC slab

        final int bricks = (wallVol * 500).ceil();
        final int totalCement = ((wallVol * 1.5) + (roofVol * 8) + (wallArea * 0.15)).ceil();
        final double steelKg = roofVol * 90;

        _results[_tr('د فضا ډول', 'نوع فضا', 'Space Type')] = _spaceType.toUpperCase();
        _results[_tr('د فرش مساحت', 'مساحت فرش', 'Floor Area')] = '${floorArea.toStringAsFixed(2)} m²';
        _results[_tr('ټولې خښتې', 'مجموع خشت', 'Total Bricks')] = '$bricks ${_tr('دانې', 'دانه', 'pcs')}';
        _results[_tr('ټول سیمنټ (دیوال+چت+پلستر)', 'مجموع سمنت', 'Total Cement')] = '$totalCement ${_tr('بوجۍ', 'بوجی', 'bags')}';
        _results[_tr('د چت سیخ ګول', 'سیخ گول سقف', 'Roof Rebar Steel')] = '${steelKg.toStringAsFixed(0)} kg';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!widget.hasSubscription)
            Card(
              color: Colors.amber.shade100,
              child: ListTile(
                leading: const Icon(Icons.lock, color: Colors.orange),
                title: Text(
                  _tr(
                    'د حساب پې ګډون اړین دی',
                    'اشتراک حساب پی ضروری است',
                    'HesabPay Subscription Required',
                  ),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  _tr(
                    'د محاسبې پایلو لیدلو لپاره ورځنی، اونیز یا میاشتنی پلان فعال کړئ.',
                    'برای مشاهده نتایج محاسبه پلان روزانه، هفته‌وار یا ماهانه را فعال کنید.',
                    'Activate Daily, Weekly, or Monthly plan to unlock results.',
                  ),
                ),
                trailing: ElevatedButton(
                  onPressed: widget.onRequestSubscribe,
                  child: Text(_tr('فعالول', 'فعال‌سازی', 'Unlock')),
                ),
              ),
            ),
          const SizedBox(height: 10),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: 'masonry',
                label: Text(_tr('دیوال', 'دیوار', 'Wall')),
              ),
              ButtonSegment(
                value: 'concrete',
                label: Text(_tr('کانکریټ', 'کانکریت', 'RCC/PCC')),
              ),
              ButtonSegment(
                value: 'plaster',
                label: Text(_tr('پلستر', 'پلستر', 'Plaster')),
              ),
              ButtonSegment(
                value: 'room',
                label: Text(_tr('کوټه/هال', 'اطاق/هال', 'Room')),
              ),
            ],
            selected: {_selectedCategory},
            onSelectionChanged: (val) {
              setState(() {
                _selectedCategory = val.first;
                _results.clear();
                if (_selectedCategory == 'plaster') {
                  _thicknessCtrl.text = '0.015';
                } else if (_selectedCategory == 'concrete') {
                  _thicknessCtrl.text = '0.15';
                } else {
                  _thicknessCtrl.text = '0.23';
                }
              });
            },
          ),
          const SizedBox(height: 14),
          if (_selectedCategory == 'masonry')
            DropdownButtonFormField<String>(
              value: _masonryType,
              decoration: InputDecoration(
                labelText: _tr('د دیوال ډول', 'نوع دیوار', 'Masonry Type'),
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(
                  value: 'brick',
                  child: Text(_tr('پخې خښتې', 'خشت پخته', 'Fired Bricks')),
                ),
                DropdownMenuItem(
                  value: 'block',
                  child: Text(_tr('سمنټي بلاک', 'بلاک سمنتی', 'Concrete Blocks')),
                ),
              ],
              onChanged: (v) => setState(() => _masonryType = v!),
            ),
          if (_selectedCategory == 'concrete')
            DropdownButtonFormField<String>(
              value: _concreteType,
              decoration: InputDecoration(
                labelText: _tr('د کانکریټ ډول', 'نوع کانکریت', 'Concrete Type'),
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(
                  value: 'rcc',
                  child: Text(_tr('RCC (سیخ لرونکی - چت او بیم)', 'RCC (سیخ‌دار - سقف و بیم)', 'RCC (Reinforced Slab/Beam)')),
                ),
                DropdownMenuItem(
                  value: 'pcc',
                  child: Text(_tr('PCC (بې سیخه کانکریټ)', 'PCC (بدون سیخ)', 'PCC (Plain Concrete)')),
                ),
              ],
              onChanged: (v) => setState(() => _concreteType = v!),
            ),
          if (_selectedCategory == 'room')
            DropdownButtonFormField<String>(
              value: _spaceType,
              decoration: InputDecoration(
                labelText: _tr('د ودانۍ برخه', 'بخش ساختمان', 'Building Section'),
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(value: 'room', child: Text(_tr('کوټه (Room)', 'اطاق (Room)', 'Room'))),
                DropdownMenuItem(value: 'hall', child: Text(_tr('هال / صالون (Hall)', 'هال / صالون (Hall)', 'Hall'))),
                DropdownMenuItem(value: 'corridor', child: Text(_tr('دهلیز (Corridor)', 'دهلیز (Corridor)', 'Corridor'))),
                DropdownMenuItem(value: 'kitchen', child: Text(_tr('پخلنځی (Kitchen)', 'آشپزخانه (Kitchen)', 'Kitchen'))),
              ],
              onChanged: (v) => setState(() => _spaceType = v!),
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _lengthCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: _tr('اوږدوالی (m)', 'طول (m)', 'Length (m)'),
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              if (_selectedCategory == 'concrete' || _selectedCategory == 'room')
                Expanded(
                  child: TextField(
                    controller: _widthCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: _tr('سور / عرض (m)', 'عرض (m)', 'Width (m)'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (_selectedCategory != 'concrete')
                Expanded(
                  child: TextField(
                    controller: _heightCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: _tr('لوړوالی (m)', 'ارتفاع (m)', 'Height (m)'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              if (_selectedCategory != 'concrete' && _selectedCategory != 'room')
                const SizedBox(width: 10),
              if (_selectedCategory != 'room')
                Expanded(
                  child: TextField(
                    controller: _thicknessCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: _tr('ضخامت (m)', 'ضخامت (m)', 'Thickness (m)'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.teal.shade800,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _calculate,
            icon: const Icon(Icons.calculate),
            label: Text(
              _tr('محاسبه کول', 'محاسبه کردن', 'Calculate Estimate'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 18),
          if (_results.isNotEmpty)
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _tr('د انجینري اټکل پایلې:', 'نتایج برآورد انجنیری:', 'Engineering Estimate Results:'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal),
                    ),
                    const Divider(),
                    ..._results.entries.map(
                      (e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(e.key, style: const TextStyle(fontWeight: FontWeight.w500)),
                            Text(
                              e.value,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
