import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      title: 'ښاري پراختيا ساختماني شرکت',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F2537),
          primary: const Color(0xFF0F2537),
          secondary: const Color(0xFFD4AF37),
        ),
        scaffoldBackgroundColor: const Color(0xFFF4F6F9),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: Directionality(
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: HomePage(
          lang: currentLang,
          onLangChanged: changeLang,
        ),
      ),
    );
  }
}

class PropertyItem {
  final String id;
  final String dealType; // sale, rent, project
  final String categoryKey; // house, apartment, land, shop, project
  final Map<AppLang, String> title;
  final Map<AppLang, String> location;
  final Map<AppLang, String> price;
  final Map<AppLang, String> area;
  final int rooms;
  final int baths;
  final Map<AppLang, String> docs;
  final Map<AppLang, String> description;
  final IconData fallbackIcon;
  final Color cardColor;

  const PropertyItem({
    required this.id,
    required this.dealType,
    required this.categoryKey,
    required this.title,
    required this.location,
    required this.price,
    required this.area,
    required this.rooms,
    required this.baths,
    required this.docs,
    required this.description,
    required this.fallbackIcon,
    required this.cardColor,
  });
}

const List<PropertyItem> properties = [
  PropertyItem(
    id: 'SP-101',
    dealType: 'sale',
    categoryKey: 'house',
    title: {
      AppLang.ps: 'عصري دوه پوړیزه حویلي',
      AppLang.fa: 'حویلی مدرن دو منزله',
      AppLang.en: 'Modern 2-Story Luxury House',
    },
    location: {
      AppLang.ps: 'عینو مېنه، کندهار',
      AppLang.fa: 'عینو مینه، قندهار',
      AppLang.en: 'Aino Mina, Kandahar',
    },
    price: {
      AppLang.ps: '85,000 USD',
      AppLang.fa: '85,000 USD',
      AppLang.en: '85,000 USD',
    },
    area: {
      AppLang.ps: '300 متر مربع (3 بسوې)',
      AppLang.fa: '300 متر مربع (3 بسوه)',
      AppLang.en: '300 Sq. Meters (3 Biswa)',
    },
    rooms: 6,
    baths: 4,
    docs: {
      AppLang.ps: 'شرعي قباله او د شرکت رسمي سند',
      AppLang.fa: 'قباله شرعی و سند رسمی شرکت',
      AppLang.en: 'Legal Sharia Deed & Official Title',
    },
    description: {
      AppLang.ps: 'په عینو مېنه کې په عصري نقشه جوړه شوې پخه حویلي، چې د موټرو پارکینګ، شنې ساحې، او د لمریزې برېښنا سیستم لري.',
      AppLang.fa: 'حویلی پخته ساخته شده با نقشه مدرن در عینو مینه، دارای پارکینگ موتر، ساحه سبز و سیستم برق آفتابی.',
      AppLang.en: 'Newly built modern brick house in Aino Mina featuring car parking, green yard, and solar power system.',
    },
    fallbackIcon: Icons.villa_rounded,
    cardColor: Color(0xFF1B3B5A),
  ),
  PropertyItem(
    id: 'SP-102',
    dealType: 'sale',
    categoryKey: 'apartment',
    title: {
      AppLang.ps: '۴ کوټه‌یز عصري اپارتمان',
      AppLang.fa: 'آپارتمان مدرن ۴ اتاقه',
      AppLang.en: '4-Bedroom Executive Apartment',
    },
    location: {
      AppLang.ps: 'ښار نو، کندهار',
      AppLang.fa: 'شهر نو، قندهار',
      AppLang.en: 'Shahr-e-Naw, Kandahar',
    },
    price: {
      AppLang.ps: '42,000 USD',
      AppLang.fa: '42,000 USD',
      AppLang.en: '42,000 USD',
    },
    area: {
      AppLang.ps: '185 متر مربع',
      AppLang.fa: '185 متر مربع',
      AppLang.en: '185 Sq. Meters',
    },
    rooms: 4,
    baths: 3,
    docs: {
      AppLang.ps: 'پاکه قباله او د ملکیت سند',
      AppLang.fa: 'قباله پاک و سند ملکیت',
      AppLang.en: 'Clear Title Deed',
    },
    description: {
      AppLang.ps: 'په دریم پوړ کې روښانه او هوا داره اپارتمان، د ۲۴ ساعته لېفټ، مرکز ګرمۍ او امنیتي کمرو سهولت لري.',
      AppLang.fa: 'آپارتمان روشن و دلباز در منزل سوم، دارای لفت ۲۴ ساعته، مرکز گرمی و کمره های امنیتی.',
      AppLang.en: 'Bright 3rd-floor apartment with 24/7 elevator, central heating, and CCTV security.',
    },
    fallbackIcon: Icons.apartment_rounded,
    cardColor: Color(0xFF2C4D6E),
  ),
  PropertyItem(
    id: 'SP-103',
    dealType: 'sale',
    categoryKey: 'land',
    title: {
      AppLang.ps: 'تجارتي او استوګنیزه نمره ځمکه',
      AppLang.fa: 'نمره زمین تجارتی و رهایشی',
      AppLang.en: 'Prime Commercial & Residential Plot',
    },
    location: {
      AppLang.ps: 'د هوايي ډګر سړک، کندهار',
      AppLang.fa: 'سرک میدان هوایی، قندهار',
      AppLang.en: 'Airport Road, Kandahar',
    },
    price: {
      AppLang.ps: '55,000 USD',
      AppLang.fa: '55,000 USD',
      AppLang.en: '55,000 USD',
    },
    area: {
      AppLang.ps: '500 متر مربع (5 بسوې)',
      AppLang.fa: '500 متر مربع (5 بسوه)',
      AppLang.en: '500 Sq. Meters (5 Biswa)',
    },
    rooms: 0,
    baths: 0,
    docs: {
      AppLang.ps: 'رسمي شرعي قباله',
      AppLang.fa: 'قباله شرعی رسمی',
      AppLang.en: 'Official Sharia Deed',
    },
    description: {
      AppLang.ps: 'عمومي سړک ته نږدې همواره نمره ځمکه چې د مارکیټ، کلینیک یا لویې حویلۍ د جوړولو لپاره غوره موقعیت لري.',
      AppLang.fa: 'نمره زمین هموار نزدیک سرک عمومی با موقعیت عالی برای ساخت مارکیت، کلینیک یا حویلی بزرگ.',
      AppLang.en: 'Flat plot near the main road, ideal for building a commercial plaza, clinic, or large residence.',
    },
    fallbackIcon: Icons.landscape_rounded,
    cardColor: Color(0xFF1F4E5F),
  ),
  PropertyItem(
    id: 'SP-104',
    dealType: 'rent',
    categoryKey: 'shop',
    title: {
      AppLang.ps: 'دوه تجارتي دوکانونه (د کرایې لپاره)',
      AppLang.fa: 'دو باب دکان تجارتی (کرایی)',
      AppLang.en: 'Double Commercial Retail Shops',
    },
    location: {
      AppLang.ps: 'شهیدانو څلورلارې، کندهار',
      AppLang.fa: 'چهارراهی شهدا، قندهار',
      AppLang.en: 'Shaheedano Square, Kandahar',
    },
    price: {
      AppLang.ps: '18,000 AFN / میاشت',
      AppLang.fa: '18,000 AFN / ماهانه',
      AppLang.en: '18,000 AFN / Month',
    },
    area: {
      AppLang.ps: '60 متر مربع',
      AppLang.fa: '60 متر مربع',
      AppLang.en: '60 Sq. Meters',
    },
    rooms: 2,
    baths: 1,
    docs: {
      AppLang.ps: 'د رهنمايي رسمي کرایه خط',
      AppLang.fa: 'کرایه خط رسمی رهنمای معاملات',
      AppLang.en: 'Official Rental Agreement',
    },
    description: {
      AppLang.ps: 'په ګڼ مېشته تجارتي سیمه کې دوه عصري دوکانونه، د عمده او پرچون کاروبار یا دفتر لپاره چمتو دي.',
      AppLang.fa: 'دو باب دکان مدرن در ساحه مزدحم تجارتی، آماده برای کاروبار عمده، پرچون یا دفتر.',
      AppLang.en: 'Two modern retail shops in a busy commercial hub, ready for wholesale, retail, or office use.',
    },
    fallbackIcon: Icons.storefront_rounded,
    cardColor: Color(0xFF3A506B),
  ),
  PropertyItem(
    id: 'SP-105',
    dealType: 'project',
    categoryKey: 'project',
    title: {
      AppLang.ps: 'د ودانیو انجنیري نقشه او قرارداد',
      AppLang.fa: 'نقشه انجنیری و قرارداد ساختمانی',
      AppLang.en: 'Architectural Design & Turnkey Construction',
    },
    location: {
      AppLang.ps: 'ټول افغانستان (مرکز کندهار)',
      AppLang.fa: 'سراسر افغانستان (مرکز قندهار)',
      AppLang.en: 'All Afghanistan (HQ Kandahar)',
    },
    price: {
      AppLang.ps: 'د قرارداد له مخې',
      AppLang.fa: 'مطابق قرارداد',
      AppLang.en: 'Custom Contract Quote',
    },
    area: {
      AppLang.ps: 'له 200 تر 5000 متر مربع',
      AppLang.fa: 'از 200 تا 5000 متر مربع',
      AppLang.en: '200 to 5,000+ Sq. Meters',
    },
    rooms: 0,
    baths: 0,
    docs: {
      AppLang.ps: 'د شرکت رسمي جواز او تضمین',
      AppLang.fa: 'جواز رسمی شرکت و تضمین کیفیت',
      AppLang.en: 'Licensed Engineering & Warranty',
    },
    description: {
      AppLang.ps: 'ښاري پراختيا ساختماني شرکت ستاسو د کورونو، تجارتي مارکیټونو او جوماتونو 3D نقشې، برآورد او اساسي جوړونه په لوړ کیفیت ترسره کوي.',
      AppLang.fa: 'شرکت ساختمانی انکشاف شهری نقشه های 3D، برآورد و اعمار اساسی منازل، مارکیت های تجارتی و مساجد را با کیفیت عالی انجام می دهد.',
      AppLang.en: 'Shari Parakhtia Construction provides 3D architectural design, cost estimation, and turnkey construction for homes, plazas, and mosques.',
    },
    fallbackIcon: Icons.engineering_rounded,
    cardColor: Color(0xFF0F2537),
  ),
];

