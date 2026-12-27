import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:video_player/video_player.dart';
import 'engineering_calculator.dart';
import 'offline_map_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const ShariParakhtiaApp());
}

enum AppLang { ps, fa, en }

const List<String> _solarMonths = [
  'وری', 'غویی', 'غبرګولی', 'چنګاښ', 'زمری', 'وږی',
  'تله', 'لړم', 'لیندۍ', 'مرغومی', 'سلواغه', 'کب'
];
const List<String> _hijriMonths = [
  'محرم', 'صفر', 'ربیع الاول', 'ربیع الثاني', 'جمادی الاول',
  'جمادی الثاني', 'رجب', 'شعبان', 'رمضان', 'شوال', 'ذوالقعده', 'ذوالحجه'
];

String _formatSolarDate(DateTime date) {
  final gy = date.year;
  final gm = date.month;
  final gd = date.day;
  final gdm = [0, 31, (gy % 4 == 0 && (gy % 100 != 0 || gy % 400 == 0)) ? 29 : 28,
    31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
  var dayNo = 365 * (gy - 1600) +
      ((gy - 1600 + 3) ~/ 4) -
      ((gy - 1600 + 99) ~/ 100) +
      ((gy - 1600 + 399) ~/ 400);
  for (var i = 1; i < gm; i++) {
    dayNo += gdm[i];
  }
  dayNo += gd - 1;
  var jDayNo = dayNo - 79;
  final jNp = jDayNo ~/ 12053;
  jDayNo %= 12053;
  var jy = 979 + 33 * jNp + 4 * (jDayNo ~/ 1461);
  jDayNo %= 1461;
  if (jDayNo >= 366) {
    jy += (jDayNo - 1) ~/ 365;
    jDayNo = (jDayNo - 1) % 365;
  }
  final jm = jDayNo < 186 ? 1 + jDayNo ~/ 31 : 7 + (jDayNo - 186) ~/ 30;
  final jd = 1 + (jDayNo < 186 ? jDayNo % 31 : (jDayNo - 186) % 30);
  return '$jd ${_solarMonths[jm - 1]} $jy';
}

int _islamicToJdn(int year, int month, int day) {
  return day +
      ((29.5 * (month - 1)).ceil()) +
      (year - 1) * 354 +
      ((3 + 11 * year) ~/ 30) +
      1948439;
}

String _formatHijriDate(DateTime date) {
  final jdn = DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/ Duration.millisecondsPerDay + 2440588;
  var year = ((30 * (jdn - 1948439) + 10646) ~/ 10631);
  if (year < 1) year = 1;
  var month = 1;
  while (month < 12 && _islamicToJdn(year, month + 1, 1) <= jdn) {
    month++;
  }
  final day = jdn - _islamicToJdn(year, month, 1) + 1;
  return '$day ${_hijriMonths[month - 1]} $year';
}

String _formatGregorianDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}-${date.month.toString().padLeft(2, '0')}-${date.year}';

String _formatPostDate(dynamic value) {
  DateTime? date;
  if (value is Timestamp) date = value.toDate().toLocal();
  if (value is DateTime) date = value.toLocal();
  if (date == null) return '—';
  final time = '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  return '${_formatGregorianDate(date)}  $time';
}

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

class InternetGate extends StatelessWidget {
  final AppLang lang;
  final Widget child;
  const InternetGate({super.key, required this.lang, required this.child});

