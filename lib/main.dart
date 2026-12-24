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

const List<String> worldCurrencies = [
  'AFN (افغاني)',
  'USD (ډالر)',
  'PKR (کلدارې)',
  'IRR (تومان)',
  'AED (درهم)',
  'SAR (ریال)',
  'EUR (یورو)',
  'GBP (پونډ)',
  'INR (روپۍ)',
  'TRY (لیره)',
  'CAD (کاناډايي ډالر)',
  'AUD (آسټرالیایي ډالر)',
];

const List<String> afghanProvinces = [
  'کندهار (Kandahar)',
  'کابل (Kabul)',
  'هرات (Herat)',
  'بلخ / مزار (Balkh)',
  'ننګرهار / جلال اباد (Nangarhar)',
  'هلمند (Helmand)',
  'زابل (Zabul)',
  'اروزګان (Urozgan)',
  'غزني (Ghazni)',
  'پکتیا (Paktia)',
  'پکتیکا (Paktika)',
  'خوست (Khost)',
  'لوګر (Logar)',
  'میدان وردګ (Wardak)',
  'بامیان (Bamyan)',
  'دایکندي (Daykundi)',
  'غور (Ghor)',
  'فراه (Farah)',
  'نیمروز (Nimroz)',
  'بادغیس (Badghis)',
  'فاریاب (Faryab)',
  'جوزجان (Jowzjan)',
  'سرپل (Sar-e Pol)',
  'سمنګان (Samangan)',
  'کندز (Kunduz)',
  'تخار (Takhar)',
  'بدخشان (Badakhshan)',
  'بغلان (Baghlan)',
  'پروان (Parwan)',
  'کاپیسا (Kapisa)',
  'پنجشیر (Panjshir)',
  'لغمان (Laghman)',
  'کونړ (Kunar)',
  'نورستان (Nuristan)',
];

const List<String> areaUnits = [
  'متر مربع (m²)',
  'متر (m)',
  'بسوه (Biswa)',
  'جریب (Jerib)',
  'هکتار (Hectare)',
  'فوټ مربع (sq ft)',
  'ګز مربع (sq yd)',
  'نمره / پلاټ (Plot)',
];

class ShariParakhtiaApp extends StatefulWidget {
  const ShariParakhtiaApp({super.key});

  @override
  State<ShariParakhtiaApp> createState() => _ShariParakhtiaAppState();
}

class _ShariParakhtiaAppState extends State<ShariParakhtiaApp> {
  AppLang currentLang = AppLang.ps;
  ThemeMode themeMode = ThemeMode.light;

  void changeLang(AppLang lang) {
    setState(() {
      currentLang = lang;
    });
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
        scaffoldBackgroundColor: const Color(0xFF121212),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: Directionality(
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: InternetGate(
          lang: currentLang,
          themeMode: themeMode,
          onLangChanged: changeLang,
          onThemeToggled: toggleTheme,
        ),
      ),
    );
  }
}

class InternetGate extends StatefulWidget {
  final AppLang lang;
  final ThemeMode themeMode;
  final ValueChanged<AppLang> onLangChanged;
  final VoidCallback onThemeToggled;

  const InternetGate({
    super.key,
    required this.lang,
    required this.themeMode,
    required this.onLangChanged,
    required this.onThemeToggled,
  });

  @override
  State<InternetGate> createState() => _InternetGateState();
}

class _InternetGateState extends State<InternetGate> {
  bool checking = true;
  bool hasInternet = false;

  @override
  void initState() {
    super.initState();
    checkInternet();
  }