class HomePage extends StatefulWidget {
  final AppLang lang;
  final void Function(AppLang) onLangChanged;

  const HomePage({
    super.key,
    required this.lang,
    required this.onLangChanged,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tabIndex = 0;
  String selectedCat = 'all';
  String searchQuery = '';

  String t(Map<AppLang, String> map) => map[widget.lang] ?? map[AppLang.ps]!;

  String get appTitle => t({
        AppLang.ps: 'ښاري پراختيا ساختماني شرکت',
        AppLang.fa: 'شرکت ساختمانی انکشاف شهری',
        AppLang.en: 'Shari Parakhtia Real Estate',
      });

  String get subtitle => t({
        AppLang.ps: 'ساختماني چارې او رهنمايي معاملات',
        AppLang.fa: 'امور ساختمانی و رهنمای معاملات',
        AppLang.en: 'Construction & Property Dealership',
      });

  String catLabel(String key) {
    switch (key) {
      case 'all':
        return t({AppLang.ps: 'ټول', AppLang.fa: 'همه', AppLang.en: 'All'});
      case 'house':
        return t({AppLang.ps: 'کورونه', AppLang.fa: 'منازل', AppLang.en: 'Houses'});
      case 'apartment':
        return t({AppLang.ps: 'اپارتمانونه', AppLang.fa: 'آپارتمان ها', AppLang.en: 'Apartments'});
      case 'land':
        return t({AppLang.ps: 'ځمکې', AppLang.fa: 'زمین ها', AppLang.en: 'Land & Plots'});
      case 'shop':
        return t({AppLang.ps: 'دوکانونه', AppLang.fa: 'دکان ها', AppLang.en: 'Shops'});
      case 'project':
        return t({AppLang.ps: 'ساختماني پروژې', AppLang.fa: 'پروژه ها', AppLang.en: 'Projects'});
      default:
        return key;
    }
  }

  String dealBadge(String dealType) {
    switch (dealType) {
      case 'sale':
        return t({AppLang.ps: 'د خرڅلاو لپاره', AppLang.fa: 'برای فروش', AppLang.en: 'FOR SALE'});
      case 'rent':
        return t({AppLang.ps: 'د کرایې لپاره', AppLang.fa: 'برای کرایه', AppLang.en: 'FOR RENT'});
      case 'project':
        return t({AppLang.ps: 'قراردادي پروژه', AppLang.fa: 'پروژه قراردادی', AppLang.en: 'PROJECT'});
      default:
        return dealType;
    }
  }

  List<PropertyItem> get visibleProperties {
    return properties.where((item) {
      final catMatch = selectedCat == 'all' || item.categoryKey == selectedCat;
      final q = searchQuery.toLowerCase();
      final textMatch = t(item.title).toLowerCase().contains(q) ||
          t(item.location).toLowerCase().contains(q) ||
          item.id.toLowerCase().contains(q);
      return catMatch && textMatch;
    }).toList();
  }

  Future<void> launchExternal(String urlStr) async {
    final uri = Uri.parse(urlStr);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(t({
              AppLang.ps: 'اپلیکیشن خلاص نشو، مهرباني وکړئ بیا هڅه وکړئ.',
              AppLang.fa: 'برنامه باز نشد، لطفا دوباره تلاش کنید.',
              AppLang.en: 'Could not open app, please try again.',
            })),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F2537),
        foregroundColor: Colors.white,
        elevation: 2,
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/logo.png',
                width: 36,
                height: 36,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) => const Icon(
                  Icons.apartment,
                  color: Color(0xFFD4AF37),
                  size: 30,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFFD4AF37),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<AppLang>(
            tooltip: 'Language / ژبه',
            onSelected: widget.onLangChanged,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFD4AF37),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.language, size: 16, color: Color(0xFF0F2537)),
                  const SizedBox(width: 4),
                  Text(
                    widget.lang == AppLang.ps
                        ? 'پښتو'
                        : widget.lang == AppLang.fa
                            ? 'دری'
                            : 'EN',
                    style: const TextStyle(
                      color: Color(0xFF0F2537),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            itemBuilder: (context) => const [
              PopupMenuItem(value: AppLang.ps, child: Text('پښتو (Pashto)')),
              PopupMenuItem(value: AppLang.fa, child: Text('دری (Dari)')),
              PopupMenuItem(value: AppLang.en, child: Text('English')),
            ],
          ),
        ],
      ),
      body: tabIndex == 0
          ? buildExploreTab()
          : tabIndex == 1
              ? buildSubmitPropertyTab()
              : buildCompanyAboutTab(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabIndex,
        onDestinationSelected: (idx) => setState(() => tabIndex = idx),
        indicatorColor: const Color(0xFFD4AF37).withValues(alpha: 0.3),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_work_outlined),
            selectedIcon: const Icon(Icons.home_work, color: Color(0xFF0F2537)),
            label: t({AppLang.ps: 'ملکیتونه', AppLang.fa: 'املاک', AppLang.en: 'Properties'}),
          ),
          NavigationDestination(
            icon: const Icon(Icons.add_business_outlined),
            selectedIcon: const Icon(Icons.add_business, color: Color(0xFF0F2537)),
            label: t({AppLang.ps: 'معامله ثبتول', AppLang.fa: 'ثبت ملکیت', AppLang.en: 'List Property'}),
          ),
          NavigationDestination(
            icon: const Icon(Icons.business_center_outlined),
            selectedIcon: const Icon(Icons.business_center, color: Color(0xFF0F2537)),
            label: t({AppLang.ps: 'زموږ شرکت', AppLang.fa: 'درباره ما', AppLang.en: 'Company'}),
          ),
        ],
      ),
    );
  }

  Widget buildExploreTab() {
    final cats = ['all', 'house', 'apartment', 'land', 'shop', 'project'];
    return Column(
      children: [
        Container(
          color: const Color(0xFF0F2537),
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
          child: TextField(
            onChanged: (v) => setState(() => searchQuery = v),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: t({
                AppLang.ps: 'د کور، ځمکې یا سیمې نوم ولټوئ...',
                AppLang.fa: 'جستجوی خانه، زمین یا منطقه...',
                AppLang.en: 'Search house, plot, or location...',
              }),
              hintStyle: const TextStyle(color: Colors.white60, fontSize: 13),
              prefixIcon: const Icon(Icons.search, color: Color(0xFFD4AF37)),
              filled: true,
              fillColor: Colors.white12,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            itemCount: cats.length,
            itemBuilder: (context, index) {
              final key = cats[index];
              final selected = selectedCat == key;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(catLabel(key)),
                  selected: selected,
                  selectedColor: const Color(0xFF0F2537),
                  labelStyle: TextStyle(
                    color: selected ? const Color(0xFFD4AF37) : Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                  onSelected: (_) => setState(() => selectedCat = key),
                ),
              );
            },
          ),
        ),
        Expanded(
          child: visibleProperties.isEmpty
              ? Center(
                  child: Text(t({
                    AppLang.ps: 'هیڅ ملکیت ونه موندل شو',
                    AppLang.fa: 'هیچ ملکیتی یافت نشد',
                    AppLang.en: 'No properties found',
                  })),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: visibleProperties.length,
                  itemBuilder: (context, index) {
                    final item = visibleProperties[index];
                    return buildPropertyCard(item);
                  },
                ),
        ),
      ],
    );
  }

  Widget buildPropertyCard(PropertyItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => Directionality(
                textDirection: widget.lang != AppLang.en ? TextDirection.rtl : TextDirection.ltr,
                child: PropertyDetailPage(
                  item: item,
                  lang: widget.lang,
                  dealBadgeText: dealBadge(item.dealType),
                  onWhatsApp: () => sendPropertyWhatsApp(item),
                  onCall: () => launchExternal('tel:+93707065851'),
                ),
              ),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 155,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [item.cardColor, const Color(0xFF0F2537)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: [
                  Center(
                    child: Icon(
                      item.fallbackIcon,
                      size: 76,
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.85),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFD4AF37),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        dealBadge(item.dealType),
                        style: const TextStyle(
                          color: Color(0xFF0F2537),
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'ID: ${item.id}',
                        style: const TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 10,
                    left: 12,
                    right: 12,
                    child: Row(
                      children: [
                        const Icon(Icons.location_on, color: Color(0xFFD4AF37), size: 16),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            t(item.location),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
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
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          t(item.title),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F2537),
                          ),
                        ),
                      ),
                      Text(
                        t(item.price),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFB8860B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.square_foot, size: 16, color: Colors.grey[700]),
                      const SizedBox(width: 4),
                      Text(t(item.area), style: TextStyle(color: Colors.grey[800], fontSize: 12)),
                      if (item.rooms > 0) ...[
                        const SizedBox(width: 14),
                        Icon(Icons.bed, size: 16, color: Colors.grey[700]),
                        const SizedBox(width: 4),
                        Text('${item.rooms}', style: TextStyle(color: Colors.grey[800], fontSize: 12)),
                      ],
                      if (item.baths > 0) ...[
                        const SizedBox(width: 14),
                        Icon(Icons.bathtub_outlined, size: 16, color: Colors.grey[700]),
                        const SizedBox(width: 4),
                        Text('${item.baths}', style: TextStyle(color: Colors.grey[800], fontSize: 12)),
                      ],
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => launchExternal('tel:+93707065851'),
                          icon: const Icon(Icons.phone, size: 18),
                          label: Text(t({AppLang.ps: 'زنګ', AppLang.fa: 'تماس', AppLang.en: 'Call'})),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF0F2537),
                          ),
                          onPressed: () => sendPropertyWhatsApp(item),
                          icon: const Icon(Icons.chat, size: 18, color: Color(0xFFD4AF37)),
                          label: Text(
                            t({
                              AppLang.ps: 'واټساپ پوښتنه',
                              AppLang.fa: 'پرسش در واتساپ',
                              AppLang.en: 'WhatsApp Inquiry',
                            }),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void sendPropertyWhatsApp(PropertyItem item) {
    final msg = Uri.encodeComponent(
      'سلام! د ښاري پراختيا ساختماني شرکت او رهنمايي معاملات څخه د دې ملکیت په اړه معلومات غواړم:
'
      '🆔 کوډ: ${item.id}
'
      '🏠 ملکیت: ${t(item.title)}
'
      '📍 موقعیت: ${t(item.location)}
'
      '💰 بیه: ${t(item.price)}',
    );
    launchExternal('https://wa.me/93707065851?text=$msg');
  }

  Widget buildSubmitPropertyTab() {
    return SubmitPropertyForm(
      lang: widget.lang,
      onSend: (String text) {
        final msg = Uri.encodeComponent(text);
        launchExternal('https://wa.me/93707065851?text=$msg');
      },
    );
  }

  Widget buildCompanyAboutTab() {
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
              errorBuilder: (c, e, s) => const Icon(
                Icons.apartment,
                size: 90,
                color: Color(0xFF0F2537),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          appTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F2537),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Color(0xFFB8860B),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          t({
            AppLang.ps:
                'ښاري پراختيا ساختماني شرکت او رهنمايي معاملات ستاسو د کورونو، اپارتمانونو، تجارتي مارکیټونو او ځمکو د پېر، پلور، کرایې، ګروي او انجنیري ودانیزو پروژو د ترسره کولو تر ټولو باوري مرکز دی.',
            AppLang.fa:
                'شرکت ساختمانی انکشاف شهری و رهنمای معاملات معتبرترین مرکز برای خرید، فروش، کرایه، گروی منازل، آپارتمان ها، مارکیت های تجارتی و اجرای پروژه های انجنیری ساختمانی می باشد.',
            AppLang.en:
                'Shari Parakhtia Construction & Real Estate is your trusted partner for buying, selling, renting, and mortgaging houses, apartments, commercial plazas, and turnkey engineering projects.',
          }),
          textAlign: TextAlign.center,
          style: const TextStyle(height: 1.5),
        ),
        const SizedBox(height: 22),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.person, color: Color(0xFF0F2537)),
                title: Text(t({
                  AppLang.ps: 'د شرکت رئیس / مسؤل',
                  AppLang.fa: 'رئیس / مسؤل شرکت',
                  AppLang.en: 'Managing Director',
                })),
                subtitle: const Text('Abdul Waris Rahimy'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.phone_in_talk, color: Color(0xFF0F2537)),
                title: Text(t({
                  AppLang.ps: 'د اړیکې او واټساپ شمېره',
                  AppLang.fa: 'شماره تماس و واتساپ',
                  AppLang.en: 'Phone & WhatsApp',
                })),
                subtitle: const Text('0707065851'),
                trailing: const Icon(Icons.call, color: Colors.green),
                onTap: () => launchExternal('tel:+93707065851'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.email, color: Color(0xFF0F2537)),
                title: Text(t({
                  AppLang.ps: 'برېښنالیک (Email)',
                  AppLang.fa: 'ایمیل آدرس',
                  AppLang.en: 'Official Email',
                })),
                subtitle: const Text('abdulwarisrahimi666@gmail.com'),
                onTap: () => launchExternal('mailto:abdulwarisrahimi666@gmail.com'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.location_city, color: Color(0xFF0F2537)),
                title: Text(t({
                  AppLang.ps: 'مرکزي دفتر',
                  AppLang.fa: 'دفتر مرکزی',
                  AppLang.en: 'Head Office',
                })),
                subtitle: Text(t({
                  AppLang.ps: 'کندهار، افغانستان',
                  AppLang.fa: 'قندهار، افغانستان',
                  AppLang.en: 'Kandahar, Afghanistan',
                })),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PropertyDetailPage extends StatelessWidget {
  final PropertyItem item;
  final AppLang lang;
  final String dealBadgeText;
  final VoidCallback onWhatsApp;
  final VoidCallback onCall;

  const PropertyDetailPage({
    super.key,
    required this.item,
    required this.lang,
    required this.dealBadgeText,
    required this.onWhatsApp,
    required this.onCall,
  });

  String t(Map<AppLang, String> map) => map[lang] ?? map[AppLang.ps]!;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F2537),
        foregroundColor: Colors.white,
        title: Text(t({
          AppLang.ps: 'د ملکیت بشپړ معلومات',
          AppLang.fa: 'جزئیات کامل ملکیت',
          AppLang.en: 'Property Specifications',
        })),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 190,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [item.cardColor, const Color(0xFF0F2537)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.fallbackIcon, size: 80, color: const Color(0xFFD4AF37)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4AF37),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$dealBadgeText  •  ${item.id}',
                    style: const TextStyle(
                      color: Color(0xFF0F2537),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            t(item.title),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F2537),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            t(item.price),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFFB8860B),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  specRow(
                    t({AppLang.ps: 'موقعیت:', AppLang.fa: 'موقعیت:', AppLang.en: 'Location:'}),
                    t(item.location),
                  ),
                  const Divider(),
                  specRow(
                    t({AppLang.ps: 'مساحت:', AppLang.fa: 'مساحت:', AppLang.en: 'Total Area:'}),
                    t(item.area),
                  ),
                  if (item.rooms > 0) ...[
                    const Divider(),
                    specRow(
                      t({AppLang.ps: 'د کوټو شمېر:', AppLang.fa: 'تعداد اتاق ها:', AppLang.en: 'Bedrooms:'}),
                      '${item.rooms}',
                    ),
                  ],
                  if (item.baths > 0) ...[
                    const Divider(),
                    specRow(
                      t({AppLang.ps: 'تشنابونه:', AppLang.fa: 'تشناب ها:', AppLang.en: 'Bathrooms:'}),
                      '${item.baths}',
                    ),
                  ],
                  const Divider(),
                  specRow(
                    t({AppLang.ps: 'قانوني اسناد:', AppLang.fa: 'اسناد قانونی:', AppLang.en: 'Legal Docs:'}),
                    t(item.docs),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            t({AppLang.ps: 'تشریح او ځانګړتیاوې:', AppLang.fa: 'توضیحات و ویژگی ها:', AppLang.en: 'Description:'}),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(t(item.description), style: const TextStyle(height: 1.5)),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  onPressed: onCall,
                  icon: const Icon(Icons.phone),
                  label: Text(t({AppLang.ps: 'مستقیم زنګ', AppLang.fa: 'تماس مستقیم', AppLang.en: 'Call Now'})),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0F2537),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: onWhatsApp,
                  icon: const Icon(Icons.chat, color: Color(0xFFD4AF37)),
                  label: Text(
                    t({
                      AppLang.ps: 'د واټساپ له لارې معامله',
                      AppLang.fa: 'معامله از طریق واتساپ',
                      AppLang.en: 'Inquire on WhatsApp',
                    }),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget specRow(String label, String val) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.w600)),
        Flexible(
          child: Text(
            val,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F2537)),
          ),
        ),
      ],
    );
  }
}

