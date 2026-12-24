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

  void changeLang(AppLang lang) {
    setState(() {
      currentLang = lang;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isRtl = currentLang != AppLang.en;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shari Parakhtia',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F2942),
          secondary: const Color(0xFFD4AF37),
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: Directionality(
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: MainScreen(
          lang: currentLang,
          onLangChanged: changeLang,
        ),
      ),
    );
  }
}

class PropertyItem {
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
  final IconData icon;

  const PropertyItem({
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
    required this.icon,
  });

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

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titlePs': titlePs,
      'titleFa': titleFa,
      'titleEn': titleEn,
      'catKey': catKey,
      'dealPs': dealPs,
      'dealFa': dealFa,
      'dealEn': dealEn,
      'price': price,
      'locationPs': locationPs,
      'locationFa': locationFa,
      'locationEn': locationEn,
      'area': area,
      'rooms': rooms,
      'docPs': docPs,
      'docFa': docFa,
      'docEn': docEn,
      'descPs': descPs,
      'descFa': descFa,
      'descEn': descEn,
    };
  }

  factory PropertyItem.fromMap(Map<String, dynamic> map, String docId) {
    final cat = map['catKey'] ?? 'house';
    IconData ic = Icons.home_work;
    if (cat == 'house') ic = Icons.villa;
    if (cat == 'apartment') ic = Icons.apartment;
    if (cat == 'commercial') ic = Icons.store_mall_directory;
    if (cat == 'land') ic = Icons.landscape;
    if (cat == 'construction') ic = Icons.engineering;

    return PropertyItem(
      id: map['id'] ?? docId,
      titlePs: map['titlePs'] ?? '',
      titleFa: map['titleFa'] ?? '',
      titleEn: map['titleEn'] ?? '',
      catKey: cat,
      dealPs: map['dealPs'] ?? 'د خرڅلاو لپاره',
      dealFa: map['dealFa'] ?? 'برای فروش',
      dealEn: map['dealEn'] ?? 'For Sale',
      price: map['price'] ?? '',
      locationPs: map['locationPs'] ?? '',
      locationFa: map['locationFa'] ?? '',
      locationEn: map['locationEn'] ?? '',
      area: map['area'] ?? '',
      rooms: map['rooms'] ?? '',
      docPs: map['docPs'] ?? 'شرعي قباله',
      docFa: map['docFa'] ?? 'قباله شرعی',
      docEn: map['docEn'] ?? 'Official Legal Deed',
      descPs: map['descPs'] ?? '',
      descFa: map['descFa'] ?? '',
      descEn: map['descEn'] ?? '',
      icon: ic,
    );
  }
}

