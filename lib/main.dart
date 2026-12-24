import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';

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
  ThemeMode themeMode = ThemeMode.light;

  void changeLang(AppLang lang) {
    setState(() => currentLang = lang);
  }

  void toggleTheme() {
    setState(() {
      themeMode = themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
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
      themeMode: themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: navy,
          secondary: gold,
          brightness: Brightness.light,
        ),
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
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: Directionality(
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: InternetGate(
          lang: currentLang,
          child: MainScreen(
            lang: currentLang,
            onLangChanged: changeLang,
            themeMode: themeMode,
            onToggleTheme: toggleTheme,
          ),
        ),
      ),
    );
  }
}

class InternetGate extends StatefulWidget {
  final AppLang lang;
  final Widget child;
  const InternetGate({super.key, required this.lang, required this.child});

  @override
  State<InternetGate> createState() => _InternetGateState();
}

class _InternetGateState extends State<InternetGate> {
  bool? hasInternet;

  @override
  void initState() {
    super.initState();
    checkConnection();
  }

  Future<void> checkConnection() async {
    setState(() => hasInternet = null);
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      if (mounted) {
        setState(() => hasInternet = result.isNotEmpty && result[0].rawAddress.isNotEmpty);
      }
    } catch (_) {
      if (mounted) setState(() => hasInternet = false);
    }
  }

  String tr(String ps, String fa, String en) {
    if (widget.lang == AppLang.ps) return ps;
    if (widget.lang == AppLang.fa) return fa;
    return en;
  }

  @override
  Widget build(BuildContext context) {
    if (hasInternet == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (hasInternet == false) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.wifi_off, size: 80, color: Colors.redAccent),
                const SizedBox(height: 16),
                Text(
                  tr('انټرنیټ نشته!', 'اینترنت وصل نیست!', 'No Internet Connection!'),
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  tr(
                    'دا اپلیکیشن یوازې په انټرنیټ کار کوي. مهرباني وکړئ خپل انټرنیټ چالان کړئ.',
                    'این اپلیکیشن تنها با اینترنت کار می‌کند. لطفاً اینترنت خود را وصل کنید.',
                    'This app requires an active internet connection.',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: checkConnection,
                  icon: const Icon(Icons.refresh),
                  label: Text(tr('بیا هڅه وکړئ', 'تلاش مجدد', 'Try Again')),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return widget.child;
  }
}

class MainScreen extends StatefulWidget {
  final AppLang lang;
  final ValueChanged<AppLang> onLangChanged;
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  const MainScreen({
    super.key,
    required this.lang,
    required this.onLangChanged,
    required this.themeMode,
    required this.onToggleTheme,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tabIndex = 0;
  String selectedCat = 'all';
  String query = '';

  String? currentUserPhone;
  String? currentUserName;
  String role = 'guest'; // 'super_admin', 'admin', 'user', 'guest'

  @override
  void initState() {
    super.initState();
    loadSavedLogin();
  }

  Future<void> loadSavedLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPhone = prefs.getString('user_phone');
    if (savedPhone != null && savedPhone.isNotEmpty) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(savedPhone)
            .get();
        if (doc.exists && mounted) {
          final data = doc.data()!;
          setState(() {
            currentUserPhone = savedPhone;
            currentUserName = data['name'] ?? savedPhone;
            role = data['role'] ?? 'user';
          });
        }
      } catch (_) {}
    }
  }

  Future<void> saveLogin(String phone, String name, String userRole) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_phone', phone);
    if (mounted) {
      setState(() {
        currentUserPhone = phone;
        currentUserName = name;
        role = userRole;
      });
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_phone');
    if (mounted) {
      setState(() {
        currentUserPhone = null;
        currentUserName = null;
        role = 'guest';
        tabIndex = 0;
      });
    }
  }

  String tr(String ps, String fa, String en) {
    if (widget.lang == AppLang.ps) return ps;
    if (widget.lang == AppLang.fa) return fa;
    return en;
  }

  bool get isAdmin => role == 'super_admin' || role == 'admin';
  bool get isSuperAdmin => role == 'super_admin';

  Future<void> openWhatsApp(String text) async {
    final encoded = Uri.encodeComponent(text);
    final url = Uri.parse('https://wa.me/93707065851?text=$encoded');
    try {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('واټساپ خلاص نشو', 'واتساپ باز نشد', 'Could not open WhatsApp'))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final List<Widget> pages = [
      buildExplore(),
      if (isAdmin) buildSubmitProperty(),
      if (isSuperAdmin) buildSuperAdminPanel(),
      buildAccountPage(),
      buildAbout(),
    ];

    final List<NavigationDestination> navItems = [
      NavigationDestination(
        icon: const Icon(Icons.home_work_outlined),
        selectedIcon: const Icon(Icons.home_work),
        label: tr('ملکیتونه', 'ملکیت‌ها', 'Properties'),
      ),
      if (isAdmin)
        NavigationDestination(
          icon: const Icon(Icons.add_business_outlined),
          selectedIcon: const Icon(Icons.add_business),
          label: tr('ثبتول', 'ثبت', 'Post'),
        ),
      if (isSuperAdmin)
        NavigationDestination(
          icon: const Icon(Icons.admin_panel_settings_outlined),
          selectedIcon: const Icon(Icons.admin_panel_settings),
          label: tr('اډمینان', 'ادمین‌ها', 'Admins'),
        ),
      NavigationDestination(
        icon: const Icon(Icons.person_outline),
        selectedIcon: const Icon(Icons.person),
        label: currentUserPhone == null
            ? tr('ننوتل', 'ورود', 'Sign In')
            : tr('حساب', 'حساب', 'Account'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.business_outlined),
        selectedIcon: const Icon(Icons.business),
        label: tr('زموږ په اړه', 'درباره ما', 'About'),
      ),
    ];

    if (tabIndex >= pages.length) tabIndex = 0;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFF4F6F9),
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
                errorBuilder: (c, e, s) => const Icon(Icons.apartment, color: gold, size: 30),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                tr('ښاري پراختيا', 'شهری پراختیا', 'Shari Parakhtia'),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: widget.onToggleTheme,
            tooltip: 'Theme',
            icon: Icon(
              widget.themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode,
              color: gold,
            ),
          ),
          PopupMenuButton<AppLang>(
            initialValue: widget.lang,
            onSelected: widget.onLangChanged,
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
                    widget.lang == AppLang.ps ? 'پښتو' : (widget.lang == AppLang.fa ? 'دري' : 'EN'),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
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
      body: pages[tabIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tabIndex,
        onDestinationSelected: (i) => setState(() => tabIndex = i),
        destinations: navItems,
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
              hintText: tr('کور، ځمکه یا ولایت ولټوئ...', 'جستجوی خانه، زمین یا ولایت...', 'Search property or province...'),
              hintStyle: const TextStyle(color: Colors.white70),
              prefixIcon: const Icon(Icons.search, color: gold),
              filled: true,
              fillColor: Colors.white12,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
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
                  labelStyle: TextStyle(color: isSel ? Colors.white : null, fontWeight: FontWeight.bold),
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
              final filtered = docs.where((doc) {
                final d = doc.data() as Map<String, dynamic>;
                final cat = d['catKey'] ?? 'house';
                final title = (d['title'] ?? '').toString().toLowerCase();
                final loc = (d['location'] ?? '').toString().toLowerCase();
                final catMatch = selectedCat == 'all' || cat == selectedCat;
                final q = query.toLowerCase();
                return catMatch && (title.contains(q) || loc.contains(q));
              }).toList();

              if (filtered.isEmpty) {
                return Center(
                  child: Text(tr('تر اوسه کوم ملکیت نشته', 'هنوز ملکیتی ثبت نشده است', 'No properties posted yet')),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final doc = filtered[index];
                  final d = doc.data() as Map<String, dynamic>;
                  final String? imageBase64 = d['imageBase64'];
                  final String? videoUrl = d['videoUrl'];
                  Uint8List? imageBytes;
                  if (imageBase64 != null && imageBase64.isNotEmpty) {
                    try {
                      imageBytes = base64Decode(imageBase64);
                    } catch (_) {}
                  }

                  return Card(
                    margin: const EdgeInsets.only(bottom: 14),
                    elevation: 3,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => openPropertyDetails(doc.id, d, imageBytes),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            height: 190,
                            decoration: const BoxDecoration(
                              color: navy,
                              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                            ),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                if (imageBytes != null)
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                    child: Image.memory(imageBytes, fit: BoxFit.cover),
                                  )
                                else
                                  const Center(child: Icon(Icons.villa, size: 72, color: gold)),
                                Positioned(
                                  top: 12,
                                  right: 12,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(color: gold, borderRadius: BorderRadius.circular(8)),
                                    child: Text(
                                      d['deal'] ?? tr('د خرڅلاو لپاره', 'برای فروش', 'For Sale'),
                                      style: const TextStyle(color: navy, fontWeight: FontWeight.bold, fontSize: 12),
                                    ),
                                  ),
                                ),
                                if (videoUrl != null && videoUrl.isNotEmpty)
                                  Positioned(
                                    bottom: 10,
                                    left: 10,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.black87,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(Icons.play_circle_fill, color: gold, size: 18),
                                          const SizedBox(width: 4),
                                          Text(
                                            tr('ویډیو لري', 'دارای ویدیو', 'Has Video'),
                                            style: const TextStyle(color: Colors.white, fontSize: 11),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                if (isAdmin)
                                  Positioned(
                                    top: 8,
                                    left: 8,
                                    child: CircleAvatar(
                                      backgroundColor: Colors.red,
                                      radius: 18,
                                      child: IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.white, size: 18),
                                        onPressed: () async {
                                          await FirebaseFirestore.instance
                                              .collection('properties')
                                              .doc(doc.id)
                                              .delete();
                                        },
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
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        d['title'] ?? '',
                                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    Text(
                                      d['price'] ?? '',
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
                                    const Icon(Icons.location_on, size: 16, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(d['location'] ?? '', style: const TextStyle(color: Colors.grey)),
                                    ),
                                  ],
                                ),
                                if ((d['area'] ?? '').toString().isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      const Icon(Icons.square_foot, size: 16, color: Colors.grey),
                                      const SizedBox(width: 4),
                                      Text(d['area'], style: const TextStyle(color: Colors.grey)),
                                    ],
                                  ),
                                ],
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

  void openPropertyDetails(String docId, Map<String, dynamic> d, Uint8List? imageBytes) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          maxChildSize: 0.95,
          builder: (context, scrollCtrl) {
            final videoUrl = (d['videoUrl'] ?? '').toString();
            return ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.all(20),
              children: [
                if (imageBytes != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.memory(imageBytes, height: 220, fit: BoxFit.cover),
                  ),
                const SizedBox(height: 16),
                Text(d['title'] ?? '', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text(
                  d['price'] ?? '',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFB4860B)),
                ),
                const Divider(height: 24),
                ListTile(
                  leading: const Icon(Icons.location_on),
                  title: Text(tr('موقعیت', 'موقعیت', 'Location')),
                  subtitle: Text(d['location'] ?? ''),
                ),
                if ((d['area'] ?? '').toString().isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.square_foot),
                    title: Text(tr('مساحت', 'مساحت', 'Area')),
                    subtitle: Text(d['area']),
                  ),
                if ((d['desc'] ?? '').toString().isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.description),
                    title: Text(tr('تفصیل', 'توضیحات', 'Description')),
                    subtitle: Text(d['desc']),
                  ),
                if (videoUrl.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final uri = Uri.tryParse(videoUrl);
                      if (uri != null) {
                        await launchUrl(uri, mode: LaunchMode.externalApplication);
                      }
                    },
                    icon: const Icon(Icons.play_circle_fill),
                    label: Text(tr('د جایداد ویډیو کتل', 'مشاهده ویدیو ملکیت', 'Watch Property Video')),
                  ),
                ],
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF25D366),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => openWhatsApp(
                    'سلام! زه د دې جایداد په اړه معلومات غواړم: ${d['title']} - ${d['price']}',
                  ),
                  icon: const Icon(Icons.chat),
                  label: Text(tr('په واټساپ اړیکه ونیسئ', 'تماس در واتساپ', 'Contact on WhatsApp')),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget buildSubmitProperty() {
    return PropertyPostForm(lang: widget.lang, onPosted: () => setState(() => tabIndex = 0));
  }

  Widget buildSuperAdminPanel() {
    return SuperAdminPanel(lang: widget.lang, currentPhone: currentUserPhone!);
  }

  Widget buildAccountPage() {
    return AccountAuthPage(
      lang: widget.lang,
      currentUserPhone: currentUserPhone,
      currentUserName: currentUserName,
      role: role,
      onLoggedIn: saveLogin,
      onLogout: logout,
    );
  }

  Widget buildAbout() {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);

    final services = [
      tr(
        'د کورونو، ځمکو او اپارتمانونو پېر او پلور',
        'خرید و فروش منازل، زمین‌ها و آپارتمان‌ها',
        'Buying & Selling Houses, Land & Apartments',
      ),
      tr(
        'د تجارتي دوکانونو، مارکیټونو او استوګنځایونو کرایه او ګروي',
        'کرایه و گروی دوکان‌های تجارتی، مارکیت‌ها و منازل',
        'Commercial & Residential Rentals and Leases',
      ),
      tr(
        'د ودانیو انجنیري نقشه، ډیزاین او بشپړ ساختماني قراردادونه',
        'نقشه‌کشی انجنیری، دیزاین و قراردادهای کامل ساختمانی',
        'Architectural Engineering, Design & Construction',
      ),
      tr(
        'د شرعي قبالو، اسنادو او ملکیتونو قانوني ارزونه او ثبت',
        'بررسی قانونی و ثبت قباله‌های شرعی و اسناد ملکیت',
        'Legal Title, Deed Verification & Registration',
      ),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: navy,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 72,
                  height: 72,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) =>
                      const Icon(Icons.apartment, size: 64, color: gold),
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
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                tr(
                  'کندهار، افغانستان',
                  'قندهار، افغانستان',
                  'Kandahar, Afghanistan',
                ),
                style: const TextStyle(
                  color: gold,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('زموږ خدمات', 'خدمات ما', 'Our Services'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Divider(height: 20),
                ...services.map(
                  (s) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.check_circle, color: gold, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            s,
                            style: const TextStyle(fontSize: 15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.location_on, color: navy),
                title: Text(tr('د دفتر پته', 'آدرس دفتر', 'Office Address')),
                subtitle: Text(tr(
                  'کندهار ښار، افغانستان',
                  'شهر قندهار، افغانستان',
                  'Kandahar City, Afghanistan',
                )),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.access_time, color: navy),
                title: Text(tr('د کار وخت', 'ساعات کاری', 'Working Hours')),
                subtitle: Text(tr(
                  'شنبه تر پنجشنبه: ۸:۰۰ سهار – ۵:۰۰ ماښام',
                  'شنبه تا پنجشنبه: ۸:۰۰ صبح – ۵:۰۰ عصر',
                  'Saturday – Thursday: 8:00 AM – 5:00 PM',
                )),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF25D366),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: () => openWhatsApp(
            tr(
              'سلام ښاري پراختيا! زه د خدماتو او ملکیتونو په اړه معلومات غواړم.',
              'سلام شهری پراختیا! در مورد خدمات و ملکیت‌ها معلومات می‌خواهم.',
              'Hello Shari Parakhtia! I need information about your properties and services.',
            ),
          ),
          icon: const Icon(Icons.chat),
          label: Text(
            tr(
              'مستقیم واټساپ (+93 70 706 5851)',
              'واتساپ مستقیم (+93 70 706 5851)',
              'Direct WhatsApp (+93 70 706 5851)',
            ),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}

class PropertyPostForm extends StatefulWidget {
  final AppLang lang;
  final VoidCallback onPosted;
  const PropertyPostForm({super.key, required this.lang, required this.onPosted});

  @override
  State<PropertyPostForm> createState() => _PropertyPostFormState();
}

class _PropertyPostFormState extends State<PropertyPostForm> {
  final titleCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final areaCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final videoLinkCtrl = TextEditingController();

  String selectedCat = 'house';
  String selectedCurrency = 'AFN (افغاني)';
  String selectedProvince = 'کندهار (Kandahar)';
  String selectedAreaUnit = 'متر مربع (m²)';
  String? pickedImageBase64;
  String? pickedVideoName;
  bool isSaving = false;

  final List<String> currencies = [
    'AFN (افغاني)',
    'USD (امریکایي ډالر)',
    'PKR (پاکستانۍ کلدارې)',
    'IRR (ایراني تومان)',
    'AED (اماراتي درهم)',
    'SAR (سعودي ریال)',
    'EUR (یورو)',
    'GBP (پونډ)',
    'INR (هندي روپۍ)',
    'TRY (ترکي لیره)',
  ];

  final List<String> provinces = [
    'کندهار (Kandahar)',
    'کابل (Kabul)',
    'هرات (Herat)',
    'بلخ (Balkh)',
    'ننګرهار (Nangarhar)',
    'هلمند (Helmand)',
    'کندز (Kunduz)',
    'بغلان (Baghlan)',
    'غزني (Ghazni)',
    'خوست (Khost)',
    'پکتیا (Paktia)',
    'پکتیکا (Paktika)',
    'فراه (Farah)',
    'نیمروز (Nimroz)',
    'زابل (Zabul)',
    'اروزګان (Uruzgan)',
    'بدخشان (Badakhshan)',
    'تخار (Takhar)',
    'پروان (Parwan)',
    'کاپیسا (Kapisa)',
    'لوګر (Logar)',
    'میدان وردګ (Wardak)',
    'بامیان (Bamyan)',
    'دایکندي (Daykundi)',
    'غور (Ghor)',
    'بادغیس (Badghis)',
    'فاریاب (Faryab)',
    'جوزجان (Jowzjan)',
    'سرپل (Sar-e Pol)',
    'سمنګان (Samangan)',
    'لغمان (Laghman)',
    'کونړ (Kunar)',
    'نورستان (Nuristan)',
    'پنجشیر (Panjshir)',
  ];

  final List<String> areaUnits = [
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

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 900,
      maxHeight: 900,
      imageQuality: 70,
    );
    if (file != null) {
      final bytes = await file.readAsBytes();
      setState(() {
        pickedImageBase64 = base64Encode(bytes);
      });
    }
  }

  Future<void> pickVideo() async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickVideo(source: ImageSource.gallery);
    if (file != null) {
      setState(() {
        pickedVideoName = file.name;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(tr(
              'ویډیو انتخاب شوه! که غواړئ آنلاین هم وکتل شي، لاندې د ویډیو لینک (لکه YouTube/Drive) هم ورکولی شئ.',
              'ویدیو انتخاب شد! برای نمایش آنلاین می‌توانید لینک ویدیو را نیز وارد کنید.',
              'Video selected! You can also paste an online video link below.',
            )),
          ),
        );
      }
    }
  }

  Future<void> submit() async {
    if (titleCtrl.text.trim().isEmpty || priceCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('مهرباني وکړئ عنوان او بیه ولیکئ', 'عنوان و قیمت را وارد کنید', 'Enter title and price'))),
      );
      return;
    }

    setState(() => isSaving = true);
    try {
      final fullLocation = addressCtrl.text.trim().isEmpty
          ? selectedProvince
          : '$selectedProvince - ${addressCtrl.text.trim()}';
      final fullArea = areaCtrl.text.trim().isEmpty
          ? ''
          : '${areaCtrl.text.trim()} $selectedAreaUnit';

      await FirebaseFirestore.instance.collection('properties').add({
        'title': titleCtrl.text.trim(),
        'catKey': selectedCat,
        'deal': tr('د خرڅلاو لپاره', 'برای فروش', 'For Sale'),
        'price': '${priceCtrl.text.trim()} $selectedCurrency',
        'location': fullLocation,
        'area': fullArea,
        'desc': descCtrl.text.trim(),
        'imageBase64': pickedImageBase64 ?? '',
        'videoUrl': videoLinkCtrl.text.trim(),
        'videoFileName': pickedVideoName ?? '',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text(tr('جایداد له عکس/معلوماتو سره په بریالیتوب ثبت شو!', 'ملکیت با موفقیت ثبت شد!', 'Property posted successfully!')),
          ),
        );
        widget.onPosted();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: Colors.red, content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          tr('نوی جایداد ثبتول', 'ثبت ملکیت جدید', 'Post New Property'),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: pickImage,
                icon: const Icon(Icons.photo_library),
                label: Text(
                  pickedImageBase64 != null
                      ? tr('عکس انتخاب شو ✔', 'عکس انتخاب شد ✔', 'Photo Selected ✔')
                      : tr('عکس انتخاب کړئ', 'انتخاب عکس', 'Pick Photo'),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: pickVideo,
                icon: const Icon(Icons.video_library),
                label: Text(
                  pickedVideoName != null
                      ? tr('ویډیو انتخاب شوه ✔', 'ویدیو انتخاب شد ✔', 'Video Selected ✔')
                      : tr('ویډیو انتخاب کړئ', 'انتخاب ویدیو', 'Pick Video'),
                ),
              ),
            ),
          ],
        ),
        if (pickedImageBase64 != null) ...[
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.memory(base64Decode(pickedImageBase64!), height: 150, fit: BoxFit.cover),
          ),
        ],
        const SizedBox(height: 12),
        TextField(
          controller: videoLinkCtrl,
          decoration: InputDecoration(
            labelText: tr('د ویډیو لینک (اختیاري - YouTube/Drive)', 'لینک ویدیو (اختیاری)', 'Video URL (Optional)'),
            prefixIcon: const Icon(Icons.link),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: selectedCat,
          decoration: InputDecoration(
            labelText: tr('د جایداد ډول', 'نوع ملکیت', 'Property Category'),
            border: const OutlineInputBorder(),
          ),
          items: [
            DropdownMenuItem(value: 'house', child: Text(tr('کور / حویلي', 'خانه / حویلی', 'House'))),
            DropdownMenuItem(value: 'apartment', child: Text(tr('اپارتمان', 'آپارتمان', 'Apartment'))),
            DropdownMenuItem(value: 'commercial', child: Text(tr('تجارتي دوکان', 'دوکان تجارتی', 'Commercial'))),
            DropdownMenuItem(value: 'land', child: Text(tr('ځمکه', 'زمین', 'Land'))),
            DropdownMenuItem(value: 'construction', child: Text(tr('ساختماني خدمت', 'خدمات ساختمانی', 'Construction'))),
          ],
          onChanged: (v) => setState(() => selectedCat = v!),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: titleCtrl,
          decoration: InputDecoration(
            labelText: tr('د ملکیت عنوان', 'عنوان ملکیت', 'Property Title'),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: priceCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: tr('بیه (نرخ)', 'قیمت', 'Price'),
                  border: const OutlineInputBorder(),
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
                  border: const OutlineInputBorder(),
                ),
                items: currencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) => setState(() => selectedCurrency = v!),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: selectedProvince,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: tr('ولایت (۳۴ ولایتونه)', 'ولایت (۳۴ ولایت)', 'Province (34 Provinces)'),
            border: const OutlineInputBorder(),
          ),
          items: provinces.map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
          onChanged: (v) => setState(() => selectedProvince = v!),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: addressCtrl,
          decoration: InputDecoration(
            labelText: tr('دقیق پته / ناحیه / کوڅه', 'آدرس دقیق / ناحیه', 'Exact Address / Area'),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextField(
                controller: areaCtrl,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: tr('مساحت', 'مساحت', 'Area'),
                  border: const OutlineInputBorder(),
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
                  border: const OutlineInputBorder(),
                ),
                items: areaUnits.map((u) => DropdownMenuItem(value: u, child: Text(u))).toList(),
                onChanged: (v) => setState(() => selectedAreaUnit = v!),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: descCtrl,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: tr('نور تفصیلات', 'توضیحات بیشتر', 'Description'),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 18),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0F2942),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: isSaving ? null : submit,
          icon: const Icon(Icons.cloud_upload),
          label: Text(isSaving
              ? tr('ثبتېږي...', 'در حال ثبت...', 'Saving...')
              : tr('په Firebase کې ثبت کړئ', 'ثبت در Firebase', 'Publish to Firebase')),
        ),
      ],
    );
  }
}

