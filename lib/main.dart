import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ShariParakhtiaApp());
}

enum AppLang { ps, fa, en }

class ShariParakhtiaApp extends StatefulWidget {
  const ShariParakhtiaApp({super.key});

  @override
  State<ShariParakhtiaApp> createState() => _ShariParakhtiaAppState();
}

class _ShariParakhtiaAppState extends State<ShariParakhtiaApp> {
  AppLang currentLang = AppLang.ps;
  bool isDarkMode = false;

  void changeLang(AppLang lang) {
    setState(() {
      currentLang = lang;
    });
  }

  void toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = currentLang != AppLang.en;
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shari Parakhtia',
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          secondary: gold,
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F6F9),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          secondary: gold,
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xFF12161F),
        cardColor: const Color(0xFF1C2331),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: Directionality(
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: InternetGate(
          lang: currentLang,
          onLangChanged: changeLang,
          isDarkMode: isDarkMode,
          onToggleTheme: toggleTheme,
        ),
      ),
    );
  }
}

class InternetGate extends StatefulWidget {
  final AppLang lang;
  final ValueChanged<AppLang> onLangChanged;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const InternetGate({
    super.key,
    required this.lang,
    required this.onLangChanged,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<InternetGate> createState() => _InternetGateState();
}

class _InternetGateState extends State<InternetGate> {
  bool? hasInternet;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    checkConnection();
    _timer = Timer.periodic(const Duration(seconds: 6), (_) => checkConnection());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> checkConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 4));
      final connected = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      if (mounted && hasInternet != connected) {
        setState(() => hasInternet = connected);
      }
    } catch (_) {
      if (mounted && hasInternet != false) {
        setState(() => hasInternet = false);
      }
    }
  }

  String tr(String ps, String fa, String en) {
    if (widget.lang == AppLang.ps) return ps;
    if (widget.lang == AppLang.fa) return fa;
    return en;
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);

    if (hasInternet == null) {
      return const Scaffold(
        backgroundColor: navy,
        body: Center(
          child: CircularProgressIndicator(color: gold),
        ),
      );
    }

    if (hasInternet == false) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          title: Text(tr('ښاري پراختيا', 'شهری پراختیا', 'Shari Parakhtia')),
          actions: [
            IconButton(
              onPressed: widget.onToggleTheme,
              tooltip: widget.isDarkMode ? 'Light Mode' : 'Dark Mode',
              icon: Icon(
                widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                color: gold,
              ),
            ),
          ],
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wifi_off_rounded, size: 84, color: Colors.redAccent),
                const SizedBox(height: 16),
                Text(
                  tr(
                    'انټرنیټ نشته!',
                    'انترنت وصل نیست!',
                    'No Internet Connection!',
                  ),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: widget.isDarkMode ? Colors.white : navy,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  tr(
                    'دا اپلیکیشن یوازې په انټرنیټ سره کار کوي. مهرباني وکړئ خپل انټرنیټ چالان کړئ او بیا هڅه وکړئ.',
                    'این اپلیکیشن تنها با انترنت کار می‌کند. لطفاً انترنت خود را روشن کنید و دوباره تلاش نمایید.',
                    'This app requires an active internet connection. Please turn on your internet and try again.',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: widget.isDarkMode ? Colors.white70 : Colors.black54,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: navy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    setState(() => hasInternet = null);
                    checkConnection();
                  },
                  icon: const Icon(Icons.refresh),
                  label: Text(
                    tr('بیا هڅه وکړئ', 'تلاش مجدد', 'Try Again'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return MainScreen(
      lang: widget.lang,
      onLangChanged: widget.onLangChanged,
      isDarkMode: widget.isDarkMode,
      onToggleTheme: widget.onToggleTheme,
    );
  }
}

class PropertyItem {
  final String docId;
  final String id;
  final String titlePs;
  final String titleFa;
  final String titleEn;
  final String catKey;
  final String dealPs;
  final String dealFa;
  final String dealEn;
  final String price;
  final String locationPs;
  final String locationFa;
  final String locationEn;
  final String area;
  final String rooms;
  final String docPs;
  final String docFa;
  final String docEn;
  final String descPs;
  final String descFa;
  final String descEn;

  const PropertyItem({
    this.docId = '',
    required this.id,
    required this.titlePs,
    required this.titleFa,
    required this.titleEn,
    required this.catKey,
    required this.dealPs,
    required this.dealFa,
    required this.dealEn,
    required this.price,
    required this.locationPs,
    required this.locationFa,
    required this.locationEn,
    required this.area,
    required this.rooms,
    required this.docPs,
    required this.docFa,
    required this.docEn,
    required this.descPs,
    required this.descFa,
    required this.descEn,
  });

  factory PropertyItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PropertyItem(
      docId: doc.id,
      id: data['id'] ?? 'SP-NEW',
      titlePs: data['titlePs'] ?? '',
      titleFa: data['titleFa'] ?? data['titlePs'] ?? '',
      titleEn: data['titleEn'] ?? data['titlePs'] ?? '',
      catKey: data['catKey'] ?? 'house',
      dealPs: data['dealPs'] ?? 'د خرڅلاو لپاره',
      dealFa: data['dealFa'] ?? 'برای فروش',
      dealEn: data['dealEn'] ?? 'For Sale',
      price: data['price'] ?? '',
      locationPs: data['locationPs'] ?? '',
      locationFa: data['locationFa'] ?? data['locationPs'] ?? '',
      locationEn: data['locationEn'] ?? data['locationPs'] ?? '',
      area: data['area'] ?? '',
      rooms: data['rooms'] ?? '',
      docPs: data['docPs'] ?? 'شرعي قباله',
      docFa: data['docFa'] ?? 'قباله شرعی',
      docEn: data['docEn'] ?? 'Official Deed',
      descPs: data['descPs'] ?? '',
      descFa: data['descFa'] ?? data['descPs'] ?? '',
      descEn: data['descEn'] ?? data['descPs'] ?? '',
    );
  }

  IconData get icon {
    switch (catKey) {
      case 'apartment':
        return Icons.apartment;
      case 'commercial':
        return Icons.store_mall_directory;
      case 'land':
        return Icons.landscape;
      case 'construction':
        return Icons.engineering;
      default:
        return Icons.villa;
    }
  }

  String title(AppLang l) =>
      l == AppLang.ps ? titlePs : (l == AppLang.fa ? titleFa : titleEn);
  String deal(AppLang l) =>
      l == AppLang.ps ? dealPs : (l == AppLang.fa ? dealFa : dealEn);
  String location(AppLang l) =>
      l == AppLang.ps ? locationPs : (l == AppLang.fa ? locationFa : locationEn);
  String doc(AppLang l) =>
      l == AppLang.ps ? docPs : (l == AppLang.fa ? docFa : docEn);
  String desc(AppLang l) =>
      l == AppLang.ps ? descPs : (l == AppLang.fa ? descFa : descEn);
}