final List<PropertyItem> initialProperties = [
  const PropertyItem(
    id: 'SP-101',
    titlePs: 'عصري دوه پوړیزه حویلي',
    titleFa: 'حویلی عصری دو طبقه',
    titleEn: 'Modern 2-Story House',
    catKey: 'house',
    dealPs: 'د خرڅلاو لپاره',
    dealFa: 'برای فروش',
    dealEn: 'For Sale',
    price: '85,000 USD',
    locationPs: 'عینو مېنه، کندهار',
    locationFa: 'عینو مینه، قندهار',
    locationEn: 'Aino Mina, Kandahar',
    area: '400 m²',
    rooms: '6 Rooms / 4 Baths',
    docPs: 'شرعي قباله',
    docFa: 'قباله شرعی',
    docEn: 'Official Legal Deed',
    descPs: 'نوي جوړه شوې عصري حویلي له ټولو سهولتونو، پارکینګ او شنې ساحې سره.',
    descFa: 'حویلی نوساز و عصری دارای پارکینگ، ساحه سبز و تمام امکانات.',
    descEn: 'Newly built luxury house with parking, green yard, and modern finish.',
    icon: Icons.villa,
  ),
  const PropertyItem(
    id: 'SP-102',
    titlePs: 'درې کوټه‌ییز لوکس اپارتمان',
    titleFa: 'آپارتمان لوکس سه اتاقه',
    titleEn: '3-Bedroom Luxury Apartment',
    catKey: 'apartment',
    dealPs: 'د خرڅلاو لپاره',
    dealFa: 'برای فروش',
    dealEn: 'For Sale',
    price: '42,000 USD',
    locationPs: 'ښار نو، کندهار',
    locationFa: 'شهر نو، قندهار',
    locationEn: 'Shahr-e-Naw, Kandahar',
    area: '145 m²',
    rooms: '3 Rooms / 2 Baths',
    docPs: 'شرعي قباله',
    docFa: 'قباله شرعی',
    docEn: 'Official Legal Deed',
    descPs: 'په څلورم پوړ کې له لفټ، ۲۴ ساعته برېښنا او مرکز ګرمۍ سره.',
    descFa: 'در منزل چهارم دارای لفت، برق ۲۴ ساعته و مرکزگرمی.',
    descEn: '4th floor apartment with elevator, 24/7 power, and central heating.',
    icon: Icons.apartment,
  ),
  const PropertyItem(
    id: 'SP-103',
    titlePs: 'تجارتي دوکان او مارکیټ ساحه',
    titleFa: 'دوکان تجارتی در موقعیت عالی',
    titleEn: 'Prime Commercial Shop',
    catKey: 'commercial',
    dealPs: 'د کرایې لپاره',
    dealFa: 'برای کرایه',
    dealEn: 'For Rent',
    price: '25,000 AFN / Month',
    locationPs: 'چوک شهدا، کندهار',
    locationFa: 'چوک شهدا، قندهار',
    locationEn: 'Shahidan Square, Kandahar',
    area: '45 m²',
    rooms: '1 Hall + Storage',
    docPs: 'رسمي قرارداد',
    docFa: 'قرارداد رسمی',
    docEn: 'Official Lease Contract',
    descPs: 'د هر ډول سوداګرۍ، بانک او دفتر لپاره پر عمومي سړک مناسب ځای.',
    descFa: 'موقعیت عالی بر سر سرک عمومی مناسب برای تجارت، دفتر و بانک.',
    descEn: 'Main road commercial shop ideal for retail business, office, or bank.',
    icon: Icons.store_mall_directory,
  ),
  const PropertyItem(
    id: 'SP-104',
    titlePs: 'د استوګنې او پانګونې ځمکه',
    titleFa: 'زمین رهایشی و تجارتی',
    titleEn: 'Residential & Investment Plot',
    catKey: 'land',
    dealPs: 'د خرڅلاو لپاره',
    dealFa: 'برای فروش',
    dealEn: 'For Sale',
    price: '30,000 USD',
    locationPs: 'دامان / نوي ښارګوټی، کندهار',
    locationFa: 'دامان / شهرک جدید، قندهار',
    locationEn: 'Daman / New Township, Kandahar',
    area: '500 m² (5 Biswas)',
    rooms: 'Open Plot',
    docPs: 'شرعي او دولتي اسناد',
    docFa: 'اسناد شرعی و دولتی',
    docEn: 'Verified Legal Title',
    descPs: 'پاخه سړکونه، د اوبو او برېښنا شبکه او د پانګونې غوره فرصت.',
    descFa: 'سرک های پخته، شبکه آب و برق و فرصت عالی برای سرمایه گذاری.',
    descEn: 'Paved roads, water and electricity access, great investment value.',
    icon: Icons.landscape,
  ),
  const PropertyItem(
    id: 'SP-105',
    titlePs: 'د ودانیو نقشه او ساختماني قرارداد',
    titleFa: 'نقشه کشی و قرارداد ساختمانی',
    titleEn: 'Architectural Design & Construction',
    catKey: 'construction',
    dealPs: 'ساختماني خدمت',
    dealFa: 'خدمات ساختمانی',
    dealEn: 'Construction Service',
    price: 'Negotiable',
    locationPs: 'ټول افغانستان / کندهار',
    locationFa: 'تمام افغانستان / قندهار',
    locationEn: 'All Afghanistan / Kandahar',
    area: 'Custom Size',
    rooms: 'Full Engineering',
    docPs: 'تضمین شوی قرارداد',
    docFa: 'قرارداد تضمین شده',
    docEn: 'Guaranteed Contract',
    descPs: 'د عصري کورونو، مارکیټونو او ودانیو انجنیري ډیزاین او بشپړ جوړول.',
    descFa: 'دیزاین انجنیری و اعمار کامل منازل عصری، مارکیت ها و تعمیرات.',
    descEn: 'Complete architectural engineering, 3D modeling, and building construction.',
    icon: Icons.engineering,
  ),
];

class MainScreen extends StatefulWidget {
  final AppLang lang;
  final ValueChanged<AppLang> onLangChanged;