class SubmitPropertyForm extends StatefulWidget {
  final AppLang lang;
  final void Function(String) onSend;

  const SubmitPropertyForm({
    super.key,
    required this.lang,
    required this.onSend,
  });

  @override
  State<SubmitPropertyForm> createState() => _SubmitPropertyFormState();
}

class _SubmitPropertyFormState extends State<SubmitPropertyForm> {
  final ownerCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final typeCtrl = TextEditingController();
  final locationCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final detailsCtrl = TextEditingController();

  String t(Map<AppLang, String> map) => map[widget.lang] ?? map[AppLang.ps]!;

  @override
  void dispose() {
    ownerCtrl.dispose();
    phoneCtrl.dispose();
    typeCtrl.dispose();
    locationCtrl.dispose();
    priceCtrl.dispose();
    detailsCtrl.dispose();
    super.dispose();
  }

  void submit() {
    if (ownerCtrl.text.trim().isEmpty ||
        phoneCtrl.text.trim().isEmpty ||
        typeCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t({
            AppLang.ps: 'مهرباني وکړئ نوم، شمېره او د ملکیت ډول ولیکئ.',
            AppLang.fa: 'لطفا نام، شماره و نوع ملکیت را بنویسید.',
            AppLang.en: 'Please enter name, phone, and property type.',
          })),
        ),
      );
      return;
    }

    final text = '*نوې معامله / ملکیت ثبتول - ښاري پراختيا*