class MainScreen extends StatefulWidget {
  final AppLang lang;
  final ValueChanged<AppLang> onLangChanged;
  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  const MainScreen({
    super.key,
    required this.lang,
    required this.onLangChanged,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tabIndex = 0;
  String selectedCat = 'all';
  String query = '';

  final _titleCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _addressDetailCtrl = TextEditingController();
  final _areaCtrl = TextEditingController();
  final _roomsCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  String newCat = 'house';
  String newDeal = 'sale';
  String selectedCurrency = 'AFN';
  String selectedProvince = 'کندهار';
  String selectedAreaUnit = 'متر مربع (m²)';
  bool isSaving = false;

  static const List<Map<String, String>> currencies = [
    {'code': 'AFN', 'label': 'AFN - افغاني (؋)'},
    {'code': 'USD', 'label': 'USD - امریکایي ډالر (\$)'},
    {'code': 'PKR', 'label': 'PKR - پاکستانۍ کلدارې (Rs)'},
    {'code': 'IRR', 'label': 'IRR - ایراني تومان / ریال'},
    {'code': 'AED', 'label': 'AED - اماراتي درهم'},
    {'code': 'SAR', 'label': 'SAR - سعودي ریال'},
    {'code': 'EUR', 'label': 'EUR - یورو (€)'},
    {'code': 'GBP', 'label': 'GBP - برتانوي پونډ (£)'},
    {'code': 'INR', 'label': 'INR - هندي روپۍ (₹)'},
    {'code': 'TRY', 'label': 'TRY - ترکي لیره (₺)'},
    {'code': 'CAD', 'label': 'CAD - کاناډایي ډالر'},
    {'code': 'AUD', 'label': 'AUD - اسټرالیایي ډالر'},
    {'code': 'CNY', 'label': 'CNY - چینایي یوان (¥)'},
    {'code': 'RUB', 'label': 'RUB - روسي روبل (₽)'},
    {'code': 'QAR', 'label': 'QAR - قطري ریال'},
    {'code': 'KWD', 'label': 'KWD - کویټي دینار'},
    {'code': 'OMR', 'label': 'OMR - عماني ریال'},
    {'code': 'BHD', 'label': 'BHD - بحریني دینار'},
    {'code': 'UZS', 'label': 'UZS - ازبکستاني سوم'},
    {'code': 'TJS', 'label': 'TJS - تاجکستاني سوموني'},
    {'code': 'TMT', 'label': 'TMT - ترکمنستاني منات'},
    {'code': 'CHF', 'label': 'CHF - سویسي فرانک'},
    {'code': 'JPY', 'label': 'JPY - جاپاني ین (¥)'},
    {'code': 'SEK', 'label': 'SEK - سویډني کرون'},
    {'code': 'NOK', 'label': 'NOK - ناروېژي کرون'},
  ];

  static const List<String> afghanProvinces = [
    'کندهار',
    'کابل',
    'هرات',
    'بلخ',
    'ننګرهار',
    'هلمند',
    'غزني',
    'کندز',
    'خوست',
    'پکتیا',
    'پکتیکا',
    'زابل',
    'ارزګان',
    'فراه',
    'نیمروز',
    'بادغیس',
    'فاریاب',
    'جوزجان',
    'سرپل',
    'سمنګان',
    'بغلان',
    'تخار',
    'بدخشان',
    'بامیان',
    'دایکندي',
    'غور',
    'وردګ',
    'لوګر',
    'پروان',
    'کاپیسا',
    'پنجشیر',
    'لغمان',
    'کونړ',
    'نورستان',
  ];

  static const List<String> areaUnits = [
    'متر مربع (m²)',
    'متر (m)',
    'بسوه (Biswa)',
    'جریب (Jerib)',
    'هکتار (Hectare)',
    'فوټ مربع (sq ft)',
    'ګز مربع (sq yd)',
    'نمره / پلاټ (Plot)',
  ];

  String tr(String ps, String fa, String en) {
    if (widget.lang == AppLang.ps) return ps;
    if (widget.lang == AppLang.fa) return fa;
    return en;
  }

  Future<void> openWhatsApp(String text) async {
    final encoded = Uri.encodeComponent(text);
    final url = Uri.parse('https://wa.me/93707065851?text=$encoded');
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr(
              'واټساپ خلاص نشو',
              'واتساپ باز نشد',
              'Could not open WhatsApp',
            )),
          ),
        );
      }
    }
  }

  Future<void> saveToFirebase() async {
    if (_titleCtrl.text.trim().isEmpty || _priceCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text(tr(
            'مهرباني وکړئ عنوان او بیه ولیکئ!',
            'لطفاً عنوان و قیمت را وارد کنید!',
            'Please fill in Title and Price!',
          )),
        ),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final randomCode = 'SP-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
      final fullLocation = _addressDetailCtrl.text.trim().isEmpty
          ? selectedProvince
          : '$selectedProvince، ${_addressDetailCtrl.text.trim()}';
      final fullPrice = '${_priceCtrl.text.trim()} $selectedCurrency';
      final fullArea = _areaCtrl.text.trim().isEmpty
          ? '-'
          : '${_areaCtrl.text.trim()} $selectedAreaUnit';

      await FirebaseFirestore.instance.collection('properties').add({
        'id': randomCode,
        'titlePs': _titleCtrl.text.trim(),
        'titleFa': _titleCtrl.text.trim(),
        'titleEn': _titleCtrl.text.trim(),
        'catKey': newCat,
        'dealPs': newDeal == 'sale' ? 'د خرڅلاو لپاره' : 'د کرایې لپاره',
        'dealFa': newDeal == 'sale' ? 'برای فروش' : 'برای کرایه',
        'dealEn': newDeal == 'sale' ? 'For Sale' : 'For Rent',
        'price': fullPrice,
        'locationPs': fullLocation,
        'locationFa': fullLocation,
        'locationEn': fullLocation,
        'area': fullArea,
        'rooms': _roomsCtrl.text.trim().isEmpty ? '-' : _roomsCtrl.text.trim(),
        'docPs': 'شرعي قباله',
        'docFa': 'قباله شرعی',
        'docEn': 'Verified Deed',
        'descPs': _descCtrl.text.trim(),
        'descFa': _descCtrl.text.trim(),
        'descEn': _descCtrl.text.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

      _titleCtrl.clear();
      _priceCtrl.clear();
      _addressDetailCtrl.clear();
      _areaCtrl.clear();
      _roomsCtrl.clear();
      _descCtrl.clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text(tr(
              'ملکیت په بریالیتوب سره په Firebase کې ثبت شو!',
              'ملکیت با موفقیت در Firebase ثبت شد!',
              'Property saved to Firebase successfully!',
            )),
          ),
        );
        setState(() {
          tabIndex = 0;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text('Error: $e'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        titleSpacing: 12,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/logo.png',
                width: 34,
                height: 34,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) =>
                    const Icon(Icons.apartment, color: gold, size: 30),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                tr('ښاري پراختيا', 'شهری پراختیا', 'Shari Parakhtia'),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
        actions: [
          // 5. Dark Mode / Light Mode Toggle Button on Main Screen
          IconButton(
            onPressed: widget.onToggleTheme,
            tooltip: widget.isDarkMode
                ? tr('روښانه حالت', 'حالت روشن', 'Light Mode')
                : tr('تیاره حالت', 'حالت تاریک', 'Dark Mode'),
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: gold.withValues(alpha: 0.2),
                shape: BoxShape.circle,
                border: Border.all(color: gold),
              ),
              child: Icon(
                widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                color: gold,
                size: 18,
              ),
            ),
          ),
          PopupMenuButton<AppLang>(
            initialValue: widget.lang,
            onSelected: widget.onLangChanged,
            tooltip: 'Language',
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: gold.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: gold),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.language, color: gold, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    widget.lang == AppLang.ps
                        ? 'پښتو'
                        : (widget.lang == AppLang.fa ? 'دري' : 'EN'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            itemBuilder: (context) => const [
              PopupMenuItem(value: AppLang.ps, child: Text('پښتو (Pashto)')),
              PopupMenuItem(value: AppLang.fa, child: Text('دري (Dari)')),
              PopupMenuItem(value: AppLang.en, child: Text('English')),
            ],
          ),
        ],
      ),
      body: tabIndex == 0
          ? buildExplore()
          : tabIndex == 1
              ? buildSubmitProperty()
              : buildAbout(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabIndex,
        onDestinationSelected: (i) => setState(() => tabIndex = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_work_outlined),
            selectedIcon: const Icon(Icons.home_work),
            label: tr('ملکیتونه', 'ملکیت‌ها', 'Properties'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.add_business_outlined),
            selectedIcon: const Icon(Icons.add_business),
            label: tr('ملکیت ثبتول', 'ثبت ملکیت', 'Post Property'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.business_outlined),
            selectedIcon: const Icon(Icons.business),
            label: tr('زموږ په اړه', 'درباره ما', 'About Us'),
          ),
        ],
      ),
    );
  }

  Widget buildExplore() {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);

    final cats = [
      {'key': 'all', 'label': tr('ټول', 'همه', 'All')},
      {'key': 'house', 'label': tr('کورونه', 'حویلی‌ها', 'Houses')},
      {'key': 'apartment', 'label': tr('اپارتمانونه', 'آپارتمان', 'Apartments')},
      {'key': 'commercial', 'label': tr('تجارتي', 'تجارتی', 'Commercial')},
      {'key': 'land', 'label': tr('ځمکې', 'زمین‌ها', 'Land')},
      {'key': 'construction', 'label': tr('ساختماني', 'ساختمانی', 'Construction')},
    ];

    return Column(
      children: [
        Container(
          color: navy,
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
          child: TextField(
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: tr(
                'کور، ځمکه، اپارتمان یا ولایت ولټوئ...',
                'جستجوی خانه، زمین یا ولایت...',
                'Search house, land, province...',
              ),
              hintStyle: const TextStyle(color: Colors.white70),
              prefixIcon: const Icon(Icons.search, color: gold),
              filled: true,
              fillColor: Colors.white12,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (v) => setState(() => query = v),
          ),
        ),
        SizedBox(
          height: 54,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            itemCount: cats.length,
            itemBuilder: (context, index) {
              final c = cats[index];
              final isSel = selectedCat == c['key'];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(c['label']!),
                  selected: isSel,
                  selectedColor: widget.isDarkMode ? gold : navy,
                  labelStyle: TextStyle(
                    color: isSel
                        ? (widget.isDarkMode ? navy : Colors.white)
                        : (widget.isDarkMode ? Colors.white : Colors.black87),
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (_) => setState(() => selectedCat = c['key']!),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('properties')
                .orderBy('createdAt', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              final docs = snapshot.data?.docs ?? [];
              final firebaseItems =
                  docs.map((d) => PropertyItem.fromFirestore(d)).toList();

              final filtered = firebaseItems.where((item) {
                final catMatch =
                    selectedCat == 'all' || item.catKey == selectedCat;
                final q = query.toLowerCase();
                final textMatch =
                    item.title(widget.lang).toLowerCase().contains(q) ||
                        item.location(widget.lang).toLowerCase().contains(q) ||
                        item.id.toLowerCase().contains(q);
                return catMatch && textMatch;
              }).toList();

              if (filtered.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      tr(
                        'تر اوسه کوم ملکیت نه دی ثبت شوی. د "ملکیت ثبتول" له برخې څخه نوی جایداد اضافه کړئ.',
                        'هنوز ملکیتی ثبت نشده است. از بخش "ثبت ملکیت" یک ملکیت اضافه کنید.',
                        'No properties posted yet. Add one from the "Post Property" tab.',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.grey, fontSize: 15),
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final item = filtered[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 14),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => openDetails(item),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            height: 140,
                            decoration: const BoxDecoration(
                              color: navy,
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(16),
                              ),
                            ),
                            child: Stack(
                              children: [
                                Center(
                                  child: Icon(
                                    item.icon,
                                    size: 72,
                                    color: gold,
                                  ),
                                ),
                                Positioned(
                                  top: 12,
                                  right: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: gold,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      item.deal(widget.lang),
                                      style: const TextStyle(
                                        color: navy,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 12,
                                  left: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black45,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      item.id,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.title(widget.lang),
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      item.price,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: widget.isDarkMode
                                            ? gold
                                            : const Color(0xFFB4860B),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        item.location(widget.lang),
                                        style:
                                            const TextStyle(color: Colors.grey),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Icon(Icons.square_foot,
                                        size: 16,
                                        color: widget.isDarkMode ? gold : navy),
                                    const SizedBox(width: 4),
                                    Text(item.area),
                                    const SizedBox(width: 16),
                                    Icon(Icons.meeting_room,
                                        size: 16,
                                        color: widget.isDarkMode ? gold : navy),
                                    const SizedBox(width: 4),
                                    Expanded(child: Text(item.rooms)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void openDetails(PropertyItem item) {
    const gold = Color(0xFFD4AF37);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  item.id,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                Chip(
                  label: Text(item.deal(widget.lang)),
                  backgroundColor: gold.withValues(alpha: 0.25),
                ),
              ],
            ),
            Text(
              item.title(widget.lang),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              item.price,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: widget.isDarkMode ? gold : const Color(0xFFB4860B),
              ),
            ),
            const Divider(height: 24),
            Text('${tr('موقعیت', 'موقعیت', 'Location')}: ${item.location(widget.lang)}'),
            const SizedBox(height: 6),
            Text('${tr('مساحت', 'مساحت', 'Area')}: ${item.area}'),
            const SizedBox(height: 6),
            Text('${tr('کوټې', 'اتاق‌ها', 'Rooms')}: ${item.rooms}'),
            const SizedBox(height: 6),
            Text('${tr('اسناد', 'اسناد', 'Documents')}: ${item.doc(widget.lang)}'),
            if (item.desc(widget.lang).isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(item.desc(widget.lang)),
            ],
            const SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF25D366),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: () {
                Navigator.pop(context);
                openWhatsApp(
                  'سلام، زه د دې ملکیت په اړه معلومات غواړم:\nکوډ: ${item.id}\nعنوان: ${item.title(widget.lang)}\nبیه: ${item.price}',
                );
              },
              icon: const Icon(Icons.chat),
              label: Text(
                tr(
                  'په واټساپ اړیکه ونیسئ',
                  'تماس از طریق واتساپ',
                  'Inquire via WhatsApp',
                ),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget buildSubmitProperty() {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);
    final iconColor = widget.isDarkMode ? gold : navy;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            tr(
              'ستاسو ملکیت به مستقیم په Firebase کې خوندي شي او ټولو کاروونکو ته به ښکاره شي.',
              'ملکیت شما مستقیماً در Firebase ذخیره شده و به همه کاربران نمایش داده می‌شود.',
              'Your property will be saved live to Firebase and visible to all users.',
            ),
            style: TextStyle(
              color: widget.isDarkMode ? Colors.white70 : Colors.black54,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: newCat,
            decoration: InputDecoration(
              labelText: tr('د ملکیت ډول', 'نوع ملکیت', 'Property Type'),
              prefixIcon: Icon(Icons.category, color: iconColor),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: [
              DropdownMenuItem(value: 'house', child: Text(tr('کور / حویلي', 'حویلی / خانه', 'House'))),
              DropdownMenuItem(value: 'apartment', child: Text(tr('اپارتمان', 'آپارتمان', 'Apartment'))),
              DropdownMenuItem(value: 'commercial', child: Text(tr('دوکان / تجارتي', 'دوکان / تجارتی', 'Commercial'))),
              DropdownMenuItem(value: 'land', child: Text(tr('ځمکه / نمره', 'زمین / نمره', 'Land / Plot'))),
              DropdownMenuItem(value: 'construction', child: Text(tr('ساختماني خدمت', 'خدمات ساختمانی', 'Construction'))),
            ],
            onChanged: (v) => setState(() => newCat = v!),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: newDeal,
            decoration: InputDecoration(
              labelText: tr('د معاملې ډول', 'نوع معامله', 'Deal Type'),
              prefixIcon: Icon(Icons.handshake, color: iconColor),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: [
              DropdownMenuItem(value: 'sale', child: Text(tr('د خرڅلاو لپاره', 'برای فروش', 'For Sale'))),
              DropdownMenuItem(value: 'rent', child: Text(tr('د کرایې لپاره', 'برای کرایه', 'For Rent'))),
            ],
            onChanged: (v) => setState(() => newDeal = v!),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _titleCtrl,
            decoration: InputDecoration(
              labelText: tr('د ملکیت عنوان *', 'عنوان ملکیت *', 'Property Title *'),
              prefixIcon: Icon(Icons.title, color: iconColor),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),
          // 1. Price + World Currencies Dropdown
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: tr('بیه *', 'قیمت *', 'Price *'),
                    prefixIcon: Icon(Icons.payments, color: iconColor),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<String>(
                  value: selectedCurrency,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: tr('پولي واحد', 'واحد پولی', 'Currency'),
                    prefixIcon: Icon(Icons.currency_exchange, color: iconColor),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: currencies.map((c) {
                    return DropdownMenuItem<String>(
                      value: c['code'],
                      child: Text(
                        c['label']!,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => selectedCurrency = v!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 2. 34 Provinces of Afghanistan Dropdown
          DropdownButtonFormField<String>(
            value: selectedProvince,
            decoration: InputDecoration(
              labelText: tr('ولایت (۳۴ ولایتونه) *', 'ولایت (۳۴ ولایت) *', 'Province (34 Provinces) *'),
              prefixIcon: Icon(Icons.location_city, color: iconColor),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: afghanProvinces.map((prov) {
              return DropdownMenuItem<String>(
                value: prov,
                child: Text(prov),
              );
            }).toList(),
            onChanged: (v) => setState(() => selectedProvince = v!),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _addressDetailCtrl,
            decoration: InputDecoration(
              labelText: tr('ناحیه / کوڅه / دقیق پته', 'ناحیه / کوچه / آدرس دقیق', 'District / Street / Exact Address'),
              prefixIcon: Icon(Icons.location_on, color: iconColor),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),
          // 3. Area + Units Dropdown
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: _areaCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: tr('مساحت', 'مساحت', 'Area'),
                    prefixIcon: Icon(Icons.square_foot, color: iconColor),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<String>(
                  value: selectedAreaUnit,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: tr('واحد', 'واحد', 'Unit'),
                    prefixIcon: Icon(Icons.straighten, color: iconColor),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  items: areaUnits.map((u) {
                    return DropdownMenuItem<String>(
                      value: u,
                      child: Text(
                        u,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => selectedAreaUnit = v!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _roomsCtrl,
            decoration: InputDecoration(
              labelText: tr('کوټې (مثلاً 4 Rooms)', 'اتاق‌ها', 'Rooms'),
              prefixIcon: Icon(Icons.meeting_room, color: iconColor),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descCtrl,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: tr('نور معلومات', 'توضیحات بیشتر', 'Additional Details'),
              prefixIcon: Icon(Icons.description, color: iconColor),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.isDarkMode ? gold : navy,
              foregroundColor: widget.isDarkMode ? navy : Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: isSaving ? null : saveToFirebase,
            icon: isSaving
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: widget.isDarkMode ? navy : Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.cloud_upload),
            label: Text(
              isSaving
                  ? tr('خوندي کېږي...', 'در حال ذخیره...', 'Saving...')
                  : tr('په Firebase کې ثبت کړئ', 'ثبت در Firebase', 'Publish to Firebase'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAbout() {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                const Icon(Icons.apartment, size: 64, color: gold),
                const SizedBox(height: 12),
                Text(
                  tr(
                    'ښاري پراختيا ساختماني شرکت او رهنمايي معاملات',
                    'شرکت ساختمانی و رهنمای معاملات شهری پراختیا',
                    'Shari Parakhtia Construction & Real Estate',
                  ),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tr('کندهار، افغانستان', 'قندهار، افغانستان', 'Kandahar, Afghanistan'),
                  style: const TextStyle(color: gold, fontSize: 15),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('زموږ خدمتونه', 'خدمات ما', 'Our Services'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.check_circle, color: gold),
                    title: Text(tr('د کورونو، ځمکو او اپارتمانونو پېر او پلور',
                        'خرید و فروش خانه، زمین و آپارتمان',
                        'Buying & Selling Houses, Land & Apartments')),
                  ),
                  ListTile(
                    leading: const Icon(Icons.check_circle, color: gold),
                    title: Text(tr('د تجارتي دوکانونو او مارکیټونو کرایه او ګروي',
                        'کرایه و گروی دوکان‌ها و مارکیت‌های تجارتی',
                        'Commercial & Residential Rentals')),
                  ),
                  ListTile(
                    leading: const Icon(Icons.check_circle, color: gold),
                    title: Text(tr('د عصري ودانیو انجنیري نقشه او جوړول',
                        'نقشه‌کشی مهندسی و اعمار ساختمان‌های عصری',
                        'Architectural Engineering & Construction')),
                  ),
                  ListTile(
                    leading: const Icon(Icons.check_circle, color: gold),
                    title: Text(tr('د شرعي قبالو او قانوني اسنادو تصدیق',
                        'بررسی و تایید قباله‌های شرعی و اسناد قانونی',
                        'Legal Title & Deed Verification')),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF25D366),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => openWhatsApp('سلام، زه د ښاري پراختيا له دفتر سره اړیکه نیسم.'),
            icon: const Icon(Icons.call),
            label: Text(
              tr('مستقیم واټساپ (+93 70 706 5851)',
                  'واتساپ مستقیم (+93 70 706 5851)',
                  'Direct WhatsApp (+93 70 706 5851)'),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