  const MainScreen({
    super.key,
    required this.lang,
    required this.onLangChanged,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tabIndex = 0;
  String selectedCat = 'all';
  String query = '';

  final _titleController = TextEditingController();
  final _priceController = TextEditingController();
  final _locationController = TextEditingController();
  final _areaController = TextEditingController();
  final _roomsController = TextEditingController();
  final _descController = TextEditingController();
  String _selectedNewCat = 'house';
  String _selectedNewDeal = 'sale';
  bool _isSubmitting = false;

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

  Future<void> _submitToFirestore() async {
    if (_titleController.text.trim().isEmpty ||
        _priceController.text.trim().isEmpty ||
        _locationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr(
            'مهرباني وکړئ عنوان، بیه او موقعیت ولیکئ',
            'لطفاً عنوان، قیمت و موقعیت را وارد کنید',
            'Please enter title, price, and location',
          )),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final newId = 'SP-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
      final titleText = _titleController.text.trim();
      final locText = _locationController.text.trim();
      final descText = _descController.text.trim();

      final isSale = _selectedNewDeal == 'sale';
      final data = {
        'id': newId,
        'titlePs': titleText,
        'titleFa': titleText,
        'titleEn': titleText,
        'catKey': _selectedNewCat,
        'dealPs': isSale ? 'د خرڅلاو لپاره' : 'د کرایې لپاره',
        'dealFa': isSale ? 'برای فروش' : 'برای کرایه',
        'dealEn': isSale ? 'For Sale' : 'For Rent',
        'price': _priceController.text.trim(),
        'locationPs': locText,
        'locationFa': locText,
        'locationEn': locText,
        'area': _areaController.text.trim().isEmpty ? 'N/A' : _areaController.text.trim(),
        'rooms': _roomsController.text.trim().isEmpty ? 'N/A' : _roomsController.text.trim(),
        'docPs': 'شرعي قباله',
        'docFa': 'قباله شرعی',
        'docEn': 'Official Legal Deed',
        'descPs': descText,
        'descFa': descText,
        'descEn': descText,
        'createdAt': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instance.collection('properties').add(data);

      _titleController.clear();
      _priceController.clear();
      _locationController.clear();
      _areaController.clear();
      _roomsController.clear();
      _descController.clear();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text(tr(
              'ملکیت په بریالیتوب سره ثبت شو!',
              'ملکیت با موفقیت ثبت شد!',
              'Property posted successfully!',
            )),
          ),
        );
        setState(() => tabIndex = 0);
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
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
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
                tr(
                  'ښاري پراختيا',
                  'شهری پراختیا',
                  'Shari Parakhtia',
                ),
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
          PopupMenuButton<AppLang>(
            initialValue: widget.lang,
            onSelected: widget.onLangChanged,
            tooltip: 'Language',
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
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
                'کور، ځمکه، اپارتمان یا کوډ ولټوئ...',
                'جستجوی خانه، زمین یا کد...',
                'Search house, land, apartment...',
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
                  selectedColor: navy,
                  labelStyle: TextStyle(
                    color: isSel ? Colors.white : Colors.black87,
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
              List<PropertyItem> combinedList = List.from(initialProperties);

              if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                final cloudItems = snapshot.data!.docs.map((doc) {
                  return PropertyItem.fromMap(
                    doc.data() as Map<String, dynamic>,
                    doc.id,
                  );
                }).toList();
                combinedList = [...cloudItems, ...initialProperties];
              }

              final filtered = combinedList.where((item) {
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
                  child: Text(tr(
                    'کوم ملکیت ونه موندل شو',
                    'ملکیتی یافت نشد',
                    'No properties found',
                  )),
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
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFFB4860B),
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
                                    Text(
                                      item.location(widget.lang),
                                      style:
                                          const TextStyle(color: Colors.grey),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    _badge(Icons.square_foot, item.area),
                                    const SizedBox(width: 8),
                                    _badge(Icons.bed, item.rooms),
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

  Widget _badge(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF2F6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF0F2942)),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  void openDetails(PropertyItem item) {
    const navy = Color(0xFF0F2942);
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
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFFB4860B),
              ),
            ),
            const Divider(height: 24),
            _detailRow(Icons.location_on, tr('موقعیت', 'موقعیت', 'Location'),
                item.location(widget.lang)),
            _detailRow(
                Icons.square_foot, tr('مساحت', 'مساحت', 'Area'), item.area),
            _detailRow(Icons.meeting_room, tr('کوټې', 'اتاق‌ها', 'Rooms'),
                item.rooms),
            _detailRow(Icons.verified_user, tr('اسناد', 'اسناد', 'Documents'),
                item.doc(widget.lang)),
            const SizedBox(height: 12),
            Text(
              item.desc(widget.lang),
              style: const TextStyle(fontSize: 15, height: 1.5),
            ),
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
                final msg =
                    'سلام ښاري پراختيا! زه د دې ملکیت په اړه معلومات غواړم:\nکود: ${item.id}\nملکیت: ${item.title(widget.lang)}\nبیه: ${item.price}';
                openWhatsApp(msg);
              },
              icon: const Icon(Icons.chat),
              label: Text(
                tr(
                  'په واټساپ کې اړیکه ونیسئ',
                  'تماس از طریق واتساپ',
                  'Contact on WhatsApp',
                ),
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF0F2942)),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(val)),
        ],
      ),
    );
  }

  Widget buildSubmitProperty() {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            tr(
              'نوی ملکیت آنلاين ثبت کړئ',
              'ثبت آنلاین ملکیت جدید',
              'Post a New Property Online',
            ),
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            tr(
              'ستاسو ملکیت به مستقیم په Firebase کې خوندي شي او ټولو کاروونکو ته به ښکاره شي.',
              'ملکیت شما مستقیماً در Firebase ذخیره شده و برای همه نمایش داده می‌شود.',
              'Your property will be saved in Firebase and visible to all users.',
            ),
            style: const TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedNewCat,
            decoration: InputDecoration(
              labelText: tr('د ملکیت ډول', 'نوع ملکیت', 'Property Category'),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: [
              DropdownMenuItem(value: 'house', child: Text(tr('کور / حویلي', 'حویلی / خانه', 'House'))),
              DropdownMenuItem(value: 'apartment', child: Text(tr('اپارتمان', 'آپارتمان', 'Apartment'))),
              DropdownMenuItem(value: 'commercial', child: Text(tr('تجارتي / دوکان', 'تجارتی / دوکان', 'Commercial'))),
              DropdownMenuItem(value: 'land', child: Text(tr('ځمکه', 'زمین', 'Land'))),
              DropdownMenuItem(value: 'construction', child: Text(tr('ساختماني خدمت', 'خدمات ساختمانی', 'Construction'))),
            ],
            onChanged: (v) => setState(() => _selectedNewCat = v!),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _selectedNewDeal,
            decoration: InputDecoration(
              labelText: tr('د معاملې ډول', 'نوع معامله', 'Deal Type'),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: [
              DropdownMenuItem(value: 'sale', child: Text(tr('د خرڅلاو لپاره', 'برای فروش', 'For Sale'))),
              DropdownMenuItem(value: 'rent', child: Text(tr('د کرایې لپاره', 'برای کرایه', 'For Rent'))),
            ],
            onChanged: (v) => setState(() => _selectedNewDeal = v!),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _titleController,
            decoration: InputDecoration(
              labelText: tr('د ملکیت عنوان *', 'عنوان ملکیت *', 'Property Title *'),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _priceController,
            decoration: InputDecoration(
              labelText: tr('بیه (مثلاً 50,000 USD) *', 'قیمت (مثلاً 50,000 USD) *', 'Price (e.g. 50,000 USD) *'),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _locationController,
            decoration: InputDecoration(
              labelText: tr('موقعیت / پته *', 'موقعیت / آدرس *', 'Location / Address *'),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _areaController,
                  decoration: InputDecoration(
                    labelText: tr('مساحت (مثلاً 300 m²)', 'مساحت', 'Area'),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _roomsController,
                  decoration: InputDecoration(
                    labelText: tr('کوټې (مثلاً 4 Rooms)', 'اتاق‌ها', 'Rooms'),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descController,
            maxLines: 3,
            decoration: InputDecoration(
              labelText: tr('نور معلومات', 'توضیحات بیشتر', 'Description'),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: navy,
              foregroundColor: gold,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: _isSubmitting ? null : _submitToFirestore,
            icon: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: gold),
                  )
                : const Icon(Icons.cloud_upload),
            label: Text(
              tr(
                'په Firebase کې ثبت کړئ',
                'ثبت در Firebase',
                'Publish to Firebase',
              ),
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
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(20),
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
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  tr(
                    'کندهار، افغانستان',
                    'قندهار، افغانستان',
                    'Kandahar, Afghanistan',
                  ),
                  style: const TextStyle(color: gold, fontSize: 15),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('زموږ خدمات', 'خدمات ما', 'Our Services'),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const Divider(),
                  _serviceItem(tr('د کورونو، ځمکو او اپارتمانونو پېر او پلور', 'خرید و فروش خانه، زمین و آپارتمان', 'Buying & Selling Houses, Land & Apartments')),
                  _serviceItem(tr('د تجارتي دوکانونو او کورونو کرایه او ګروي', 'کرایه و گروی دوکان‌های تجارتی و منازل', 'Commercial & Residential Rentals')),
                  _serviceItem(tr('د ودانیو انجنیري نقشه کشي او ساختماني قراردادونه', 'نقشه‌کشی انجنیری و قراردادهای ساختمانی', 'Architectural Engineering & Construction')),
                  _serviceItem(tr('د شرعي او دولتي اسنادو قانوني طی مراحل', 'طی مراحل قانونی اسناد شرعی و دولتی', 'Legal Title & Deed Verification')),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF25D366),
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () => openWhatsApp('سلام ښاري پراختيا! زه ستاسو له دفتر سره اړیکه نیول غواړم.'),
            icon: const Icon(Icons.phone_in_talk),
            label: Text(
              tr('مستقیم واټساپ اړیکه (+93 70 706 5851)', 'تماس مستقیم واتساپ (+93 70 706 5851)', 'Direct WhatsApp (+93 70 706 5851)'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _serviceItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFFD4AF37), size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15))),
        ],
      ),
    );
  }
}