  Future<void> checkInternet() async {
    setState(() => checking = true);
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        if (mounted) {
          setState(() {
            hasInternet = true;
            checking = false;
          });
        }
        return;
      }
    } catch (_) {}
    if (mounted) {
      setState(() {
        hasInternet = false;
        checking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!hasInternet) {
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
                  widget.lang == AppLang.ps
                      ? 'انټرنیټ نشته!'
                      : (widget.lang == AppLang.fa
                          ? 'انترنت وصل نیست!'
                          : 'No Internet Connection!'),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.lang == AppLang.ps
                      ? 'دا اپلیکیشن یوازې په انټرنیټ کار کوي. مهرباني وکړئ خپل انټرنیټ چالان کړئ.'
                      : (widget.lang == AppLang.fa
                          ? 'این اپلیکیشن فقط با انترنت کار میکند. لطفاً انترنت خود را روشن کنید.'
                          : 'This app requires an active internet connection to load live properties.'),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: checkInternet,
                  icon: const Icon(Icons.refresh),
                  label: Text(
                    widget.lang == AppLang.ps
                        ? 'بیا هڅه وکړئ'
                        : (widget.lang == AppLang.fa ? 'تلاش مجدد' : 'Retry'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return AuthGate(
      lang: widget.lang,
      themeMode: widget.themeMode,
      onLangChanged: widget.onLangChanged,
      onThemeToggled: widget.onThemeToggled,
    );
  }
}

class AuthGate extends StatefulWidget {
  final AppLang lang;
  final ThemeMode themeMode;
  final ValueChanged<AppLang> onLangChanged;
  final VoidCallback onThemeToggled;

  const AuthGate({
    super.key,
    required this.lang,
    required this.themeMode,
    required this.onLangChanged,
    required this.onThemeToggled,
  });

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  Map<String, dynamic>? currentUser;
  bool isLoginMode = true;
  bool isLoading = false;

  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  String tr(String ps, String fa, String en) {
    if (widget.lang == AppLang.ps) return ps;
    if (widget.lang == AppLang.fa) return fa;
    return en;
  }

  Future<void> handleAuth() async {
    final phone = phoneCtrl.text.trim();
    final pass = passCtrl.text.trim();
    final name = nameCtrl.text.trim();

    if (phone.isEmpty || pass.isEmpty || (!isLoginMode && name.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr(
            'مهرباني وکړئ ټولې خانې ډکې کړئ',
            'لطفاً تمام خانه‌ها را پر کنید',
            'Please fill all fields',
          )),
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final usersRef = FirebaseFirestore.instance.collection('app_users');

      if (isLoginMode) {
        final doc = await usersRef.doc(phone).get();
        if (!doc.exists) {
          throw tr(
            'دا حساب شتون نلري، لومړی Sign Up وکړئ',
            'این حساب وجود ندارد، اول ثبت نام کنید',
            'Account not found, please Sign Up first',
          );
        }
        final data = doc.data()!;
        if (data['password'] != pass) {
          throw tr(
            'پاسورډ غلط دی!',
            'رمز عبور اشتباه است!',
            'Incorrect password!',
          );
        }
        if (mounted) {
          setState(() {
            currentUser = data;
          });
        }
      } else {
        final existing = await usersRef.doc(phone).get();
        if (existing.exists) {
          throw tr(
            'دا شماره یا ایمیل مخکې ثبت شوی دی',
            'این شماره قبلاً ثبت شده است',
            'This account is already registered',
          );
        }

        // Check if any admin exists yet; if none, the very first user becomes Super Admin!
        final adminsQuery =
            await usersRef.where('isAdmin', isEqualTo: true).limit(1).get();
        final bool makeAdmin = adminsQuery.docs.isEmpty;

        final newUser = {
          'name': name,
          'phone': phone,
          'password': pass,
          'isAdmin': makeAdmin,
          'isSuperAdmin': makeAdmin,
          'createdAt': FieldValue.serverTimestamp(),
        };

        await usersRef.doc(phone).set(newUser);
        if (mounted) {
          setState(() {
            currentUser = newUser;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(e.toString()),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void logout() {
    setState(() {
      currentUser = null;
      passCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser != null) {
      return MainScreen(
        user: currentUser!,
        lang: widget.lang,
        themeMode: widget.themeMode,
        onLangChanged: widget.onLangChanged,
        onThemeToggled: widget.onThemeToggled,
        onLogout: logout,
      );
    }

    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        title: Text(tr('ښاري پراختيا', 'شهری پراختیا', 'Shari Parakhtia')),
        actions: [
          IconButton(
            onPressed: widget.onThemeToggled,
            icon: Icon(
              widget.themeMode == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
              color: gold,
            ),
          ),
          PopupMenuButton<AppLang>(
            initialValue: widget.lang,
            onSelected: widget.onLangChanged,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Icon(Icons.language, color: gold, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    widget.lang == AppLang.ps
                        ? 'پښتو'
                        : (widget.lang == AppLang.fa ? 'دري' : 'EN'),
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
            itemBuilder: (context) => const [
              PopupMenuItem(value: AppLang.ps, child: Text('پښتو')),
              PopupMenuItem(value: AppLang.fa, child: Text('دري')),
              PopupMenuItem(value: AppLang.en, child: Text('English')),
            ],
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                  const SizedBox(height: 12),
                  Text(
                    isLoginMode
                        ? tr('ننوتل (Sign In)', 'ورود (Sign In)', 'Sign In')
                        : tr('نوی حساب (Sign Up)', 'ثبت نام (Sign Up)', 'Sign Up'),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      'د ښاري پراختيا ډیټابیس ته د لاسرسي لپاره ننوځئ',
                      'برای دسترسی به دیتابیس شهری پراختیا وارد شوید',
                      'Access Shari Parakhtia Real Estate Portal',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                  const SizedBox(height: 20),
                  if (!isLoginMode) ...[
                    TextField(
                      controller: nameCtrl,
                      decoration: InputDecoration(
                        labelText: tr('بشپړ نوم', 'نام کامل', 'Full Name'),
                        prefixIcon: const Icon(Icons.person),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: phoneCtrl,
                    decoration: InputDecoration(
                      labelText: tr(
                        'موبایل شماره یا یوزر نوم',
                        'شماره موبایل یا نام کاربری',
                        'Phone Number or Username',
                      ),
                      prefixIcon: const Icon(Icons.phone_android),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: tr('پاسورډ', 'رمز عبور', 'Password'),
                      prefixIcon: const Icon(Icons.lock),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: navy,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: isLoading ? null : handleAuth,
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              isLoginMode
                                  ? tr('ننوتل (Sign In)', 'ورود', 'Sign In')
                                  : tr('حساب جوړول (Sign Up)', 'ثبت نام',
                                      'Sign Up'),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        isLoginMode = !isLoginMode;
                      });
                    },
                    child: Text(
                      isLoginMode
                          ? tr(
                              'حساب نه لرئ؟ نوی حساب جوړ کړئ (Sign Up)',
                              'حساب ندارید؟ ثبت نام کنید (Sign Up)',
                              "Don't have an account? Sign Up",
                            )
                          : tr(
                              'مخکې حساب لرئ؟ ننوځئ (Sign In)',
                              'قبلاً حساب دارید؟ وارد شوید (Sign In)',
                              'Already have an account? Sign In',
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  final Map<String, dynamic> user;
  final AppLang lang;
  final ThemeMode themeMode;
  final ValueChanged<AppLang> onLangChanged;
  final VoidCallback onThemeToggled;
  final VoidCallback onLogout;

  const MainScreen({
    super.key,
    required this.user,
    required this.lang,
    required this.themeMode,
    required this.onLangChanged,
    required this.onThemeToggled,
    required this.onLogout,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tabIndex = 0;
  String selectedCat = 'all';
  String query = '';

  String tr(String ps, String fa, String en) {
    if (widget.lang == AppLang.ps) return ps;
    if (widget.lang == AppLang.fa) return fa;
    return en;
  }

  IconData getCategoryIcon(String catKey) {
    switch (catKey) {
      case 'house':
        return Icons.villa;
      case 'apartment':
        return Icons.apartment;
      case 'commercial':
        return Icons.store_mall_directory;
      case 'land':
        return Icons.landscape;
      case 'construction':
        return Icons.engineering;
      default:
        return Icons.home_work;
    }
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
    final bool isAdmin = widget.user['isAdmin'] == true;

    final List<Widget> pages = [
      buildExplore(isAdmin),
      if (isAdmin) buildSubmitProperty(),
      if (isAdmin) buildAdminPanel(),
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
          label: tr('ثبتول', 'ثبت ملکیت', 'Post'),
        ),
      if (isAdmin)
        NavigationDestination(
          icon: const Icon(Icons.admin_panel_settings_outlined),
          selectedIcon: const Icon(Icons.admin_panel_settings),
          label: tr('اډمین', 'ادمین', 'Admin'),
        ),
      NavigationDestination(
        icon: const Icon(Icons.business_outlined),
        selectedIcon: const Icon(Icons.business),
        label: tr('زموږ په اړه', 'درباره ما', 'About'),
      ),
    ];

    if (tabIndex >= pages.length) {
      tabIndex = 0;
    }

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
                width: 32,
                height: 32,
                fit: BoxFit.cover,
                errorBuilder: (c, e, s) =>
                    const Icon(Icons.apartment, color: gold, size: 28),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                tr('ښاري پراختيا', 'شهری پراختیا', 'Shari Parakhtia'),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: widget.onThemeToggled,
            tooltip: 'Dark / Light Mode',
            icon: Icon(
              widget.themeMode == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
              color: gold,
            ),
          ),
          PopupMenuButton<AppLang>(
            initialValue: widget.lang,
            onSelected: widget.onLangChanged,
            tooltip: 'Language',
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: gold.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: gold),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.language, color: gold, size: 16),
                  const SizedBox(width: 4),
                  Text(
                    widget.lang == AppLang.ps
                        ? 'پښتو'
                        : (widget.lang == AppLang.fa ? 'دري' : 'EN'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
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
          IconButton(
            onPressed: widget.onLogout,
            tooltip: tr('وتل', 'خروج', 'Logout'),
            icon: const Icon(Icons.logout, color: Colors.white70),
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

  Widget buildExplore(bool isAdmin) {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);
    final isDark = Theme.of(context).brightness == Brightness.dark;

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
                'کور، ځمکه، ولایت یا کوډ ولټوئ...',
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
                  selectedColor: isDark ? gold : navy,
                  labelStyle: TextStyle(
                    color: isSel
                        ? (isDark ? navy : Colors.white)
                        : (isDark ? Colors.white : Colors.black87),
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
              if (snapshot.hasError) {
                return Center(
                  child: Text(tr(
                    'د ډیټابیس په لوستلو کې ستونزه راغله',
                    'خطا در دریافت معلومات از دیتابیس',
                    'Error loading properties',
                  )),
                );
              }

              final docs = snapshot.data?.docs ?? [];
              final filteredDocs = docs.where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final cat = (data['catKey'] ?? 'house').toString();
                final title = (data['title'] ?? '').toString().toLowerCase();
                final loc = (data['location'] ?? '').toString().toLowerCase();
                final code = (data['code'] ?? '').toString().toLowerCase();

                final catMatch = selectedCat == 'all' || cat == selectedCat;
                final q = query.toLowerCase();
                final textMatch =
                    title.contains(q) || loc.contains(q) || code.contains(q);
                return catMatch && textMatch;
              }).toList();

              if (filteredDocs.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      tr(
                        'تر اوسه کوم ملکیت نه دی ثبت شوی.',
                        'هنوز هیچ ملکیتی ثبت نشده است.',
                        'No properties registered yet.',
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: filteredDocs.length,
                itemBuilder: (context, index) {
                  final docSnap = filteredDocs[index];
                  final data = docSnap.data() as Map<String, dynamic>;
                  final title = data['title'] ?? '';
                  final price = data['price'] ?? '';
                  final location = data['location'] ?? '';
                  final area = data['area'] ?? '';
                  final rooms = data['rooms'] ?? '';
                  final deal = data['deal'] ?? tr('د خرڅلاو لپاره', 'برای فروش', 'For Sale');
                  final code = data['code'] ?? 'SP-001';
                  final catKey = data['catKey'] ?? 'house';

                  return Card(
                    margin: const EdgeInsets.only(bottom: 14),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => openDetails(data),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            height: 130,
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
                                    getCategoryIcon(catKey),
                                    size: 68,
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
                                      deal,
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
                                      code,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                                if (isAdmin)
                                  Positioned(
                                    bottom: 8,
                                    left: 8,
                                    child: CircleAvatar(
                                      backgroundColor: Colors.red.withValues(alpha: 0.85),
                                      radius: 18,
                                      child: IconButton(
                                        padding: EdgeInsets.zero,
                                        icon: const Icon(Icons.delete,
                                            color: Colors.white, size: 18),
                                        onPressed: () async {
                                          await FirebaseFirestore.instance
                                              .collection('properties')
                                              .doc(docSnap.id)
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        title,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      price,
                                      style: const TextStyle(
                                        fontSize: 15,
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
                                    Expanded(
                                      child: Text(
                                        location,
                                        style: const TextStyle(
                                            color: Colors.grey),
                                      ),
                                    ),
                                  ],
                                ),
                                if (area.isNotEmpty || rooms.isNotEmpty) ...[
                                  const SizedBox(height: 10),
                                  Row(
                                    children: [
                                      if (area.isNotEmpty) ...[
                                        const Icon(Icons.square_foot,
                                            size: 16, color: navy),
                                        const SizedBox(width: 4),
                                        Text(area,
                                            style:
                                                const TextStyle(fontSize: 13)),
                                        const SizedBox(width: 16),
                                      ],
                                      if (rooms.isNotEmpty) ...[
                                        const Icon(Icons.bed,
                                            size: 16, color: navy),
                                        const SizedBox(width: 4),
                                        Text(rooms,
                                            style:
                                                const TextStyle(fontSize: 13)),
                                      ],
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

  void openDetails(Map<String, dynamic> data) {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);
    final title = data['title'] ?? '';
    final price = data['price'] ?? '';
    final location = data['location'] ?? '';
    final area = data['area'] ?? '';
    final rooms = data['rooms'] ?? '';
    final desc = data['desc'] ?? '';
    final code = data['code'] ?? '';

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
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(
                  label: Text(code),
                  backgroundColor: gold.withValues(alpha: 0.25),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              price,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFFB4860B),
              ),
            ),
            const Divider(height: 24),
            ListTile(
              dense: true,
              leading: const Icon(Icons.location_on, color: navy),
              title: Text(location),
            ),
            if (area.isNotEmpty)
              ListTile(
                dense: true,
                leading: const Icon(Icons.square_foot, color: navy),
                title: Text(area),
              ),
            if (rooms.isNotEmpty)
              ListTile(
                dense: true,
                leading: const Icon(Icons.meeting_room, color: navy),
                title: Text(rooms),
              ),
            if (desc.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(desc, style: const TextStyle(fontSize: 14, height: 1.5)),
            ],
            const SizedBox(height: 20),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF25D366),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.chat),
              label: Text(
                tr(
                  'په واټساپ اړیکه ونیسئ',
                  'تماس در واتساپ',
                  'Inquire on WhatsApp',
                ),
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              onPressed: () {
                Navigator.pop(context);
                openWhatsApp(
                  'سلام ښاري پراختيا! زه د دې ملکیت په اړه معلومات غواړم:\nکوډ: $code\nعنوان: $title\nبیه: $price\nموقعیت: $location',
                );
              },
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget buildSubmitProperty() {
    const navy = Color(0xFF0F2942);
    final titleCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final areaCtrl = TextEditingController();
    final roomsCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    String catKey = 'house';
    String dealType = tr('د خرڅلاو لپاره', 'برای فروش', 'For Sale');
    String selectedCurrency = worldCurrencies.first;
    String selectedProvince = afghanProvinces.first;
    String selectedAreaUnit = areaUnits.first;
    bool isSaving = false;

    return StatefulBuilder(
      builder: (context, setFormState) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                tr(
                  'نوی ملکیت ثبتول (یوازې اډمین)',
                  'ثبت ملکیت جدید (فقط ادمین)',
                  'Post New Property (Admin Only)',
                ),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: catKey,
                decoration: InputDecoration(
                  labelText: tr('د ملکیت ډول', 'نوع ملکیت', 'Property Type'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: [
                  DropdownMenuItem(
                      value: 'house',
                      child: Text(tr('کور / حویلي', 'حویلی', 'House'))),
                  DropdownMenuItem(
                      value: 'apartment',
                      child: Text(tr('اپارتمان', 'آپارتمان', 'Apartment'))),
                  DropdownMenuItem(
                      value: 'commercial',
                      child: Text(
                          tr('تجارتي / دوکان', 'تجارتی / دوکان', 'Commercial'))),
                  DropdownMenuItem(
                      value: 'land',
                      child: Text(tr('ځمکه', 'زمین', 'Land / Plot'))),
                  DropdownMenuItem(
                      value: 'construction',
                      child: Text(tr('ساختماني قرارداد', 'قرارداد ساختمانی',
                          'Construction'))),
                ],
                onChanged: (v) => setFormState(() => catKey = v!),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: dealType,
                decoration: InputDecoration(
                  labelText: tr('د معاملې ډول', 'نوع معامله', 'Deal Type'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: [
                  DropdownMenuItem(
                    value: tr('د خرڅلاو لپاره', 'برای فروش', 'For Sale'),
                    child: Text(tr('د خرڅلاو لپاره', 'برای فروش', 'For Sale')),
                  ),
                  DropdownMenuItem(
                    value: tr('د کرایې لپاره', 'برای کرایه', 'For Rent'),
                    child: Text(tr('د کرایې لپاره', 'برای کرایه', 'For Rent')),
                  ),
                  DropdownMenuItem(
                    value: tr('د ګروۍ لپاره', 'برای گروی', 'For Mortgage'),
                    child: Text(tr('د ګروۍ لپاره', 'برای گروی', 'For Mortgage')),
                  ),
                ],
                onChanged: (v) => setFormState(() => dealType = v!),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(
                  labelText:
                      tr('د ملکیت عنوان *', 'عنوان ملکیت *', 'Property Title *'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: tr('بیه *', 'قیمت *', 'Price *'),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      initialValue: selectedCurrency,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: tr('پولي واحد', 'واحد پولی', 'Currency'),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: worldCurrencies
                          .map((c) => DropdownMenuItem(
                                value: c,
                                child: Text(c, overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) =>
                          setFormState(() => selectedCurrency = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedProvince,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: tr('ولایت (۳۴ ولایتونه)', 'ولایت (۳۴ ولایت)',
                      'Province (34 Provinces)'),
                  prefixIcon: const Icon(Icons.location_city),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: afghanProvinces
                    .map((p) => DropdownMenuItem(
                          value: p,
                          child: Text(p, overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
                onChanged: (v) => setFormState(() => selectedProvince = v!),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: addressCtrl,
                decoration: InputDecoration(
                  labelText: tr('دقیقه پته / ناحیه / کوڅه',
                      'آدرس دقیق / ناحیه / کوچه', 'Exact Address / Area'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: areaCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: tr('مساحت', 'مساحت', 'Area Size'),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: DropdownButtonFormField<String>(
                      initialValue: selectedAreaUnit,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: tr('واحد', 'واحد', 'Unit'),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      items: areaUnits
                          .map((u) => DropdownMenuItem(
                                value: u,
                                child: Text(u, overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) =>
                          setFormState(() => selectedAreaUnit = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: roomsCtrl,
                decoration: InputDecoration(
                  labelText: tr('کوټې (مثلاً 4 Rooms)', 'اتاق‌ها', 'Rooms'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: tr('نور معلومات', 'جزئیات بیشتر', 'More Details'),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: navy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.cloud_upload),
                label: Text(
                  tr(
                    'په Firebase کې ثبت کړئ',
                    'ثبت در دیتابیس',
                    'Publish Property',
                  ),
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                onPressed: isSaving
                    ? null
                    : () async {
                        if (titleCtrl.text.trim().isEmpty ||
                            priceCtrl.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(tr(
                                'مهرباني وکړئ عنوان او بیه ولیکئ',
                                'لطفاً عنوان و قیمت را وارد کنید',
                                'Please enter title and price',
                              )),
                            ),
                          );
                          return;
                        }

                        setFormState(() => isSaving = true);

                        final codeNum =
                            100 + (DateTime.now().millisecondsSinceEpoch % 900);
                        final fullPrice =
                            '${priceCtrl.text.trim()} ${selectedCurrency.split(' ').first}';
                        final fullLocation = addressCtrl.text.trim().isEmpty
                            ? selectedProvince
                            : '$selectedProvince - ${addressCtrl.text.trim()}';
                        final fullArea = areaCtrl.text.trim().isEmpty
                            ? ''
                            : '${areaCtrl.text.trim()} $selectedAreaUnit';

                        try {
                          await FirebaseFirestore.instance
                              .collection('properties')
                              .add({
                            'code': 'SP-$codeNum',
                            'title': titleCtrl.text.trim(),
                            'catKey': catKey,
                            'deal': dealType,
                            'price': fullPrice,
                            'location': fullLocation,
                            'area': fullArea,
                            'rooms': roomsCtrl.text.trim(),
                            'desc': descCtrl.text.trim(),
                            'postedBy': widget.user['name'] ?? 'Admin',
                            'createdAt': FieldValue.serverTimestamp(),
                          });

                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.green,
                                content: Text(tr(
                                  'ملکیت په بریالیتوب سره ثبت شو!',
                                  'ملکیت با موفقیت ثبت شد!',
                                  'Property published successfully!',
                                )),
                              ),
                            );
                            setState(() {
                              tabIndex = 0;
                            });
                          }
                        } catch (e) {
                          if (mounted) {
                            setFormState(() => isSaving = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.red,
                                content: Text('Error: $e'),
                              ),
                            );
                          }
                        }
                      },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget buildAdminPanel() {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);
    final newAdminPhoneCtrl = TextEditingController();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(
                      'نوی اډمین اضافه کول',
                      'اضافه کردن ادمین جدید',
                      'Add New Admin',
                    ),
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      'هغه کس چې مخکې یې په اپلیکیشن کې Sign Up کړی وي، دلته یې شماره یا یوزر نوم ولیکئ ترڅو اډمین شي:',
                      'شماره یا نام کاربری شخصی که قبلاً در اپلیکیشن ثبت نام کرده را وارد کنید تا ادمین شود:',
                      'Enter the phone/username of a registered user to promote them to Admin:',
                    ),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: newAdminPhoneCtrl,
                          decoration: InputDecoration(
                            hintText: tr('شماره یا یوزر نوم', 'شماره یا نام کاربری',
                                'Phone or Username'),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(horizontal: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: navy,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                        ),
                        onPressed: () async {
                          final target = newAdminPhoneCtrl.text.trim();
                          if (target.isEmpty) return;

                          final docRef = FirebaseFirestore.instance
                              .collection('app_users')
                              .doc(target);
                          final doc = await docRef.get();
                          if (!doc.exists) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  backgroundColor: Colors.red,
                                  content: Text(tr(
                                    'دا کاروونکی ونه موندل شو! لومړی باید Sign Up وکړي.',
                                    'این کاربر پیدا نشد! اول باید ثبت نام کند.',
                                    'User not found! They must Sign Up first.',
                                  )),
                                ),
                              );
                            }
                            return;
                          }

                          await docRef.update({'isAdmin': true});
                          newAdminPhoneCtrl.clear();
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.green,
                                content: Text(tr(
                                  'نوی اډمین په بریالیتوب سره اضافه شو!',
                                  'ادمین جدید اضافه شد!',
                                  'New Admin added successfully!',
                                )),
                              ),
                            );
                          }
                        },
                        child: Text(tr('اضافه کول', 'افزودن', 'Add')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            tr(
              'د ټولو کاروونکو او اډمینانو لیست',
              'لیست تمام کاربران و ادمین‌ها',
              'All Users & Admins',
            ),
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('app_users')
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final users = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final uData = users[index].data() as Map<String, dynamic>;
                    final uName = uData['name'] ?? '';
                    final uPhone = uData['phone'] ?? '';
                    final uIsAdmin = uData['isAdmin'] == true;
                    final uIsSuper = uData['isSuperAdmin'] == true;

                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: uIsAdmin ? gold : Colors.grey,
                          child: Icon(
                            uIsAdmin
                                ? Icons.admin_panel_settings
                                : Icons.person,
                            color: navy,
                          ),
                        ),
                        title: Text(uName,
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          '$uPhone • ${uIsSuper ? tr("اصلي اډمین", "ادمین اصلی", "Super Admin") : (uIsAdmin ? tr("اډمین", "ادمین", "Admin") : tr("عادي کاروونکی", "کاربر عادی", "User"))}',
                        ),
                        trailing: uIsSuper
                            ? const Icon(Icons.verified, color: Colors.green)
                            : Switch(
                                value: uIsAdmin,
                                activeThumbColor: navy,
                                onChanged: (val) async {
                                  await FirebaseFirestore.instance
                                      .collection('app_users')
                                      .doc(users[index].id)
                                      .update({'isAdmin': val});
                                },
                              ),
                      ),
                    );
                  },
                );
              },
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
      padding: const EdgeInsets.all(18),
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
          const SizedBox(height: 16),
          Card(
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
                  const Divider(),
                  serviceRow(tr(
                    'د کورونو، ځمکو او اپارتمانونو پېر او پلور',
                    'خرید و فروش حویلی، زمین و آپارتمان',
                    'Buying & Selling Houses, Land & Apartments',
                  )),
                  serviceRow(tr(
                    'د تجارتي دوکانونو او مارکیټونو کرایه او ګروي',
                    'کرایه و گروی دوکان‌ها و مارکیت‌های تجارتی',
                    'Commercial & Residential Rentals',
                  )),
                  serviceRow(tr(
                    'د ودانیو انجنیري نقشه او بشپړ جوړول',
                    'نقشه کشی انجنیری و اعمار کامل ساختمان‌ها',
                    'Architectural Engineering & Construction',
                  )),
                  serviceRow(tr(
                    'د شرعي قبالو او اسنادو قانوني څېړنه',
                    'بررسی قانونی قباله‌های شرعی و اسناد',
                    'Legal Title & Deed Verification',
                  )),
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
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            icon: const Icon(Icons.phone_in_talk),
            label: Text(
              tr(
                'مستقیم واټساپ (+93 70 706 5851)',
                'واتساپ مستقیم (+93 70 706 5851)',
                'Direct WhatsApp (+93 70 706 5851)',
              ),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            onPressed: () => openWhatsApp(
              'سلام ښاري پراختيا! زه غواړم له تاسو سره د ملکیت په اړه مشوره وکړم.',
            ),
          ),
        ],
      ),
    );
  }

  Widget serviceRow(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          const Icon(Icons.check_circle, color: Color(0xFFD4AF37), size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}
