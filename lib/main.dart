import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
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
  final List<PropertyItem> allItems = List.from(initialProperties);

  String tr(String ps, String fa, String en) {
    if (widget.lang == AppLang.ps) return ps;
    if (widget.lang == AppLang.fa) return fa;
    return en;
  }

  List<PropertyItem> get filtered {
    return allItems.where((item) {
      final catMatch = selectedCat == 'all' || item.catKey == selectedCat;
      final q = query.toLowerCase();
      final textMatch = item.title(widget.lang).toLowerCase().contains(q) ||
          item.location(widget.lang).toLowerCase().contains(q) ||
          item.id.toLowerCase().contains(q);
      return catMatch && textMatch;
    }).toList();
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
          child: filtered.isEmpty
              ? Center(
                  child: Text(tr(
                    'کوم ملکیت ونه موندل شو',
                    'ملکیتی یافت نشد',
                    'No properties found',
                  )),
                )
              : ListView.builder(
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
                                      _chipInfo(Icons.square_foot, item.area),
                                      const SizedBox(width: 10),
                                      _chipInfo(Icons.bed, item.rooms),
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
                ),
        ),
      ],
    );
  }

  Widget _chipInfo(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: const Color(0xFF0F2942)),
          const SizedBox(width: 4),
          Text(text, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  void openDetails(PropertyItem item) {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);
    final isRtl = widget.lang != AppLang.en;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Directionality(
          textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: navy,
              foregroundColor: Colors.white,
              title: Text(item.id),
            ),
            body: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                Container(
                  height: 180,
                  decoration: BoxDecoration(
                    color: navy,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(item.icon, size: 95, color: gold),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        item.title(widget.lang),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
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
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  item.price,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFB4860B),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        _specRow(
                          tr('موقعیت', 'موقعیت', 'Location'),
                          item.location(widget.lang),
                        ),
                        const Divider(),
                        _specRow(
                          tr('مساحت', 'مساحت', 'Area'),
                          item.area,
                        ),
                        const Divider(),
                        _specRow(
                          tr('کوټې / جزییات', 'اتاق‌ها', 'Rooms / Specs'),
                          item.rooms,
                        ),
                        const Divider(),
                        _specRow(
                          tr('اسناد', 'اسناد', 'Documents'),
                          item.doc(widget.lang),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  tr('توضیحات:', 'توضیحات:', 'Description:'),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(item.desc(widget.lang), style: const TextStyle(fontSize: 15)),
                const SizedBox(height: 24),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1B8A3C),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () {
                    final msg =
                        'Assalamu Alaikum! I am interested in this property from Shari Parakhtia App:\n'
                        'Code: ${item.id}\n'
                        'Title: ${item.titleEn}\n'
                        'Price: ${item.price}\n'
                        'Location: ${item.locationEn}';
                    openWhatsApp(msg);
                  },
                  icon: const Icon(Icons.chat),
                  label: Text(tr(
                    'د واټساپ له لارې پوښتنه او معامله',
                    'گفتگو و معامله در واتساپ',
                    'Inquire via WhatsApp',
                  )),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    final uri = Uri.parse('tel:+93707065851');
                    try {
                      await launchUrl(uri);
                    } catch (_) {}
                  },
                  icon: const Icon(Icons.phone),
                  label: Text(tr(
                    'مستقیم زنګ وهل (0707065851)',
                    'تماس مستقیم (0707065851)',
                    'Call Directly (0707065851)',
                  )),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _specRow(String k, String v) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(k, style: const TextStyle(color: Colors.grey)),
        Text(v, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget buildSubmitProperty() {
    final ownerCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final typeCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    final priceCtrl = TextEditingController();

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          tr(
            'خپل ملکیت د خرڅلاو یا کرایې لپاره ثبت کړئ',
            'ملکیت خود را برای فروش یا کرایه ثبت کنید',
            'Submit Your Property for Sale or Rent',
          ),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(tr(
          'معلومات ولیکئ ترڅو زموږ دفتر درسره اړیکه ونیسي او ستاسو ملکیت په اپلیکیشن کې نشر کړي.',
          'معلومات را وارد کنید تا دفتر ما با شما تماس بگیرد.',
          'Fill out the details so our agency can list your property.',
        )),
        const SizedBox(height: 16),
        TextField(
          controller: ownerCtrl,
          decoration: InputDecoration(
            labelText: tr('ستاسو نوم', 'نام شما', 'Your Full Name'),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: tr('د اړیکې شمېره', 'شماره تماس', 'Phone Number'),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: typeCtrl,
          decoration: InputDecoration(
            labelText: tr(
              'د ملکیت ډول (کور، ځمکه، اپارتمان...)',
              'نوع ملکیت (حویلی، زمین، آپارتمان...)',
              'Property Type (House, Land, Apartment...)',
            ),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: locCtrl,
          decoration: InputDecoration(
            labelText: tr('موقعیت او مساحت', 'موقعیت و مساحت', 'Location & Area'),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: priceCtrl,
          decoration: InputDecoration(
            labelText: tr('غوښتل شوې بیه', 'قیمت پیشنهادی', 'Asking Price'),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF0F2942),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: () {
            if (ownerCtrl.text.trim().isEmpty || phoneCtrl.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(tr(
                    'مهرباني وکړئ نوم او شمېره ولیکئ',
                    'لطفا نام و شماره تماس را وارد کنید',
                    'Please enter your name and phone number',
                  )),
                ),
              );
              return;
            }
            final msg =
                '*New Property Listing Request - Shari Parakhtia*\n'
                'Owner: ${ownerCtrl.text.trim()}\n'
                'Phone: ${phoneCtrl.text.trim()}\n'
                'Type: ${typeCtrl.text.trim()}\n'
                'Location/Area: ${locCtrl.text.trim()}\n'
                'Price: ${priceCtrl.text.trim()}';
            openWhatsApp(msg);
          },
          icon: const Icon(Icons.send),
          label: Text(tr(
            'د واټساپ له لارې دفتر ته لېږل',
            'ارسال به دفتر از طریق واتساپ',
            'Send Listing via WhatsApp',
          )),
        ),
      ],
    );
  }

  Widget buildAbout() {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              'assets/images/logo.png',
              width: 110,
              height: 110,
              fit: BoxFit.cover,
              errorBuilder: (c, e, s) =>
                  const Icon(Icons.apartment, size: 90, color: navy),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          tr(
            'ښاري پراختيا ساختماني شرکت او رهنمايي معاملات',
            'شرکت ساختمانی و رهنمای معاملات شهری پراختیا',
            'Shari Parakhtia Construction & Real Estate',
          ),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          tr(
            'د عصري ودانیو جوړول، انجنیري نقشې، او د کورونو، اپارتمانونو، تجارتي مارکیټونو او ځمکو باوري پېر او پلور.',
            'اعمار تعمیرات عصری، نقشه‌های انجنیری و خرید و فروش مطمئن منازل، آپارتمان‌ها و زمین‌ها.',
            'Modern building construction, architectural design, and trusted buying, selling, and leasing of properties.',
          ),
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 20),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.person, color: gold),
                title: Text(tr('رئیس / مسؤل', 'رئیس / مسؤل', 'Managing Director')),
                subtitle: const Text('Abdul Waris Rahimy'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.phone, color: gold),
                title: Text(tr(
                  'د اړیکې او واټساپ شمېره',
                  'شماره تماس و واتساپ',
                  'Phone & WhatsApp',
                )),
                subtitle: const Text('0707065851'),
                onTap: () async {
                  final uri = Uri.parse('tel:+93707065851');
                  try {
                    await launchUrl(uri);
                  } catch (_) {}
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.email, color: gold),
                title: Text(tr('برېښنالیک', 'ایمیل', 'Email Address')),
                subtitle: const Text('abdulwarisrahimi666@gmail.com'),
                onTap: () async {
                  final uri = Uri.parse('mailto:abdulwarisrahimi666@gmail.com');
                  try {
                    await launchUrl(uri);
                  } catch (_) {}
                },
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.location_city, color: gold),
                title: Text(tr('اصلي دفتر', 'دفتر مرکزی', 'Head Office')),
                subtitle: Text(tr(
                  'کندهار، افغانستان',
                  'قندهار، افغانستان',
                  'Kandahar, Afghanistan',
                )),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
