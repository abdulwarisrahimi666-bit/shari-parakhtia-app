import 'package:flutter/material.dart';

class EngineeringCalculatorScreen extends StatefulWidget {
  const EngineeringCalculatorScreen({super.key});

  @override
  State<EngineeringCalculatorScreen> createState() =>
      _EngineeringCalculatorScreenState();
}

class _EngineeringCalculatorScreenState
    extends State<EngineeringCalculatorScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // د دیوال کنټرولران
  final TextEditingController _wallLengthController = TextEditingController();
  final TextEditingController _wallHeightController = TextEditingController();
  final TextEditingController _deductionAreaController = TextEditingController(text: '0');

  // د پلستر کنټرولران
  final TextEditingController _plasterAreaController = TextEditingController();
  bool _bothSidesPlaster = true;
  int _plasterThicknessMm = 12; // 12mm نری یا 20mm ډبل

  // د کانګریټو کنټرولران
  final TextEditingController _concLengthController = TextEditingController();
  final TextEditingController _concWidthController = TextEditingController();
  final TextEditingController _concThicknessCm = TextEditingController(text: '15');
  String _concGrade = 'M20 (1:1.5:3)';

  // د بشپړ کور کنټرولران
  final TextEditingController _houseAreaController = TextEditingController();
  final TextEditingController _floorsController = TextEditingController(text: '1');
  final TextEditingController _roomsController = TextEditingController(text: '4');

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _wallLengthController.dispose();
    _wallHeightController.dispose();
    _deductionAreaController.dispose();
    _plasterAreaController.dispose();
    _concLengthController.dispose();
    _concWidthController.dispose();
    _concThicknessCm.dispose();
    _houseAreaController.dispose();
    _floorsController.dispose();
    _roomsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFF0D1B2A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1B263B),
          title: const Text(
            'هوښیار انجینر - ساختماني محاسبه',
            style: TextStyle(
              color: Color(0xFFE0A96D),
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          centerTitle: true,
          bottom: TabBar(
            controller: _tabController,
            isScrollable: true,
            indicatorColor: const Color(0xFFE0A96D),
            labelColor: const Color(0xFFE0A96D),
            unselectedLabelColor: Colors.white70,
            tabs: const [
              Tab(icon: Icon(Icons.grid_view_rounded), text: 'د دیوال محاسبه'),
              Tab(icon: Icon(Icons.format_paint_rounded), text: 'پلستر او سیمنټ'),
              Tab(icon: Icon(Icons.foundation_rounded), text: 'کانګریټ او سیخ'),
              Tab(icon: Icon(Icons.home_work_rounded), text: 'بشپړ کور/اپارتمان'),
            ],
          ),
        ),
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildWallCalculatorTab(),
            _buildPlasterCalculatorTab(),
            _buildConcreteCalculatorTab(),
            _buildFullHouseTab(),
          ],
        ),
      ),
    );
  }

  // =========================================================================
  // ۱. د دیوال محاسبه (په یو وخت کې ټول ډولونه: نیمه خښته، یوه خښته، یو نیمه خښته، بلوک)
  // =========================================================================
  Widget _buildWallCalculatorTab() {
    double length = double.tryParse(_wallLengthController.text) ?? 0;
    double height = double.tryParse(_wallHeightController.text) ?? 0;
    double deduction = double.tryParse(_deductionAreaController.text) ?? 0;

    double netArea = (length * height) - deduction;
    if (netArea < 0) netArea = 0;

    // انجینري معیارونه (د کندهار خښتې ۲۲×۱۱×۷ سانتي + ۵٪ ضایعات)
    int halfBricks = (netArea * 60 * 1.05).ceil(); // نیمه خښته (11cm)
    int oneBricks = (netArea * 120 * 1.05).ceil(); // یوه خښته (23cm)
    int oneHalfBricks = (netArea * 180 * 1.05).ceil(); // یو نیمه خښته (35cm)
    int blocks = (netArea * 12.5 * 1.05).ceil(); // سمیټي بلوک (20x40cm)

    // د مسالې (1:6 نسبت) سیمنټ او شګه
    // حجم = مساحت * پنډوالی، مساله ≈ 25% د دیوال حجم، وچه مساله = 1.33 * لنده مساله
    double calcCementBags(double thicknessM) {
      double vol = netArea * thicknessM;
      double dryMortar = vol * 0.25 * 1.33;
      double cementVol = dryMortar / 7.0; // 1 + 6 = 7
      return cementVol / 0.035; // یوه بوجۍ سیمنټ 0.035 متر مکعب ده
    }

    double calcSandM3(double thicknessM) {
      double vol = netArea * thicknessM;
      double dryMortar = vol * 0.25 * 1.33;
      return (dryMortar * 6.0) / 7.0;
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildInfoBanner(
            'د دیوال اوږدوالی او لوړوالی په متر ورکړئ؛ سیسټم په اتومات ډول د ټولو ډولونو خښتو، بلوک، سیمنټو او شګې پرتله درښيي.',
          ),
          const SizedBox(height: 12),
          _buildInputCard([
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _wallLengthController,
                    label: 'اوږدوالی (متر)',
                    hint: 'مثلاً: 4',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    controller: _wallHeightController,
                    label: 'لوړوالی (متر)',
                    hint: 'مثلاً: 3',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _deductionAreaController,
              label: 'د دروازې یا کړکۍ مساحت (متر مربع - اختیاري)',
              hint: 'که نه وي 0 پریږدئ',
            ),
          ]),
          const SizedBox(height: 16),
          if (netArea > 0) ...[
            _buildSummaryHeader('خالص مساحت: ${netArea.toStringAsFixed(2)} متر مربع'),
            const SizedBox(height: 10),
            _buildWallOptionCard(
              title: '۱. نیمه خښته دیوال (۱۱ سانتي پنډوالی)',
              subtitle: 'د خونو د منځنیو پارتیشنونو لپاره مناسب',
              countLabel: 'پخې خښتې (له ۵٪ ضایعاتو سره):',
              countValue: '$halfBricks دانې',
              cementBags: calcCementBags(0.115),
              sandM3: calcSandM3(0.115),
            ),
            _buildWallOptionCard(
              title: '۲. یوه خښته دیوال (۲۳ سانتي پنډوالی)',
              subtitle: 'د کور د اصلي او بهرنیو دیوالونو معیاري ډول',
              countLabel: 'پخې خښتې (له ۵٪ ضایعاتو سره):',
              countValue: '$oneBricks دانې',
              cementBags: calcCementBags(0.23),
              sandM3: calcSandM3(0.23),
            ),
            _buildWallOptionCard(
              title: '۳. یو نیمه خښته دیوال (۳۵ سانتي پنډوالی)',
              subtitle: 'د بار وړونکو (Load Bearing) او تهداب دیوالونو لپاره',
              countLabel: 'پخې خښتې (له ۵٪ ضایعاتو سره):',
              countValue: '$oneHalfBricks دانې',
              cementBags: calcCementBags(0.35),
              sandM3: calcSandM3(0.35),
            ),
            _buildWallOptionCard(
              title: '۴. سمیټي بلوک دیوال (۲۰×۴۰ سانتي)',
              subtitle: 'د چټک کار او احاطې (چهاردیواري) لپاره اقتصادي انتخاب',
              countLabel: 'سمیټي بلوکونه (له ۵٪ ضایعاتو سره):',
              countValue: '$blocks دانې',
              cementBags: calcCementBags(0.20) * 0.75,
              sandM3: calcSandM3(0.20) * 0.75,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWallOptionCard({
    required String title,
    required String subtitle,
    required String countLabel,
    required String countValue,
    required double cementBags,
    required double sandM3,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1B263B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0A96D).withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFFE0A96D),
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          Text(
            subtitle,
            style: const TextStyle(color: Colors.white60, fontSize: 12),
          ),
          const Divider(color: Colors.white24, height: 18),
          _buildResultRow(countLabel, countValue, highlight: true),
          _buildResultRow(
            'د اړتیا وړ سیمنټ (۵۰ کیلو بوجۍ):',
            '${cementBags.toStringAsFixed(1)} بوجۍ',
          ),
          _buildResultRow(
            'د اړتیا وړ شګه (۱:۶ مساله):',
            '${sandM3.toStringAsFixed(2)} متر مکعب',
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // ۲. د پلستر او سیمنټو سیسټم
  // =========================================================================
  Widget _buildPlasterCalculatorTab() {
    double baseArea = double.tryParse(_plasterAreaController.text) ?? 0;
    double totalArea = _bothSidesPlaster ? baseArea * 2 : baseArea;

    // د پلستر ضخامت په متر
    double thicknessM = _plasterThicknessMm / 1000.0;
    // لنده مساله + 20% د خښتو درزونو ډکول + 33% وچه مساله
    double dryVolume = totalArea * thicknessM * 1.20 * 1.33;

    // 1:4 معیاري نسبت (1 برخه سیمنټ، 4 برخې شګه)
    double cementBags1to4 = (dryVolume / 5.0) / 0.035;
    double sandM31to4 = (dryVolume * 4.0) / 5.0;

    // 1:5 اقتصادي نسبت
    double cementBags1to5 = (dryVolume / 6.0) / 0.035;
    double sandM31to5 = (dryVolume * 5.0) / 6.0;

    // سپین سیمنټ یا پټین (نرمه کاري)
    double whiteCementKg = totalArea * 1.2;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildInfoBanner(
            'د دیوال یا چت مساحت ولیکئ ترڅو د نري (۱۲ ملي) او ډبل (۲۰ ملي) پلستر مواد معلوم شي.',
          ),
          const SizedBox(height: 12),
          _buildInputCard([
            _buildTextField(
              controller: _plasterAreaController,
              label: 'د دیوال یا چت مساحت (متر مربع)',
              hint: 'مثلاً: 12 (که دیوال 3×4 وي)',
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              activeColor: const Color(0xFFE0A96D),
              title: const Text(
                'د دیوال دواړه خواوې (دننه او بهر)',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              value: _bothSidesPlaster,
              onChanged: (val) => setState(() => _bothSidesPlaster = val),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text('د پلستر پنډوالی:', style: TextStyle(color: Colors.white70)),
                const Spacer(),
                ChoiceChip(
                  label: const Text('نری (12mm)'),
                  selected: _plasterThicknessMm == 12,
                  onSelected: (_) => setState(() => _plasterThicknessMm = 12),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: const Text('ډبل (20mm)'),
                  selected: _plasterThicknessMm == 20,
                  onSelected: (_) => setState(() => _plasterThicknessMm = 20),
                ),
              ],
            ),
          ]),
          const SizedBox(height: 16),
          if (totalArea > 0) ...[
            _buildSummaryHeader('د پلستر مجموعي مساحت: ${totalArea.toStringAsFixed(2)} متر مربع'),
            const SizedBox(height: 10),
            _buildWallOptionCard(
              title: 'الف: معیاري قوي پلستر (۱:۴ نسبت)',
              subtitle: 'د بهرنیو دیوالونو او چتونو لپاره غوره مقاومت',
              countLabel: 'تور سیمنټ (۵۰ کیلو بوجۍ):',
              countValue: '${cementBags1to4.toStringAsFixed(1)} بوجۍ',
              cementBags: cementBags1to4,
              sandM3: sandM31to4,
            ),
            _buildWallOptionCard(
              title: 'ب: داخلي معیاري پلستر (۱:۵ نسبت)',
              subtitle: 'د خونو د دننه دیوالونو لپاره مناسب',
              countLabel: 'تور سیمنټ (۵۰ کیلو بوجۍ):',
              countValue: '${cementBags1to5.toStringAsFixed(1)} بوجۍ',
              cementBags: cementBags1to5,
              sandM3: sandM31to5,
            ),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF1B263B),
                borderRadius: BorderRadius.circular(12),
              ),
              child: _buildResultRow(
                'د نرمه کارۍ لپاره سپین سیمنټ/پټین:',
                '${whiteCementKg.toStringAsFixed(1)} کیلوګرام',
                highlight: true,
              ),
            ),
          ],
        ],
      ),
    );
  }

  // =========================================================================
  // ۳. د کانګریټو، چت او سیخانو محاسبه
  // =========================================================================
  Widget _buildConcreteCalculatorTab() {
    double l = double.tryParse(_concLengthController.text) ?? 0;
    double w = double.tryParse(_concWidthController.text) ?? 0;
    double tCm = double.tryParse(_concThicknessCm.text) ?? 0;

    double wetVolume = l * w * (tCm / 100.0);
    double dryVolume = wetVolume * 1.54; // د کانګریټو د وچ حجم ضریب 1.54 دی

    // نسبتونه: M15 (1:2:4) یا M20 (1:1.5:3)
    double cPart = 1;
    double sPart = _concGrade.startsWith('M20') ? 1.5 : 2.0;
    double aPart = _concGrade.startsWith('M20') ? 3.0 : 4.0;
    double totalParts = cPart + sPart + aPart;

    double cementBags = ((dryVolume * cPart) / totalParts) / 0.035;
    double sandM3 = (dryVolume * sPart) / totalParts;
    double crushM3 = (dryVolume * aPart) / totalParts;

    // د چت او بیمونو اټکلي سیخ (1% د کانګریټو حجم، 7850 kg/m3 د فولادو کثافت)
    double steelKg = wetVolume * 0.01 * 7850;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildInfoBanner(
            'د چت (Slab)، تهداب یا کانګریټي فرش اندازه ورکړئ ترڅو سیمنټ، کرش (جغل)، شګه او سیخان معلوم شي.',
          ),
          const SizedBox(height: 12),
          _buildInputCard([
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _concLengthController,
                    label: 'اوږدوالی (متر)',
                    hint: 'مثلاً: 10',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    controller: _concWidthController,
                    label: 'پلنوالی (متر)',
                    hint: 'مثلاً: 8',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildTextField(
              controller: _concThicknessCm,
              label: 'پنډوالی یا ضخامت (سانتي متر)',
              hint: 'د چت لپاره معیاري 15 سانتي ده',
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _concGrade,
              dropdownColor: const Color(0xFF1B263B),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'د کانګریټو مارک (نسبت)',
                labelStyle: const TextStyle(color: Color(0xFFE0A96D)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              items: const [
                DropdownMenuItem(value: 'M20 (1:1.5:3)', child: Text('M20 (1:1.5:3) - د چت او ستنو لپاره')),
                DropdownMenuItem(value: 'M15 (1:2:4)', child: Text('M15 (1:2:4) - د فرش او تهداب لپاره')),
              ],
              onChanged: (val) => setState(() => _concGrade = val!),
            ),
          ]),
          const SizedBox(height: 16),
          if (wetVolume > 0) ...[
            _buildSummaryHeader('د کانګریټو حجم: ${wetVolume.toStringAsFixed(2)} متر مکعب'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1B263B),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE0A96D)),
              ),
              child: Column(
                children: [
                  _buildResultRow('د اړتیا وړ سیمنټ (۵۰ کیلو):', '${cementBags.ceil()} بوجۍ', highlight: true),
                  _buildResultRow('پاکه شګه:', '${sandM3.toStringAsFixed(2)} متر مکعب'),
                  _buildResultRow('کرش / جغل:', '${crushM3.toStringAsFixed(2)} متر مکعب'),
                  const Divider(color: Colors.white24),
                  _buildResultRow('اټکلي سیخان (فولاد):', '${steelKg.ceil()} کیلوګرام (${(steelKg / 1000).toStringAsFixed(2)} ټن)', highlight: true),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // =========================================================================
  // ۴. د بشپړ کور او اپارتمان اتومات تخمین
  // =========================================================================
  Widget _buildFullHouseTab() {
    double area = double.tryParse(_houseAreaController.text) ?? 0;
    int floors = int.tryParse(_floorsController.text) ?? 1;
    double totalBuiltArea = area * floors;

    // انجینري اوسطونه پر هر متر مربع ودانۍ:
    int estBricks = (totalBuiltArea * 380).ceil(); // د دیوالونو او تهداب خښتې
    double estCementBags = totalBuiltArea * 4.2; // ټول سیمنټ (اسکلېټ + خښتې + پلستر)
    double estSteelKg = totalBuiltArea * 38.0; // ټول سیخان
    double estSandM3 = totalBuiltArea * 0.45;
    double estCrushM3 = totalBuiltArea * 0.35;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildInfoBanner(
            'د ځمکې مساحت او د منزلونو شمېر ورکړئ؛ سیسټم د بشپړ کور یا اپارتمان ټول اساسي مواد اټکلوي.',
          ),
          const SizedBox(height: 12),
          _buildInputCard([
            _buildTextField(
              controller: _houseAreaController,
              label: 'د ودانۍ مساحت په یو منزل کې (متر مربع)',
              hint: 'مثلاً: 200 (۲ بسوې)',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _floorsController,
                    label: 'د منزلونو شمېر',
                    hint: 'مثلاً: 2',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildTextField(
                    controller: _roomsController,
                    label: 'د خونو شمېر',
                    hint: 'مثلاً: 6',
                  ),
                ),
              ],
            ),
          ]),
          const SizedBox(height: 16),
          if (totalBuiltArea > 0) ...[
            _buildSummaryHeader('د ودانۍ ټول مساحت: ${totalBuiltArea.toStringAsFixed(0)} متر مربع'),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF1B263B),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE0A96D)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'د بشپړې خام کارۍ (اسکلېټ او دیوالونو) اټکلي مواد:',
                    style: TextStyle(color: Color(0xFFE0A96D), fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const Divider(color: Colors.white24, height: 20),
                  _buildResultRow('پخې خښتې (ټوله ودانۍ):', '$estBricks دانې', highlight: true),
                  _buildResultRow('تور سیمنټ (۵۰ کیلو بوجۍ):', '${estCementBags.ceil()} بوجۍ', highlight: true),
                  _buildResultRow('فولادي سیخان:', '${(estSteelKg / 1000).toStringAsFixed(2)} ټن (${estSteelKg.ceil()} کیلو)'),
                  _buildResultRow('پاکه شګه:', '${estSandM3.toStringAsFixed(1)} متر مکعب'),
                  _buildResultRow('کرش / جغل:', '${estCrushM3.toStringAsFixed(1)} متر مکعب'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // =========================================================================
  // مرستندویه UI برخې
  // =========================================================================
  Widget _buildInfoBanner(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE0A96D).withOpacity(0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE0A96D).withOpacity(0.5)),
      ),
      child: Row(
        children: [
          const Icon(Icons.engineering_rounded, color: Color(0xFFE0A96D)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1B263B),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
  }) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: const TextStyle(color: Colors.white, fontSize: 16),
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(color: Color(0xFFE0A96D), fontSize: 13),
        hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.white24),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE0A96D)),
        ),
      ),
    );
  }

  Widget _buildSummaryHeader(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFE0A96D),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF0D1B2A),
          fontWeight: FontWeight.bold,
          fontSize: 15,
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: highlight ? const Color(0xFFE0A96D) : Colors.white,
              fontWeight: highlight ? FontWeight.bold : FontWeight.w600,
              fontSize: highlight ? 15 : 14,
            ),
          ),
        ],
      ),
    );
  }
}
