import 'package:flutter/material.dart';

class EngineeringCalculatorScreen extends StatefulWidget {
  final String lang;
  final bool hasSubscription;
  final int remainingEstimates;
  final bool isUnlimited;
  final Future<void> Function()? onEstimateConsumed;
  final VoidCallback onRequestSubscribe;

  const EngineeringCalculatorScreen({
    super.key,
    required this.lang,
    required this.hasSubscription,
    this.remainingEstimates = 0,
    this.isUnlimited = false,
    this.onEstimateConsumed,
    required this.onRequestSubscribe,
  });

  @override
  State<EngineeringCalculatorScreen> createState() =>
      _EngineeringCalculatorScreenState();
}

class _EngineeringCalculatorScreenState
    extends State<EngineeringCalculatorScreen> {
  // Categories matching the handwritten sheet + full building estimate:
  // 'full_boq', 'rcc', 'qalib', 'khishti', 'pcc', 'plaster', 'kashi', 'doors_windows', 'piping', 'wiring', 'ceiling', 'earthing'
  String _selectedCategory = 'full_boq';

  // Concrete / Mortar MPA Standards (الف = 250MPA, ب = 200MPA, ت/D = 150MPA)
  String _mpaGrade = '250'; // '250', '200', '150'

  // Units: 'cm' or 'mm'
  String _dimensionUnit = 'cm'; // 'cm', 'mm'

  // Inputs in cm (default) or mm
  final _lengthCtrl = TextEditingController(text: '1000'); // 1000 cm = 10 m
  final _widthCtrl = TextEditingController(text: '800'); // 800 cm = 8 m
  final _heightCtrl = TextEditingController(text: '396'); // 396 cm = 13 ft
  final _thicknessCtrl = TextEditingController(text: '15'); // 15 cm = 150 mm

  // RCC Sub-elements (چت Slab, بیم Beam, کالم Column, رینګ Ring)
  String _rccElement = 'slab'; // 'slab', 'beam', 'column', 'ring'

  // Plaster options
  bool _bothSidesPlaster = false;
  int _plasterThicknessMm = 12; // 12mm (نری) or 20mm (ډبل)

  // Space counts for Finishing / MEP (Rooms, Doors, Windows)
  final _roomsCountCtrl = TextEditingController(text: '4');
  final _doorsCountCtrl = TextEditingController(text: '6');
  final _windowsCountCtrl = TextEditingController(text: '8');

  Map<String, String> _results = {};
  Map<String, Map<String, String>> _groupedSections = {};

  String _tr(String ps, String fa, String en) {
    if (widget.lang == 'fa') return fa;
    if (widget.lang == 'en') return en;
    return ps;
  }

  double _toMeters(String text) {
    final val = double.tryParse(text) ?? 0;
    if (_dimensionUnit == 'mm') {
      return val / 1000.0;
    }
    return val / 100.0; // cm to meters
  }

  // Mix proportions based on MPA grade:
  // الف: 250 MPA (M25 -> 1 : 1 : 2, sum = 4)
  // ب: 200 MPA (M20 -> 1 : 1.5 : 3, sum = 5.5)
  // ت / D: 150 MPA (M15 -> 1 : 2 : 4, sum = 7)
  List<double> _getConcreteMixRatio() {
    if (_mpaGrade == '250') return [1.0, 1.0, 2.0];
    if (_mpaGrade == '200') return [1.0, 1.5, 3.0];
    return [1.0, 2.0, 4.0];
  }

  // Mortar ratio based on MPA grade:
  // الف: 250 MPA -> 1:3
  // ب: 200 MPA -> 1:4
  // ت / D: 150 MPA -> 1:5
  double _getMortarSandPart() {
    if (_mpaGrade == '250') return 3.0;
    if (_mpaGrade == '200') return 4.0;
    return 5.0;
  }

  String _getMpaLabel() {
    if (_mpaGrade == '250') {
      return _tr('الف: 250 MPA (لوړ مقاومت)', 'الف: 250 MPA (مقاومت بالا)', 'A: 250 MPA (High Strength)');
    } else if (_mpaGrade == '200') {
      return _tr('ب: 200 MPA (معیاري مقاومت)', 'ب: 200 MPA (مقاومت معیاری)', 'B: 200 MPA (Standard)');
    }
    return _tr('ت / D: 150 MPA (عادي مقاومت)', 'ت / D: 150 MPA (مقاومت عادی)', 'D: 150 MPA (Normal)');
  }

  Future<void> _calculate() async {
    if (!widget.hasSubscription || (!widget.isUnlimited && widget.remainingEstimates <= 0)) {
      widget.onRequestSubscribe();
      return;
    }

    final double l = _toMeters(_lengthCtrl.text);
    final double w = _toMeters(_widthCtrl.text);
    final double h = _toMeters(_heightCtrl.text);
    final double t = _toMeters(_thicknessCtrl.text);

    final int roomsCount = int.tryParse(_roomsCountCtrl.text) ?? 1;
    final int doorsCount = int.tryParse(_doorsCountCtrl.text) ?? 1;
    final int windowsCount = int.tryParse(_windowsCountCtrl.text) ?? 1;

    final mix = _getConcreteMixRatio();
    final double mixSum = mix[0] + mix[1] + mix[2];
    final double sandPart = _getMortarSandPart();
    final double mortarSum = 1.0 + sandPart;

    setState(() {
      _results.clear();
      _groupedSections.clear();

      if (_selectedCategory == 'rcc') {
        final double wetVol = l * w * t;
        final double dryVol = wetVol * 1.54;
        final int cementBags = ((dryVol * (mix[0] / mixSum)) * 28.8).ceil();
        final double sandM3 = dryVol * (mix[1] / mixSum);
        final double crushM3 = dryVol * (mix[2] / mixSum);

        // Rebar steel kg/m3 by RCC element:
        // چت (slab): ~95 kg/m3, بیم (beam): ~135 kg/m3, کالم (column): ~160 kg/m3, رینګ (ring): ~110 kg/m3
        double steelFactor = 95.0;
        if (_rccElement == 'beam') steelFactor = 135.0;
        if (_rccElement == 'column') steelFactor = 160.0;
        if (_rccElement == 'ring') steelFactor = 110.0;

        final double steelKg = wetVol * steelFactor;
        final double masonDays = wetVol * 0.45;
        final double helperDays = wetVol * 1.35;

        _results[_tr('معیار (MPA)', 'معیار (MPA)', 'Grade (MPA)')] = _getMpaLabel();
        _results[_tr('د RCC حجم', 'حجم RCC', 'RCC Volume')] = '${wetVol.toStringAsFixed(2)} m³';
        _results[_tr('سیخ ګول', 'سیخ گول', 'Rebar Steel')] = '${steelKg.toStringAsFixed(0)} kg';
        _results[_tr('تور سیمنټ (۵۰ کیلو)', 'سمنت سیاه (۵۰ کیلو)', 'Cement (50kg bags)')] = '$cementBags ${_tr('بوجۍ', 'بوجی', 'bags')}';
        _results[_tr('کرش / جغل', 'کرش / جغل', 'Crush / Aggregate')] = '${crushM3.toStringAsFixed(2)} m³';
        _results[_tr('شګه', 'ریگ', 'Sand')] = '${sandM3.toStringAsFixed(2)} m³';
        _results[_tr('کاریګر (استاد + مزدور)', 'کارگر (استاد + مزدور)', 'Labor (Mason + Helper)')] =
            '${masonDays.ceil()} ${_tr('استاد', 'استاد', 'Mason')} + ${helperDays.ceil()} ${_tr('مزدور', 'مزدور', 'Helper')}';
      } else if (_selectedCategory == 'qalib') {
        // قالب - د قالب مزدوري (ft = 13 default height = 3.96m)
        final double heightFt = h * 3.28084;
        final double areaSqM = l * w;
        final double areaSqFt = areaSqM * 10.7639;
        // Height adjustment factor relative to standard ft = 13
        final double heightFactor = heightFt > 13 ? (heightFt / 13.0) : 1.0;
        final double effectiveSqFt = areaSqFt * heightFactor;
        final int carpenterDays = (areaSqM / 12.0 * heightFactor).ceil();

        _results[_tr('د قالب لوړوالی (فټ)', 'ارتفاع قالب (فت)', 'Formwork Height (ft)')] = '${heightFt.toStringAsFixed(1)} ft';
        _results[_tr('د قالب مساحت (متر مربع)', 'مساحت قالب (متر مربع)', 'Shuttering Area (m²)')] = '${areaSqM.toStringAsFixed(2)} m²';
        _results[_tr('د قالب مساحت (فټ مربع)', 'مساحت قالب (فت مربع)', 'Shuttering Area (ft²)')] = '${effectiveSqFt.toStringAsFixed(1)} ft²';
        _results[_tr('د قالب کاریګر (نجار)', 'کارگر قالب‌بند (نجار)', 'Formwork Carpenters')] = '$carpenterDays ${_tr('نفره ورځې', 'نفر روز', 'man-days')}';
      } else if (_selectedCategory == 'khishti') {
        // خشتي - شګه، سیمنټ، کاریګر
        final double wallVol = l * h * t;
        final int bricks = (wallVol * 500).ceil();
        final double dryMortar = wallVol * 0.25 * 1.33;
        final int cementBags = ((dryMortar * (1.0 / mortarSum)) * 28.8).ceil();
        final double sandM3 = dryMortar * (sandPart / mortarSum);
        final int masonDays = (wallVol / 1.4).ceil();
        final int helperDays = (wallVol / 0.7).ceil();

        _results[_tr('معیار (MPA)', 'معیار (MPA)', 'Mortar Grade')] = _getMpaLabel();
        _results[_tr('د خشتي کار حجم', 'حجم کار خشتی', 'Masonry Volume')] = '${wallVol.toStringAsFixed(2)} m³';
        _results[_tr('پخې خښتې', 'خشت پخته', 'Fired Bricks')] = '$bricks ${_tr('دانې', 'دانه', 'pcs')}';
        _results[_tr('سیمنټ (۵۰ کیلو)', 'سمنت (۵۰ کیلو)', 'Cement (50kg)')] = '$cementBags ${_tr('بوجۍ', 'بوجی', 'bags')}';
        _results[_tr('شګه', 'ریگ', 'Sand')] = '${sandM3.toStringAsFixed(2)} m³';
        _results[_tr('کاریګر (استاد + مزدور)', 'کارگر (استاد + مزدور)', 'Labor')] =
            '$masonDays ${_tr('استاد', 'استاد', 'Mason')} + $helperDays ${_tr('مزدور', 'مزدور', 'Helper')}';
      } else if (_selectedCategory == 'pcc') {
        // PCC - جغل، سیمنټ، کاریګر
        final double wetVol = l * w * t;
        final double dryVol = wetVol * 1.54;
        final int cementBags = ((dryVol * (mix[0] / mixSum)) * 28.8).ceil();
        final double sandM3 = dryVol * (mix[1] / mixSum);
        final double gravelM3 = dryVol * (mix[2] / mixSum);
        final int laborDays = (wetVol * 1.2).ceil();

        _results[_tr('معیار (MPA)', 'معیار (MPA)', 'PCC Grade')] = _getMpaLabel();
        _results[_tr('د PCC حجم', 'حجم PCC', 'PCC Volume')] = '${wetVol.toStringAsFixed(2)} m³';
        _results[_tr('جغل', 'جغل', 'Gravel / Aggregate')] = '${gravelM3.toStringAsFixed(2)} m³';
        _results[_tr('شګه', 'ریگ', 'Sand')] = '${sandM3.toStringAsFixed(2)} m³';
        _results[_tr('سیمنټ (۵۰ کیلو)', 'سمنت (۵۰ کیلو)', 'Cement (50kg)')] = '$cementBags ${_tr('بوجۍ', 'بوجی', 'bags')}';
        _results[_tr('کاریګر', 'کارگر', 'Labor')] = '$laborDays ${_tr('نفره ورځې', 'نفر روز', 'man-days')}';
      } else if (_selectedCategory == 'plaster') {
        // فلستر - مواد (12mm نری / 20mm ډبل + دواړه خواوې)
        double area = l * h;
        if (_bothSidesPlaster) area *= 2.0;
        final double thickM = _plasterThicknessMm / 1000.0;
        final double dryMortar = area * thickM * 1.33;
        final int cementBags = ((dryMortar * (1.0 / mortarSum)) * 28.8).ceil();
        final double sandM3 = dryMortar * (sandPart / mortarSum);
        final int masonDays = (area / 14.0).ceil();

        _results[_tr('د پلستر مجموعي مساحت', 'مساحت مجموعی پلستر', 'Total Plaster Area')] = '${area.toStringAsFixed(2)} m²';
        _results[_tr('د پلستر پنډوالی', 'ضخامت پلستر', 'Plaster Thickness')] = '$_plasterThicknessMm mm';
        _results[_tr('معیار (MPA)', 'معیار (MPA)', 'Grade (MPA)')] = _getMpaLabel();
        _results[_tr('تور سیمنټ (۵۰ کیلو)', 'سمنت سیاه (۵۰ کیلو)', 'Black Cement (50kg)')] = '$cementBags ${_tr('بوجۍ', 'بوجی', 'bags')}';
        _results[_tr('میده شګه', 'ریگ میده', 'Fine Sand')] = '${sandM3.toStringAsFixed(2)} m³';
        _results[_tr('کاریګر (پلسترکار)', 'کارگر (پلسترکار)', 'Plaster Mason')] = '$masonDays ${_tr('نفره ورځې', 'نفر روز', 'man-days')}';
      } else if (_selectedCategory == 'kashi') {
        // کاشي کار - مواد
        final double area = l * w;
        final double tileWithWastage = area * 1.08;
        final int cementBags = (area * 0.22).ceil();
        final int groutKg = (area * 0.5).ceil();
        final int tileMasonDays = (area / 10.0).ceil();

        _results[_tr('د کاشي کار مساحت', 'مساحت کاشی‌کاری', 'Tiling Area')] = '${area.toStringAsFixed(2)} m²';
        _results[_tr('کاشي / سرامیک (۸٪ ضایعاتو سره)', 'کاشی / سرامیک (با ۸٪ ضایعات)', 'Tiles (incl. 8% wastage)')] =
            '${tileWithWastage.toStringAsFixed(2)} m²';
        _results[_tr('سیمنټ / چسپ (۵۰ کیلو)', 'سمنت / چسب کاشی', 'Cement / Adhesive')] = '$cementBags ${_tr('بوجۍ', 'بوجی', 'bags')}';
        _results[_tr('پوډر / ګروټ (Grout)', 'پودر درزگیر (Grout)', 'Tile Grout')] = '$groutKg kg';
        _results[_tr('کاشي کار استاد', 'استاد کاشی‌کار', 'Tile Mason')] = '$tileMasonDays ${_tr('نفره ورځې', 'نفر روز', 'man-days')}';
      } else if (_selectedCategory == 'doors_windows') {
        // دروازې کلکینان - مواد
        final double doorArea = doorsCount * 2.1; // ~2.1 m2 per door
        final double winArea = windowsCount * 2.25; // ~2.25 m2 per window
        final int hinges = doorsCount * 3 + windowsCount * 4;
        final int locks = doorsCount + windowsCount;
        final double glassM2 = winArea * 0.85;

        _results[_tr('دروازې (چوکاټ او پله)', 'دروازه‌ها (چهارچوب و لنگه)', 'Doors (Frame & Shutter)')] =
            '$doorsCount ${_tr('دانې', 'عدد', 'pcs')} (${doorArea.toStringAsFixed(1)} m²)';
        _results[_tr('کلکینان (PVC / المونیم / لرګي)', 'کلکین‌ها', 'Windows')] =
            '$windowsCount ${_tr('دانې', 'عدد', 'pcs')} (${winArea.toStringAsFixed(1)} m²)';
        _results[_tr('ښیښه (Glass)', 'شیشه', 'Window Glass')] = '${glassM2.toStringAsFixed(2)} m²';
        _results[_tr('قلفونه او لاستیان', 'قفل و دستگیره', 'Locks & Handles')] = '$locks ${_tr('سیټونه', 'سیت', 'sets')}';
        _results[_tr('قبضې (Hinges)', 'لولا (Hinges)', 'Hinges')] = '$hinges ${_tr('دانې', 'عدد', 'pcs')}';
      } else if (_selectedCategory == 'piping') {
        // پیپ کاري - مواد
        final double pprPipeM = roomsCount * 14.0;
        final double pvcDrainM = roomsCount * 9.0;
        final int fittings = roomsCount * 12;
        final int valves = roomsCount * 2;

        _results[_tr('د اوبو PPR پیپ (ګرم او یخ)', 'پیپ آب PPR (گرم و سرد)', 'PPR Water Pipe')] = '${pprPipeM.toStringAsFixed(0)} m';
        _results[_tr('د فاضلاب PVC پیپ (۴ او ۳ انچه)', 'پیپ فاضلاب PVC', 'PVC Drainage Pipe')] = '${pvcDrainM.toStringAsFixed(0)} m';
        _results[_tr('البو، ټي او ساکټونه (Fittings)', 'اتصالات (زانویی و سه‌راهی)', 'Pipe Fittings')] = '$fittings ${_tr('دانې', 'عدد', 'pcs')}';
        _results[_tr('والونه (Valves)', 'شیرآلات / وال', 'Control Valves')] = '$valves ${_tr('دانې', 'عدد', 'pcs')}';
      } else if (_selectedCategory == 'wiring') {
        // لین کشي - مواد
        final double floorArea = l * w;
        final double wire15M = floorArea * 2.2;
        final double wire25M = floorArea * 1.8;
        final double conduitM = floorArea * 1.5;
        final int boxes = roomsCount * 6;

        _results[_tr('لین 1.5mm (د ګروپونو لپاره)', 'سیم 1.5mm (روشنایی)', '1.5mm Lighting Wire')] = '${wire15M.toStringAsFixed(0)} m';
        _results[_tr('لین 2.5mm (د ساکیټونو لپاره)', 'سیم 2.5mm (ساکت‌ها)', '2.5mm Power Wire')] = '${wire25M.toStringAsFixed(0)} m';
        _results[_tr('برقي پیپ (Conduit)', 'لوله برق', 'Electrical Conduit Pipe')] = '${conduitM.toStringAsFixed(0)} m';
        _results[_tr('سویچ او ساکیټ بکسونه', 'بکس کلید و پریز', 'Switch & Socket Boxes')] = '$boxes ${_tr('دانې', 'عدد', 'pcs')}';
      } else if (_selectedCategory == 'ceiling') {
        // سیلینګ - مواد
        final double area = l * w;
        final int gypsumBoards = (area / 2.88 * 1.05).ceil(); // 1.2m x 2.4m = 2.88 m2
        final double mainChannelsM = area * 1.8;
        final int screws = (area * 22).ceil();
        final int puttyBags = (area / 18.0).ceil();

        _results[_tr('د سیلینګ مساحت', 'مساحت سیلینگ', 'Ceiling Area')] = '${area.toStringAsFixed(2)} m²';
        _results[_tr('جپسم بورډ تختې', 'تخته جپسم بورد', 'Gypsum Boards')] = '$gypsumBoards ${_tr('تختې', 'تخته', 'sheets')}';
        _results[_tr('اوسپنیز چینلونه (Profiles)', 'پروفیل و نبشی', 'Metal Channels')] = '${mainChannelsM.toStringAsFixed(0)} m';
        _results[_tr('پیچونه (Screws)', 'پیچ', 'Drywall Screws')] = '$screws ${_tr('دانې', 'عدد', 'pcs')}';
        _results[_tr('پوټین / ګچ', 'پوتین / گچ', 'Joint Compound / Putty')] = '$puttyBags ${_tr('بوجۍ', 'بوجی', 'bags')}';
      } else if (_selectedCategory == 'earthing') {
        // ارټینګ برخه او مواد
        final int copperRods = roomsCount > 4 ? 2 : 1;
        final double copperWireM = (l + w) + (copperRods * 6.0);
        final int charcoalKg = copperRods * 25;
        final int saltKg = copperRods * 25;

        _results[_tr('د مسو راډ (Copper Rod 16mm)', 'راد مسی ارتینگ', 'Copper Earth Rod')] = '$copperRods ${_tr('دانې', 'عدد', 'pcs')}';
        _results[_tr('د مسو لوڅ لین (25mm²)', 'سیم مسی ارتینگ', 'Bare Copper Cable (25mm²)')] = '${copperWireM.toStringAsFixed(0)} m';
        _results[_tr('د ارټینګ سکاره (Charcoal)', 'زغال ارتینگ', 'Earthing Charcoal')] = '$charcoalKg kg';
        _results[_tr('صنعتي مالګه (Salt)', 'نمک ارتینگ', 'Industrial Salt')] = '$saltKg kg';
        _results[_tr('د ارټینګ څاه او کلېمپونه', 'چاه ارتینگ و کلمپ', 'Earth Pit & Clamps')] = '$copperRods ${_tr('سیټ', 'سیت', 'set')}';
      } else if (_selectedCategory == 'full_boq') {
        // مکمل انجینري برآورد (د لاسلیک پاڼې ټولې برخې یوځای)
        final double floorArea = l * w;
        final double perimeter = 2 * (l + w);
        final double wallArea = perimeter * h;
        final double wallVol = wallArea * t;

        // 1. RCC (Slab + Beam + Column + Ring)
        final double slabVol = floorArea * 0.15;
        final double beamColRingVol = slabVol * 0.55;
        final double totalRccVol = slabVol + beamColRingVol;
        final double rccDry = totalRccVol * 1.54;
        final int rccCement = ((rccDry * (mix[0] / mixSum)) * 28.8).ceil();
        final double rccSand = rccDry * (mix[1] / mixSum);
        final double rccCrush = rccDry * (mix[2] / mixSum);
        final double slabSteel = slabVol * 95;
        final double beamSteel = (beamColRingVol * 0.45) * 135;
        final double colSteel = (beamColRingVol * 0.35) * 160;
        final double ringSteel = (beamColRingVol * 0.20) * 110;

        // 2. Qalib (ft = 13 reference)
        final double heightFt = h * 3.28084;
        final double qalibSqFt = (floorArea * 1.35) * 10.7639 * (heightFt > 13 ? heightFt / 13.0 : 1.0);

        // 3. Khishti
        final int bricks = (wallVol * 500).ceil();
        final double wallMortarDry = wallVol * 0.25 * 1.33;
        final int wallCement = ((wallMortarDry * (1.0 / mortarSum)) * 28.8).ceil();
        final double wallSand = wallMortarDry * (sandPart / mortarSum);

        // 4. PCC
        final double pccVol = floorArea * 0.10;
        final double pccDry = pccVol * 1.54;
        final int pccCement = ((pccDry * (1.0 / 7.0)) * 28.8).ceil();
        final double pccGravel = pccDry * (4.0 / 7.0);

        // 5. Plaster
        final double plasterArea = wallArea * 2.0 + floorArea;
        final double plasterDry = plasterArea * 0.015 * 1.33;
        final int plasterCement = ((plasterDry * (1.0 / mortarSum)) * 28.8).ceil();
        final double plasterSand = plasterDry * (sandPart / mortarSum);

        _groupedSections[_tr('۱. RCC (چت، بیم، کالم، رینګ)', '۱. RCC (سقف، بیم، کالم، رینگ)', '1. RCC Structure')] = {
          _tr('معیار (MPA)', 'معیار (MPA)', 'MPA Grade'): _getMpaLabel(),
          _tr('سیخ د چت (Slab)', 'سیخ سقف (Slab)', 'Slab Rebar'): '${slabSteel.toStringAsFixed(0)} kg',
          _tr('سیخ د بیم (Beam)', 'سیخ بیم (Beam)', 'Beam Rebar'): '${beamSteel.toStringAsFixed(0)} kg',
          _tr('سیخ د کالمونو (Column)', 'سیخ کالم‌ها', 'Column Rebar'): '${colSteel.toStringAsFixed(0)} kg',
          _tr('سیخ د رینګ (Ring)', 'سیخ رینگ', 'Ring / Ties Rebar'): '${ringSteel.toStringAsFixed(0)} kg',
          _tr('سیمنټ / کرش / شګه', 'سمنت / کرش / ریگ', 'Cement / Crush / Sand'):
              '$rccCement ${_tr('بوجۍ', 'بوجی', 'bags')} | ${rccCrush.toStringAsFixed(1)}m³ | ${rccSand.toStringAsFixed(1)}m³',
        };

        _groupedSections[_tr('۲. قالب او مزدوري (ft = ${heightFt.toStringAsFixed(1)})', '۲. قالب و مزدوری', '2. Formwork (Qalib)')] = {
          _tr('د قالب مساحت', 'مساحت قالب', 'Formwork Area'): '${qalibSqFt.toStringAsFixed(0)} ft²',
          _tr('قالب کاریګر', 'کارگر قالب‌بند', 'Carpenters'): '${(floorArea / 10).ceil()} ${_tr('نفره ورځې', 'نفر روز', 'man-days')}',
        };

        _groupedSections[_tr('۳. خشتي کار او PCC', '۳. کار خشتی و PCC', '3. Masonry & PCC')] = {
          _tr('پخې خښتې', 'خشت پخته', 'Fired Bricks'): '$bricks ${_tr('دانې', 'دانه', 'pcs')}',
          _tr('خشتي سیمنټ او شګه', 'سمنت و ریگ خشتی', 'Masonry Cement & Sand'):
              '$wallCement ${_tr('بوجۍ', 'بوجی', 'bags')} | ${wallSand.toStringAsFixed(1)} m³',
          _tr('PCC سیمنټ او جغل', 'سمنت و جغل PCC', 'PCC Cement & Gravel'):
              '$pccCement ${_tr('بوجۍ', 'بوجی', 'bags')} | ${pccGravel.toStringAsFixed(1)} m³',
        };

        _groupedSections[_tr('۴. فلستر او کاشي کار', '۴. پلستر و کاشی‌کاری', '4. Plaster & Tiling')] = {
          _tr('پلستر سیمنټ او شګه', 'سمنت و ریگ پلستر', 'Plaster Cement & Sand'):
              '$plasterCement ${_tr('بوجۍ', 'بوجی', 'bags')} | ${plasterSand.toStringAsFixed(1)} m³',
          _tr('کاشي / سرامیک', 'کاشی / سرامیک', 'Ceramic Tiles'): '${(floorArea * 1.08).toStringAsFixed(1)} m²',
        };

        _groupedSections[_tr('۵. دروازې، پیپ کاري، لین کشي، سیلینګ، ارټینګ', '۵. دروازه، پیپ‌کاری، برق، سیلینگ، ارتینگ', '5. Doors, MEP, Ceiling & Earthing')] = {
          _tr('دروازې او کلکینان', 'دروازه و کلکین', 'Doors & Windows'):
              '$doorsCount ${_tr('دروازې', 'دروازه', 'doors')} | $windowsCount ${_tr('کلکینان', 'کلکین', 'windows')}',
          _tr('پیپ کاري (PPR + PVC)', 'پیپ‌کاری', 'Plumbing Pipes'):
              '${roomsCount * 14}m PPR | ${roomsCount * 9}m PVC',
          _tr('لین کشي (1.5mm + 2.5mm)', 'سیم‌کشی برق', 'Electrical Wiring'):
              '${(floorArea * 4.0).toStringAsFixed(0)} m',
          _tr('سیلینګ جپسم بورډ', 'سیلینگ جپسم بورد', 'Gypsum Ceiling'):
              '${(floorArea / 2.88 * 1.05).ceil()} ${_tr('تختې', 'تخته', 'sheets')}',
          _tr('ارټینګ سیټ', 'سیستم ارتینگ', 'Earthing System'):
              '${roomsCount > 4 ? 2 : 1} ${_tr('بشپړ سیټ', 'سیت کامل', 'complete set')}',
        };
      }
    });

    if (widget.onEstimateConsumed != null) {
      await widget.onEstimateConsumed!();
    }
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);

    final categories = [
      {'id': 'full_boq', 'label': _tr('مکمل برآورد (ټول)', 'برآورد مکمل (همه)', 'Full Estimate (All)')},
      {'id': 'rcc', 'label': _tr('RCC (چت، بیم، کالم، رینګ)', 'RCC (سقف، بیم، کالم)', 'RCC Concrete')},
      {'id': 'qalib', 'label': _tr('قالب (ft=13)', 'قالب‌بندی (ft=13)', 'Formwork (Qalib)')},
      {'id': 'khishti', 'label': _tr('خشتي کار', 'کار خشتی', 'Brick Masonry')},
      {'id': 'pcc', 'label': _tr('PCC کانکریټ', 'کانکریت PCC', 'PCC Concrete')},
      {'id': 'plaster', 'label': _tr('فلستر', 'پلستر', 'Plaster')},
      {'id': 'kashi', 'label': _tr('کاشي کار', 'کاشی‌کاری', 'Tile Work')},
      {'id': 'doors_windows', 'label': _tr('دروازې کلکینان', 'دروازه و کلکین', 'Doors & Windows')},
      {'id': 'piping', 'label': _tr('پیپ کاري', 'پیپ‌کاری', 'Piping / Plumbing')},
      {'id': 'wiring', 'label': _tr('لین کشي', 'لین‌کشی برق', 'Electrical Wiring')},
      {'id': 'ceiling', 'label': _tr('سیلینګ', 'سیلینگ', 'Ceiling')},
      {'id': 'earthing', 'label': _tr('ارټینګ', 'ارتینگ', 'Earthing')},
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Subscription / Quota Status Card
          if (!widget.hasSubscription || (!widget.isUnlimited && widget.remainingEstimates <= 0))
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
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                ),
                subtitle: Text(
                  _tr(
                    'ورځنی (2,000 AFN / 2 برآوردونه)، اونیز (12,000 AFN / 15) یا میاشتنی (50,000 AFN / 65).',
                    'روزانه (2,000 AFN / 2 برآورد)، هفته‌وار (12,000 AFN / 15) یا ماهانه (50,000 AFN / 65).',
                    'Daily (2,000 AFN / 2), Weekly (12,000 / 15), or Monthly (50,000 / 65).',
                  ),
                  style: const TextStyle(color: Colors.black87, fontSize: 12),
                ),
                trailing: ElevatedButton(
                  onPressed: widget.onRequestSubscribe,
                  child: Text(_tr('فعالول', 'فعال‌سازی', 'Unlock')),
                ),
              ),
            )
          else if (!widget.isUnlimited)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.teal.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.teal),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _tr('پاتې برآوردونه:', 'برآوردهای باقی‌مانده:', 'Remaining Estimates:'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    '${widget.remainingEstimates}',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.teal),
                  ),
                ],
              ),
            ),

          // Category Selector
          DropdownButtonFormField<String>(
            value: _selectedCategory,
            decoration: InputDecoration(
              labelText: _tr('د ساختماني برخې انتخاب', 'انتخاب بخش ساختمانی', 'Select Engineering Section'),
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.engineering, color: navy),
            ),
            items: categories
                .map((c) => DropdownMenuItem(value: c['id'], child: Text(c['label']!)))
                .toList(),
            onChanged: (v) {
              setState(() {
                _selectedCategory = v!;
                _results.clear();
                _groupedSections.clear();
              });
            },
          ),
          const SizedBox(height: 12),

          // MPA Grade Selector: الف (250MPA), ب (200MPA), ت/D (150MPA)
          Text(
            _tr('د کانکریټ او مسالې معیار (MPA):', 'معیار کانکریت و مصالح (MPA):', 'Strength Grade (MPA):'),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 6),
          SegmentedButton<String>(
            segments: [
              ButtonSegment(
                value: '250',
                label: Text(_tr('الف: 250MPA', 'الف: 250MPA', 'A: 250MPA')),
              ),
              ButtonSegment(
                value: '200',
                label: Text(_tr('ب: 200MPA', 'ب: 200MPA', 'B: 200MPA')),
              ),
              ButtonSegment(
                value: '150',
                label: Text(_tr('ت/D: 150MPA', 'ت/D: 150MPA', 'D: 150MPA')),
              ),
            ],
            selected: {_mpaGrade},
            onSelectionChanged: (v) => setState(() => _mpaGrade = v.first),
          ),
          const SizedBox(height: 12),

          // Dimension Unit Selector: سانتي متر (cm) or ملي متر (mm)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _tr('د اندازې واحد:', 'واحد اندازه‌گیری:', 'Dimension Unit:'),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                    value: 'cm',
                    label: Text(_tr('سانتي متر (cm)', 'سانتی‌متر (cm)', 'Centimeter (cm)')),
                  ),
                  ButtonSegment(
                    value: 'mm',
                    label: Text(_tr('ملي متر (mm)', 'میلی‌متر (mm)', 'Millimeter (mm)')),
                  ),
                ],
                selected: {_dimensionUnit},
                onSelectionChanged: (v) {
                  setState(() {
                    final oldUnit = _dimensionUnit;
                    final newUnit = v.first;
                    if (oldUnit != newUnit) {
                      final factor = newUnit == 'mm' ? 10.0 : 0.1;
                      for (final ctrl in [_lengthCtrl, _widthCtrl, _heightCtrl, _thicknessCtrl]) {
                        final val = double.tryParse(ctrl.text);
                        if (val != null) {
                          ctrl.text = (val * factor).toStringAsFixed(0);
                        }
                      }
                      _dimensionUnit = newUnit;
                    }
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 12),

          // RCC sub-selector
          if (_selectedCategory == 'rcc') ...[
            DropdownButtonFormField<String>(
              value: _rccElement,
              decoration: InputDecoration(
                labelText: _tr('د RCC برخه', 'بخش RCC', 'RCC Element'),
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(value: 'slab', child: Text(_tr('چت (Slab)', 'سقف (Slab)', 'Slab'))),
                DropdownMenuItem(value: 'beam', child: Text(_tr('بیم (Beam)', 'بیم (Beam)', 'Beam'))),
                DropdownMenuItem(value: 'column', child: Text(_tr('کالمونه (Columns)', 'کالم‌ها (Columns)', 'Columns'))),
                DropdownMenuItem(value: 'ring', child: Text(_tr('رینګ (Ring)', 'رینگ (Ring)', 'Ring'))),
              ],
              onChanged: (v) => setState(() => _rccElement = v!),
            ),
            const SizedBox(height: 12),
          ],

          // Plaster thickness (12mm نری / 20mm ډبل) & Both sides toggle
          if (_selectedCategory == 'plaster') ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_tr('د دیوال دواړه خواوې (دننه او بهر)', 'هر دو طرف دیوار (داخل و بیرون)', 'Both Sides of Wall')),
              value: _bothSidesPlaster,
              onChanged: (v) => setState(() => _bothSidesPlaster = v),
            ),
            SegmentedButton<int>(
              segments: [
                ButtonSegment(
                  value: 12,
                  label: Text(_tr('نری (12mm)', 'نازک (12mm)', 'Thin (12mm)')),
                ),
                ButtonSegment(
                  value: 20,
                  label: Text(_tr('ډبل (20mm)', 'دبل (20mm)', 'Double (20mm)')),
                ),
              ],
              selected: {_plasterThicknessMm},
              onSelectionChanged: (v) => setState(() => _plasterThicknessMm = v.first),
            ),
            const SizedBox(height: 12),
          ],

          // Dimensions Inputs (cm or mm)
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _lengthCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: '${_tr('اوږدوالی', 'طول', 'Length')} ($_dimensionUnit)',
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _widthCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: '${_tr('سور / عرض', 'عرض', 'Width')} ($_dimensionUnit)',
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _heightCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: '${_tr('لوړوالی', 'ارتفاع', 'Height')} ($_dimensionUnit)',
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _thicknessCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: '${_tr('پنډوالی / ضخامت', 'ضخامت', 'Thickness')} ($_dimensionUnit)',
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),

          // Rooms / Doors / Windows counts for full_boq or MEP/Doors
          if (_selectedCategory == 'full_boq' ||
              _selectedCategory == 'doors_windows' ||
              _selectedCategory == 'piping' ||
              _selectedCategory == 'wiring' ||
              _selectedCategory == 'earthing') ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _roomsCountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: _tr('کوټې', 'اطاق‌ها', 'Rooms'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _doorsCountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: _tr('دروازې', 'دروازه‌ها', 'Doors'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _windowsCountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: _tr('کلکینان', 'کلکین‌ها', 'Windows'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: navy,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _calculate,
            icon: const Icon(Icons.calculate, color: gold),
            label: Text(
              _tr('انجینري محاسبه کول', 'محاسبه انجنیری', 'Calculate Engineering Estimate'),
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 16),

          // Single Section Results
          if (_results.isNotEmpty)
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _tr('د برآورد پایلې:', 'نتایج برآورد:', 'Estimate Results:'),
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.teal),
                    ),
                    const Divider(),
                    ..._results.entries.map(
                      (e) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w500))),
                            Text(
                              e.value,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Full BOQ Grouped Sections Results
          if (_groupedSections.isNotEmpty)
            ..._groupedSections.entries.map(
              (section) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        section.key,
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: navy),
                      ),
                      const Divider(),
                      ...section.value.entries.map(
                        (item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(child: Text(item.key, style: const TextStyle(fontSize: 13))),
                              Text(
                                item.value,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.teal),
                              ),
                            ],
                          ),
                        ),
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