'
        '👤 نوم: ${ownerCtrl.text.trim()}
'
        '📞 شمېره: ${phoneCtrl.text.trim()}
'
        '🏠 د ملکیت/پروژې ډول: ${typeCtrl.text.trim()}
'
        '📍 موقعیت: ${locationCtrl.text.trim()}
'
        '💰 اټکلي بیه: ${priceCtrl.text.trim()}
'
        '📝 نور معلومات: ${detailsCtrl.text.trim()}';

    widget.onSend(text);
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Text(
          t({
            AppLang.ps: 'خپل ملکیت یا ساختماني پروژه ثبت کړئ',
            AppLang.fa: 'ملکیت یا پروژه ساختمانی خود را ثبت کنید',
            AppLang.en: 'Submit Your Property or Construction Project',
          }),
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0F2537),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          t({
            AppLang.ps: 'که غواړئ خپل کور، ځمکه یا دوکان وپلورئ، په کرایه یې ورکړئ یا یې ودان کړئ، فورمه ډکه کړئ:',
            AppLang.fa: 'اگر می خواهید خانه، زمین یا دکان خود را بفروشید، به کرایه دهید یا اعمار کنید، فورم را خانه پری نمایید:',
            AppLang.en: 'Fill out the form below to sell, rent, or construct your property with our company:',
          }),
          style: const TextStyle(color: Colors.black54, fontSize: 13),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: ownerCtrl,
          decoration: InputDecoration(
            labelText: t({AppLang.ps: 'ستاسو بشپړ نوم', AppLang.fa: 'نام کامل شما', AppLang.en: 'Your Full Name'}),
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.person),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: phoneCtrl,
          keyboardType: TextInputType.phone,
          decoration: InputDecoration(
            labelText: t({AppLang.ps: 'د اړیکې شمېره', AppLang.fa: 'شماره تماس', AppLang.en: 'Phone Number'}),
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.phone),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: typeCtrl,
          decoration: InputDecoration(
            labelText: t({
              AppLang.ps: 'د معامله ډول (کور، ځمکه، اپارتمان، نقشه)',
              AppLang.fa: 'نوع معامله (خانه، زمین، آپارتمان، نقشه)',
              AppLang.en: 'Property / Service Type (House, Land, Design)',
            }),
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.home_work),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: locationCtrl,
          decoration: InputDecoration(
            labelText: t({AppLang.ps: 'موقعیت / پته', AppLang.fa: 'موقعیت / آدرس', AppLang.en: 'Location / Address'}),
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.location_on),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: priceCtrl,
          decoration: InputDecoration(
            labelText: t({AppLang.ps: 'غوښتل شوې بیه / بودیجه', AppLang.fa: 'قیمت / بودجه پیشنهادی', AppLang.en: 'Expected Price / Budget'}),
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.attach_money),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: detailsCtrl,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: t({AppLang.ps: 'نور مشخصات (مساحت، کوټې...)', AppLang.fa: 'سایر مشخصات (مساحت، اتاق ها...)', AppLang.en: 'Additional Details (Area, Rooms...)'}),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF0F2537),
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
          onPressed: submit,
          icon: const Icon(Icons.send, color: Color(0xFFD4AF37)),
          label: Text(
            t({
              AppLang.ps: 'د واټساپ له لارې شرکت ته لېږل',
              AppLang.fa: 'ارسال به شرکت از طریق واتساپ',
              AppLang.en: 'Send to Company via WhatsApp',
            }),
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