  @override
  Widget build(BuildContext context) {
    return child;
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

  bool hasActiveSubscription = false;
  DateTime? subscriptionExpiry;
  int remainingEstimates = 0;
  String activePlanName = '';

  Timer? _clockTimer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    loadSavedLogin();
    _clockTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  Future<void> loadSavedLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final savedPhone = prefs.getString('user_phone');
    final savedExpiryMs = prefs.getInt('sub_expiry_ms');
    final savedRemaining = prefs.getInt('sub_remaining') ?? 0;
    final savedPlan = prefs.getString('sub_plan') ?? '';

    if (savedExpiryMs != null) {
      final expiry = DateTime.fromMillisecondsSinceEpoch(savedExpiryMs);
      if (expiry.isAfter(DateTime.now()) && savedRemaining > 0) {
        if (mounted) {
          setState(() {
            hasActiveSubscription = true;
            subscriptionExpiry = expiry;
            remainingEstimates = savedRemaining;
            activePlanName = savedPlan;
          });
        }
      }
    }

    if (savedPhone != null && savedPhone.isNotEmpty) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(savedPhone)
            .get();
        if (doc.exists && mounted) {
          final data = doc.data()!;
          final String userRole = data['role'] ?? 'user';
          bool subValid = hasActiveSubscription ||
              userRole == 'super_admin' ||
              userRole == 'admin';

          DateTime? firestoreExpiry;
          int firestoreRemaining = remainingEstimates;

          if (data['subscriptionExpiry'] is Timestamp) {
            firestoreExpiry =
                (data['subscriptionExpiry'] as Timestamp).toDate();
            firestoreRemaining = (data['remainingEstimates'] ?? savedRemaining) as int;
            if (firestoreExpiry.isAfter(DateTime.now()) && firestoreRemaining > 0) {
              subValid = true;
              await prefs.setInt('sub_expiry_ms', firestoreExpiry.millisecondsSinceEpoch);
              await prefs.setInt('sub_remaining', firestoreRemaining);
            }
          }

          setState(() {
            currentUserPhone = savedPhone;
            currentUserName = data['name'] ?? savedPhone;
            role = userRole;
            hasActiveSubscription = subValid;
            subscriptionExpiry = firestoreExpiry ?? subscriptionExpiry;
            remainingEstimates = (userRole == 'super_admin' || userRole == 'admin')
                ? 999999
                : firestoreRemaining;
          });
        }
      } catch (_) {
        if (mounted &&
            (savedPhone == '0707065851' || savedPhone == '+93707065851')) {
          setState(() {
            currentUserPhone = savedPhone;
            role = 'super_admin';
            hasActiveSubscription = true;
            remainingEstimates = 999999;
          });
        }
      }
    }
  }

  Future<void> consumeOneEstimate() async {
    if (isAdmin) return;
    if (remainingEstimates <= 0) return;

    final int updated = remainingEstimates - 1;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('sub_remaining', updated);

    if (mounted) {
      setState(() {
        remainingEstimates = updated;
        if (updated <= 0) {
          hasActiveSubscription = false;
        }
      });
    }

    if (currentUserPhone != null) {
      try {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(currentUserPhone)
            .set({'remainingEstimates': updated}, SetOptions(merge: true));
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
        if (userRole == 'super_admin' || userRole == 'admin') {
          hasActiveSubscription = true;
          remainingEstimates = 999999;
        }
      });
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_phone');
    await prefs.remove('sub_expiry_ms');
    await prefs.remove('sub_remaining');
    await prefs.remove('sub_plan');
    if (mounted) {
      setState(() {
        currentUserPhone = null;
        currentUserName = null;
        role = 'guest';
        hasActiveSubscription = false;
        subscriptionExpiry = null;
        remainingEstimates = 0;
        activePlanName = '';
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

  String get _langCode {
    if (widget.lang == AppLang.fa) return 'fa';
    if (widget.lang == AppLang.en) return 'en';
    return 'ps';
  }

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

  void showHesabPaySubscriptionDialog() {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);
    String selectedPlan = 'monthly';
    final txIdCtrl = TextEditingController();

    final Map<String, Map<String, dynamic>> plans = {
      'daily': {
        'title': tr('ورځنی پلان (۲ مکمل برآوردونه)', 'پلان روزانه (۲ برآورد مکمل)', 'Daily Plan (2 Full Estimates)'),
        'price': '2,000 AFN',
        'days': 1,
        'limit': 2,
      },
      'weekly': {
        'title': tr('اونیز پلان (۱۵ مکمل برآوردونه)', 'پلان هفته‌وار (۱۵ برآورد مکمل)', 'Weekly Plan (15 Full Estimates)'),
        'price': '12,000 AFN',
        'days': 7,
        'limit': 15,
      },
      'monthly': {
        'title': tr('میاشتنی پلان (۶۵ مکمل برآوردونه)', 'پلان ماهانه (۶۵ برآورد مکمل)', 'Monthly Plan (65 Full Estimates)'),
        'price': '50,000 AFN',
        'days': 30,
        'limit': 65,
      },
    };

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            18,
            18,
            MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(Icons.verified_user, color: gold, size: 28),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tr(
                          'د حساب پې (HesabPay) ګډون فعالول',
                          'فعال‌سازی اشتراک حساب پی (HesabPay)',
                          'Activate HesabPay Subscription',
                        ),
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: navy.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: gold),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr(
                          'د تادیې شمېره (HesabPay / WhatsApp): 0707065851',
                          'شماره پرداخت (HesabPay / WhatsApp): 0707065851',
                          'HesabPay Merchant / Number: 0707065851',
                        ),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        tr(
                          'لومړی پیسې په حساب پې کې ولېږئ او بیا د راکړې ورکړې کوډ (Transaction ID) دلته ولیکئ.',
                          'ابتدا مبلغ را در حساب پی ارسال کنید و سپس کد تراکنش (Transaction ID) را وارد نمایید.',
                          'Send payment via HesabPay first, then enter your Transaction ID below.',
                        ),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                ...plans.entries.map((entry) {
                  final key = entry.key;
                  final info = entry.value;
                  final isSelected = selectedPlan == key;
                  return Card(
                    color: isSelected ? navy.withValues(alpha: 0.12) : null,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(
                        color: isSelected ? gold : Colors.grey.shade300,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: RadioListTile<String>(
                      value: key,
                      groupValue: selectedPlan,
                      activeColor: navy,
                      title: Text(
                        info['title'],
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      subtitle: Text(
                        info['price'],
                        style: const TextStyle(
                          color: Colors.teal,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      onChanged: (v) => setModalState(() => selectedPlan = v!),
                    ),
                  );
                }),
                const SizedBox(height: 10),
                TextField(
                  controller: txIdCtrl,
                  decoration: InputDecoration(
                    labelText: tr(
                      'د حساب پې د تادیې کوډ (Transaction ID)',
                      'کد تراکنش حساب پی (Transaction ID)',
                      'HesabPay Transaction ID',
                    ),
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.receipt_long),
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: navy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () async {
                    final tx = txIdCtrl.text.trim();
                    if (tx.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            tr(
                              'مهرباني وکړئ د حساب پې کوډ ولیکئ',
                              'لطفا کد تراکنش را وارد کنید',
                              'Please enter the Transaction ID',
                            ),
                          ),
                        ),
                      );
                      return;
                    }

                    final int days = plans[selectedPlan]!['days'] as int;
                    final int limit = plans[selectedPlan]!['limit'] as int;
                    final expiry = DateTime.now().add(Duration(days: days));
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setInt('sub_expiry_ms', expiry.millisecondsSinceEpoch);
                    await prefs.setInt('sub_remaining', limit);
                    await prefs.setString('sub_plan', selectedPlan);

                    try {
                      await FirebaseFirestore.instance.collection('subscriptions').add({
                        'phone': currentUserPhone ?? 'guest',
                        'name': currentUserName ?? 'Guest',
                        'plan': selectedPlan,
                        'amount': plans[selectedPlan]!['price'],
                        'estimateLimit': limit,
                        'transactionId': tx,
                        'expiryDate': Timestamp.fromDate(expiry),
                        'createdAt': FieldValue.serverTimestamp(),
                      });
                      if (currentUserPhone != null) {
                        await FirebaseFirestore.instance
                            .collection('users')
                            .doc(currentUserPhone)
                            .set({
                          'subscriptionPlan': selectedPlan,
                          'subscriptionExpiry': Timestamp.fromDate(expiry),
                          'remainingEstimates': limit,
                          'lastTransactionId': tx,
                        }, SetOptions(merge: true));
                      }
                    } catch (_) {}

                    if (mounted) {
                      setState(() {
                        hasActiveSubscription = true;
                        subscriptionExpiry = expiry;
                        remainingEstimates = limit;
                        activePlanName = selectedPlan;
                      });
                    }
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: Colors.teal,
                          content: Text(
                            tr(
                              'ستاسو ګډون ($limit برآوردونه) فعال شو!',
                              'اشتراک شما ($limit برآورد) فعال شد!',
                              'Subscription ($limit estimates) activated!',
                            ),
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.check_circle, color: gold),
                  label: Text(
                    tr('تایید او فعالول', 'تایید و فعال‌سازی', 'Verify & Activate'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    final planName = plans[selectedPlan]!['title'];
                    final price = plans[selectedPlan]!['price'];
                    openWhatsApp(
                      'سلام ښاري پراختیا شرکت! ما د حساب پې له لارې ($planName - $price) تادیه کړې ده. کوډ: ${txIdCtrl.text.trim()}',
                    );
                  },
                  icon: const Icon(Icons.chat, color: Colors.green),
                  label: Text(
                    tr(
                      'د حساب پې رسید په واټساپ واستوئ',
                      'ارسال رسید حساب پی در واتساپ',
                      'Send HesabPay Receipt on WhatsApp',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bool canEstimate = isAdmin ||
        (hasActiveSubscription &&
            remainingEstimates > 0 &&
            (subscriptionExpiry == null || subscriptionExpiry!.isAfter(DateTime.now())));

    final List<Widget> pages = [
      buildExplore(),
      EngineeringCalculatorScreen(
        lang: _langCode,
        hasSubscription: canEstimate,
        remainingEstimates: isAdmin ? 999999 : remainingEstimates,
        isUnlimited: isAdmin,
        onEstimateConsumed: consumeOneEstimate,
        onRequestSubscribe: showHesabPaySubscriptionDialog,
      ),
      OfflineLandMapScreen(lang: _langCode),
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
      NavigationDestination(
        icon: const Icon(Icons.calculate_outlined),
        selectedIcon: const Icon(Icons.calculate),
        label: tr('محاسبه', 'محاسبه', 'Estimator'),
      ),
      NavigationDestination(
        icon: const Icon(Icons.map_outlined),
        selectedIcon: const Icon(Icons.map),
        label: tr('متراژ نقشه', 'نقشه متراژ', 'Map Area'),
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
        toolbarHeight: 104,
        titleSpacing: 8,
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr(
                      'ښاري پراختيا ساختماني شرکت او رهنمايي معاملات',
                      'شرکت ساختمانی و رهنمای معاملات شهری پراختیا',
                      'Shari Parakhtia Construction & Real Estate',
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${tr('میلادي', 'میلادی', 'Gregorian')}: ${_formatGregorianDate(_now)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 10),
                  ),
                  Text(
                    '${tr('شمسي', 'شمسی', 'Solar Hijri')}: ${_formatSolarDate(_now)}',
                    style: const TextStyle(color: Colors.white70, fontSize: 10),
                  ),
                  Text(
                    '${tr('قمري', 'قمری', 'Hijri')}: ${_formatHijriDate(_now)}*',
                    style: const TextStyle(color: Colors.white70, fontSize: 10),
                  ),
                ],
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
              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      tr(
                        'په آفلاین حالت کې ملکیتونه نه ښکاري. د محاسبې او نقشې برخه کار کوي.',
                        'در حالت آفلاین ملکیت‌ها نمایش داده نمی‌شوند. بخش محاسبه و نقشه فعال است.',
                        'Properties require internet. Estimator and Map tools work offline.',
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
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
                  final List imageUrls = (d['imageUrls'] is List) ? d['imageUrls'] as List : [];
                  final List videoUrls = (d['videoUrls'] is List) ? d['videoUrls'] as List : [];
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
                                if (imageUrls.isNotEmpty)
                                  ClipRRect(
                                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                    child: Image.network(
                                      imageUrls.first.toString(),
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) =>
                                          const Center(child: Icon(Icons.broken_image, size: 60, color: gold)),
                                    ),
                                  )
                                else if (imageBytes != null)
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
                                if ((videoUrl != null && videoUrl.isNotEmpty) || videoUrls.isNotEmpty)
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
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  d['title'] ?? '',
                                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    const Icon(Icons.location_on, size: 16, color: Colors.grey),
                                    const SizedBox(width: 4),
                                    Expanded(child: Text(d['location'] ?? '', style: const TextStyle(color: Colors.grey))),
                                    Text(
                                      d['price'] ?? '',
                                      style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 16),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _formatPostDate(d['createdAt']),
                                  style: const TextStyle(color: Colors.grey, fontSize: 11),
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

  void openPropertyDetails(String docId, Map<String, dynamic> d, Uint8List? imageBytes) {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);
    final List imageUrls = (d['imageUrls'] is List) ? d['imageUrls'] as List : [];
    final String? videoUrl = d['videoUrl'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.78,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (_, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (imageUrls.isNotEmpty)
                SizedBox(
                  height: 220,
                  child: PageView.builder(
                    itemCount: imageUrls.length,
                    itemBuilder: (_, i) => ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.network(imageUrls[i].toString(), fit: BoxFit.cover),
                    ),
                  ),
                )
              else if (imageBytes != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.memory(imageBytes, height: 220, fit: BoxFit.cover),
                ),
              const SizedBox(height: 14),
              Text(d['title'] ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text('${tr('موقعیت', 'موقعیت', 'Location')}: ${d['location'] ?? ''}'),
              Text('${tr('قیمت', 'قیمت', 'Price')}: ${d['price'] ?? ''}',
                  style: const TextStyle(color: gold, fontWeight: FontWeight.bold, fontSize: 17)),
              const SizedBox(height: 10),
              Text(d['description'] ?? ''),
              const SizedBox(height: 18),
              if (videoUrl != null && videoUrl.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () => launchUrl(Uri.parse(videoUrl), mode: LaunchMode.externalApplication),
                  icon: const Icon(Icons.play_circle_outline),
                  label: Text(tr('ویډیو کتل', 'تماشای ویدیو', 'Watch Video')),
                ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: navy,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () => openWhatsApp(
                  'سلام! زه د دې ملکیت په اړه معلومات غواړم: ${d['title']} (${d['location']})',
                ),
                icon: const Icon(Icons.chat, color: gold),
                label: Text(tr('په واټساپ اړیکه ونیسئ', 'تماس در واتساپ', 'Contact on WhatsApp')),
              ),
              if (isAdmin) ...[
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: () async {
                    await FirebaseFirestore.instance.collection('properties').doc(docId).delete();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  icon: const Icon(Icons.delete, color: Colors.red),
                  label: Text(tr('دا ملکیت پاکول', 'حذف ملکیت', 'Delete Property'),
                      style: const TextStyle(color: Colors.red)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget buildSubmitProperty() {
    final titleCtrl = TextEditingController();
    final locationCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String catKey = 'house';
    String deal = tr('د خرڅلاو لپاره', 'برای فروش', 'For Sale');
    File? pickedImage;
    bool uploading = false;

    return StatefulBuilder(
      builder: (context, setLocalState) => SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(tr('نوی ملکیت ثبتول', 'ثبت ملکیت جدید', 'Post New Property'),
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            TextField(
              controller: titleCtrl,
              decoration: InputDecoration(
                labelText: tr('عنوان', 'عنوان', 'Title'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: catKey,
              decoration: InputDecoration(
                labelText: tr('کټګوري', 'دسته‌بندی', 'Category'),
                border: const OutlineInputBorder(),
              ),
              items: [
                DropdownMenuItem(value: 'house', child: Text(tr('کور', 'حویلی', 'House'))),
                DropdownMenuItem(value: 'apartment', child: Text(tr('اپارتمان', 'آپارتمان', 'Apartment'))),
                DropdownMenuItem(value: 'commercial', child: Text(tr('تجارتي', 'تجارتی', 'Commercial'))),
                DropdownMenuItem(value: 'land', child: Text(tr('ځمکه', 'زمین', 'Land'))),
                DropdownMenuItem(value: 'construction', child: Text(tr('ساختماني پروژه', 'پروژه ساختمانی', 'Construction'))),
              ],
              onChanged: (v) => setLocalState(() => catKey = v!),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: locationCtrl,
              decoration: InputDecoration(
                labelText: tr('آدرس / موقعیت', 'آدرس / موقعیت', 'Location'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: priceCtrl,
              decoration: InputDecoration(
                labelText: tr('قیمت', 'قیمت', 'Price'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: tr('تفصیلات', 'توضیحات', 'Description'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final picker = ImagePicker();
                final xfile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
                if (xfile != null) {
                  setLocalState(() => pickedImage = File(xfile.path));
                }
              },
              icon: const Icon(Icons.image),
              label: Text(pickedImage == null
                  ? tr('انځور انتخاب کړئ', 'انتخاب عکس', 'Pick Image')
                  : tr('انځور انتخاب شو', 'عکس انتخاب شد', 'Image Selected')),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F2942),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: uploading
                  ? null
                  : () async {
                      if (titleCtrl.text.trim().isEmpty) return;
                      setLocalState(() => uploading = true);
                      try {
                        String? b64;
                        if (pickedImage != null) {
                          final bytes = await pickedImage!.readAsBytes();
                          b64 = base64Encode(bytes);
                        }
                        await FirebaseFirestore.instance.collection('properties').add({
                          'title': titleCtrl.text.trim(),
                          'catKey': catKey,
                          'deal': deal,
                          'location': locationCtrl.text.trim(),
                          'price': priceCtrl.text.trim(),
                          'description': descCtrl.text.trim(),
                          'imageBase64': b64 ?? '',
                          'createdAt': FieldValue.serverTimestamp(),
                          'postedBy': currentUserPhone ?? 'admin',
                        });
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(tr('ملکیت ثبت شو!', 'ثبت شد!', 'Property Posted!'))),
                          );
                          setState(() => tabIndex = 0);
                        }
                      } catch (e) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                        }
                      } finally {
                        setLocalState(() => uploading = false);
                      }
                    },
              child: uploading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(tr('ثبت کړئ', 'ثبت ملکیت', 'Submit Property')),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSuperAdminPanel() {
    final phoneCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    String newRole = 'admin';

    return StatefulBuilder(
      builder: (context, setLocalState) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(tr('د اډمینانو مدیریت', 'مدیریت ادمین‌ها', 'Manage Admins'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: tr('نوم', 'نام', 'Name'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: tr('د موبایل شمېره', 'شماره موبایل', 'Phone Number'),
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: newRole,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: 'admin', child: Text('Admin')),
                DropdownMenuItem(value: 'super_admin', child: Text('Super Admin')),
                DropdownMenuItem(value: 'user', child: Text('User')),
              ],
              onChanged: (v) => setLocalState(() => newRole = v!),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () async {
                final ph = phoneCtrl.text.trim();
                if (ph.isEmpty) return;
                await FirebaseFirestore.instance.collection('users').doc(ph).set({
                  'name': nameCtrl.text.trim().isEmpty ? ph : nameCtrl.text.trim(),
                  'phone': ph,
                  'role': newRole,
                }, SetOptions(merge: true));
                phoneCtrl.clear();
                nameCtrl.clear();
              },
              child: Text(tr('اډمین اضافه کول', 'افزودن ادمین', 'Save User Role')),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildAccountPage() {
    final phoneCtrl = TextEditingController();
    final nameCtrl = TextEditingController();

    if (currentUserPhone != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 42)),
              const SizedBox(height: 12),
              Text(currentUserName ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(currentUserPhone ?? '', style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 8),
              Chip(label: Text(role.toUpperCase())),
              const SizedBox(height: 12),
              if (isAdmin)
                Chip(
                  avatar: const Icon(Icons.verified, color: Colors.teal, size: 18),
                  label: Text(tr('نامحدود برآوردونه (Admin)', 'برآورد نامحدود (Admin)', 'Unlimited Estimates (Admin)')),
                )
              else if (hasActiveSubscription && remainingEstimates > 0)
                Chip(
                  avatar: const Icon(Icons.verified, color: Colors.teal, size: 18),
                  label: Text(
                    tr(
                      'پاتې برآوردونه: $remainingEstimates',
                      'برآوردهای باقی‌مانده: $remainingEstimates',
                      'Remaining Estimates: $remainingEstimates',
                    ),
                  ),
                )
              else
                ElevatedButton.icon(
                  onPressed: showHesabPaySubscriptionDialog,
                  icon: const Icon(Icons.lock_open),
                  label: Text(
                    tr(
                      'د حساب پې ګډون فعالول',
                      'فعال‌سازی اشتراک حساب پی',
                      'Activate HesabPay Plan',
                    ),
                  ),
                ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: logout,
                icon: const Icon(Icons.logout),
                label: Text(tr('وتل', 'خروج', 'Sign Out')),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('حساب ته ننوتل', 'ورود به حساب', 'Sign In'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(
            controller: nameCtrl,
            decoration: InputDecoration(
              labelText: tr('ستاسو نوم', 'نام شما', 'Your Name'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: tr('د موبایل شمېره', 'شماره موبایل', 'Phone Number'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F2942),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () async {
              final ph = phoneCtrl.text.trim();
              if (ph.isEmpty) return;
              final nm = nameCtrl.text.trim().isEmpty ? ph : nameCtrl.text.trim();
              String userRole = (ph == '0707065851' || ph == '+93707065851') ? 'super_admin' : 'user';
              try {
                final doc = await FirebaseFirestore.instance.collection('users').doc(ph).get();
                if (doc.exists && doc.data()?['role'] != null) {
                  userRole = doc.data()!['role'];
                } else {
                  await FirebaseFirestore.instance.collection('users').doc(ph).set({
                    'name': nm,
                    'phone': ph,
                    'role': userRole,
                  });
                }
              } catch (_) {}
              await saveLogin(ph, nm, userRole);
            },
            child: Text(tr('ننوتل', 'ورود', 'Sign In')),
          ),
        ],
      ),
    );
  }

  Widget buildAbout() {
    const navy = Color(0xFF0F2942);
    const gold = Color(0xFFD4AF37);

    final services = [
      tr('د کورونو، ځمکو او اپارتمانونو پېر او پلور', 'خرید و فروش خانه‌ها، زمین‌ها و آپارتمان‌ها', 'Buying & selling houses, land & apartments'),
      tr('د تجارتي دوکانونو، مارکېټونو او استوګنځایونو کرایه او ګروي', 'کرایه و گروی دکان‌های تجارتی، مارکیت‌ها و منازل', 'Rent & mortgage of shops, markets & residences'),
      tr('د ودانیو انجینري نقشه، ډیزاین او بشپړ ساختماني قراردادونه', 'نقشه انجنیری، دیزاین و قراردادهای کامل ساختمانی', 'Engineering blueprints, design & full construction contracts'),
      tr('د شرعي قبالو، اسنادو او ملکیتونو قانوني ارزونه او ثبت', 'ارزیابی قانونی و ثبت قباله‌های شرعی و اسناد ملکیت', 'Legal verification & registration of deeds and properties'),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: navy,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 76,
                    height: 76,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.apartment, color: gold, size: 64),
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
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                Text(
                  tr('کندهار، افغانستان', 'قندهار، افغانستان', 'Kandahar, Afghanistan'),
                  style: const TextStyle(color: gold, fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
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
                  const Divider(height: 20),
                  ...services.map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.check_circle, color: gold, size: 22),
                          const SizedBox(width: 10),
                          Expanded(child: Text(s, style: const TextStyle(fontSize: 14))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: navy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => setState(() => tabIndex = 1),
                  icon: const Icon(Icons.calculate, color: gold),
                  label: Text(tr('انجینري محاسبه', 'محاسبه انجنیری', 'Estimator')),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: navy,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => setState(() => tabIndex = 2),
                  icon: const Icon(Icons.map, color: gold),
                  label: Text(tr('متراژ نقشه', 'نقشه متراژ', 'Map Area')),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF25D366),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () => openWhatsApp(
              tr(
                'سلام ښاري پراختیا شرکت! زه ستاسو د خدماتو په اړه معلومات غواړم.',
                'سلام شرکت شهری پراختیا! درباره خدمات شما معلومات می‌خواهم.',
                'Hello Shari Parakhtia! I would like info about your services.',
              ),
            ),
            icon: const Icon(Icons.chat),
            label: Text(tr('مستقیم واټساپ اړیکه (0707065851)', 'تماس مستقیم واتساپ', 'Direct WhatsApp Contact')),
          ),
        ],
      ),
    );
  }
}