class AccountAuthPage extends StatefulWidget {
  final AppLang lang;
  final String? currentUserPhone;
  final String? currentUserName;
  final String role;
  final Future<void> Function(String phone, String name, String role) onLoggedIn;
  final Future<void> Function() onLogout;

  const AccountAuthPage({
    super.key,
    required this.lang,
    required this.currentUserPhone,
    required this.currentUserName,
    required this.role,
    required this.onLoggedIn,
    required this.onLogout,
  });

  @override
  State<AccountAuthPage> createState() => _AccountAuthPageState();
}

class _AccountAuthPageState extends State<AccountAuthPage> {
  bool isSignUp = false;
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  bool loading = false;

  String tr(String ps, String fa, String en) {
    if (widget.lang == AppLang.ps) return ps;
    if (widget.lang == AppLang.fa) return fa;
    return en;
  }

  Future<void> handleAuth() async {
    final phone = phoneCtrl.text.trim();
    final pass = passCtrl.text.trim();
    final name = nameCtrl.text.trim();

    if (phone.isEmpty || pass.isEmpty || (isSignUp && name.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('ټولې خانې ډکې کړئ', 'همه خانه‌ها را پر کنید', 'Fill all fields'))),
      );
      return;
    }

    setState(() => loading = true);
    try {
      final usersRef = FirebaseFirestore.instance.collection('users');
      final doc = await usersRef.doc(phone).get();

      if (isSignUp) {
        if (doc.exists) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(tr('دا شماره یا ایمیل مخکې ثبت شوی دی', 'این شماره قبلاً ثبت شده', 'Already registered'))),
            );
          }
        } else {
          final existingSuper = await usersRef.where('role', isEqualTo: 'super_admin').limit(1).get();
          final assignedRole = existingSuper.docs.isEmpty ? 'super_admin' : 'user';
          await usersRef.doc(phone).set({
            'name': name,
            'phone': phone,
            'password': pass,
            'role': assignedRole,
            'createdAt': FieldValue.serverTimestamp(),
          });
          await widget.onLoggedIn(phone, name, assignedRole);
        }
      } else {
        if (!doc.exists || doc.data()?['password'] != pass) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(backgroundColor: Colors.red, content: Text(tr('شماره یا پاسورډ غلط دی', 'شماره یا رمز اشتباه است', 'Invalid credentials'))),
            );
          }
        } else {
          final data = doc.data()!;
          await widget.onLoggedIn(phone, data['name'] ?? phone, data['role'] ?? 'user');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> showChangeMyCredentialsDialog() async {
    final newPhoneCtrl = TextEditingController(text: widget.currentUserPhone);
    final newPassCtrl = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr('خپل ایمیل/شماره او پاسورډ بدلول', 'تغییر ایمیل و رمز عبور', 'Change Credentials')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: newPhoneCtrl,
              decoration: InputDecoration(labelText: tr('نوی ایمیل یا شماره', 'ایمیل یا شماره جدید', 'New Email/Phone')),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: newPassCtrl,
              decoration: InputDecoration(labelText: tr('نوی پاسورډ', 'رمز عبور جدید', 'New Password')),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(tr('لغوه', 'لغو', 'Cancel'))),
          ElevatedButton(
            onPressed: () async {
              final np = newPhoneCtrl.text.trim();
              final npass = newPassCtrl.text.trim();
              if (np.isEmpty || npass.isEmpty) return;

              final usersRef = FirebaseFirestore.instance.collection('users');
              if (np != widget.currentUserPhone) {
                await usersRef.doc(widget.currentUserPhone).delete();
              }
              await usersRef.doc(np).set({
                'name': widget.currentUserName ?? 'Super Admin',
                'phone': np,
                'password': npass,
                'role': 'super_admin',
              });
              await widget.onLoggedIn(np, widget.currentUserName ?? 'Super Admin', 'super_admin');
              if (context.mounted) Navigator.pop(context);
            },
            child: Text(tr('خوندي کول', 'ذخیره', 'Save')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.currentUserPhone != null) {
      return ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const CircleAvatar(radius: 36, child: Icon(Icons.person, size: 40)),
                  const SizedBox(height: 12),
                  Text(widget.currentUserName ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(widget.currentUserPhone ?? '', style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 8),
                  Chip(
                    label: Text(
                      widget.role == 'super_admin'
                          ? tr('اصلي اډمین (Super Admin)', 'ادمین اصلی', 'Super Admin')
                          : (widget.role == 'admin'
                              ? tr('فرعي اډمین (Admin)', 'ادمین فرعی', 'Sub Admin')
                              : tr('عادي کاروونکی', 'کاربر عادی', 'User')),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (widget.role == 'super_admin') ...[
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: showChangeMyCredentialsDialog,
              icon: const Icon(Icons.key),
              label: Text(tr('خپل ایمیل/شماره او پاسورډ بدل کړئ', 'تغییر ایمیل و رمز عبور خود', 'Change My Email & Password')),
            ),
          ],
          const SizedBox(height: 14),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout),
            label: Text(tr('له حساب څخه وتل (Logout)', 'خروج از حساب', 'Logout')),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          isSignUp
              ? tr('نوی حساب جوړول (Sign Up)', 'ساخت حساب جدید', 'Create Account')
              : tr('حساب ته ننوتل (Sign In)', 'ورود به حساب', 'Sign In'),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        if (isSignUp) ...[
          TextField(
            controller: nameCtrl,
            decoration: InputDecoration(
              labelText: tr('بشپړ نوم', 'نام مکمل', 'Full Name'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
        ],
        TextField(
          controller: phoneCtrl,
          decoration: InputDecoration(
            labelText: tr('موبایل شماره یا ایمیل', 'شماره موبایل یا ایمیل', 'Phone or Email'),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: passCtrl,
          obscureText: true,
          decoration: InputDecoration(
            labelText: tr('پاسورډ', 'رمز عبور', 'Password'),
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 18),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0F2942),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          onPressed: loading ? null : handleAuth,
          child: Text(isSignUp ? tr('ثبت نام (Sign Up)', 'ثبت نام', 'Sign Up') : tr('ننوتل (Sign In)', 'ورود', 'Sign In')),
        ),
        TextButton(
          onPressed: () => setState(() => isSignUp = !isSignUp),
          child: Text(
            isSignUp
                ? tr('مخکې حساب لرئ؟ دلته ننوځئ', 'قبلاً حساب دارید؟ وارد شوید', 'Already have an account? Sign In')
                : tr('نوی حساب جوړ کړئ (Sign Up)', 'ساخت حساب جدید', 'Create new account (Sign Up)'),
          ),
        ),
      ],
    );
  }
}

class SuperAdminPanel extends StatefulWidget {
  final AppLang lang;
  final String currentPhone;
  const SuperAdminPanel({super.key, required this.lang, required this.currentPhone});

  @override
  State<SuperAdminPanel> createState() => _SuperAdminPanelState();
}

class _SuperAdminPanelState extends State<SuperAdminPanel> {
  final adminNameCtrl = TextEditingController();
  final adminPhoneCtrl = TextEditingController();
  final adminPassCtrl = TextEditingController();

  String tr(String ps, String fa, String en) {
    if (widget.lang == AppLang.ps) return ps;
    if (widget.lang == AppLang.fa) return fa;
    return en;
  }

  Future<void> createSubAdmin() async {
    final name = adminNameCtrl.text.trim();
    final phone = adminPhoneCtrl.text.trim();
    final pass = adminPassCtrl.text.trim();
    if (name.isEmpty || phone.isEmpty || pass.isEmpty) return;

    await FirebaseFirestore.instance.collection('users').doc(phone).set({
      'name': name,
      'phone': phone,
      'password': pass,
      'role': 'admin',
      'createdAt': FieldValue.serverTimestamp(),
    });

    adminNameCtrl.clear();
    adminPhoneCtrl.clear();
    adminPassCtrl.clear();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Text(tr('نوی اډمین له ټاکلي پاسورډ سره جوړ شو!', 'ادمین جدید با رمز تعیین شده ساخته شد!', 'Sub-admin created!')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          tr('د اډمینانو مدیریت (یوازې اصلي اډمین)', 'مدیریت ادمین‌ها', 'Manage Admins (Super Admin)'),
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  tr('نوي اډمین ته حساب او پاسورډ ټاکل', 'تعیین حساب و رمز برای ادمین جدید', 'Create Sub-Admin with Password'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: adminNameCtrl,
                  decoration: InputDecoration(
                    labelText: tr('د اډمین نوم', 'نام ادمین', 'Admin Name'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: adminPhoneCtrl,
                  decoration: InputDecoration(
                    labelText: tr('شماره یا ایمیل', 'شماره یا ایمیل', 'Phone or Email'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: adminPassCtrl,
                  decoration: InputDecoration(
                    labelText: tr('ورته پاسورډ وټاکئ (بدلولی یې نشي)', 'تعیین رمز عبور', 'Assign Password'),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: createSubAdmin,
                  icon: const Icon(Icons.person_add),
                  label: Text(tr('اډمین اضافه کړئ', 'افزودن ادمین', 'Add Sub-Admin')),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(tr('موجوده اډمینان:', 'ادمین‌های فعلی:', 'Active Sub-Admins:'), style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'admin').snapshots(),
          builder: (context, snapshot) {
            final docs = snapshot.data?.docs ?? [];
            if (docs.isEmpty) {
              return Text(tr('تر اوسه بل اډمین نشته', 'هنوز ادمین دیگری نیست', 'No sub-admins yet'));
            }
            return Column(
              children: docs.map((doc) {
                final d = doc.data() as Map<String, dynamic>;
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.admin_panel_settings),
                    title: Text(d['name'] ?? ''),
                    subtitle: Text('${d['phone']} | Pass: ${d['password']}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        await FirebaseFirestore.instance.collection('users').doc(doc.id).delete();
                      },
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}
