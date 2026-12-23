import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

const _green = Color(0xFF12483D);
const _gold = Color(0xFFD5B56C);
const _supportPhone = '967734366490'; // مخفي عن واجهة المستخدم

void main() => runApp(const RafiqQuranApp());

class RafiqQuranApp extends StatefulWidget {
  const RafiqQuranApp({super.key});
  @override
  State<RafiqQuranApp> createState() => _RafiqQuranAppState();
}

class _RafiqQuranAppState extends State<RafiqQuranApp> {
  ThemeMode _themeMode = ThemeMode.light;
  int _tab = 0;

  void _setDark(bool value) => setState(
        () => _themeMode = value ? ThemeMode.dark : ThemeMode.light,
      );

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const HomePage(),
      const SurahListPage(),
      const SupportPage(),
      SettingsPage(isDark: _themeMode == ThemeMode.dark, onDarkChanged: _setDark),
    ];
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'رفيق القرآن الكريم',
      themeMode: _themeMode,
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(
            title: const Row(children: [
              Icon(Icons.menu_book_rounded, color: _gold),
              SizedBox(width: 10),
              Text('رفيق القرآن الكريم', style: TextStyle(fontWeight: FontWeight.bold)),
            ]),
            actions: [
              IconButton(
                tooltip: 'الإعدادات',
                onPressed: () => setState(() => _tab = 3),
                icon: const Icon(Icons.settings_rounded),
              ),
            ],
          ),
          body: IndexedStack(index: _tab, children: pages),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab,
            onDestinationSelected: (index) => setState(() => _tab = index),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'الرئيسية'),
              NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'القرآن'),
              NavigationDestination(icon: Icon(Icons.support_agent_outlined), selectedIcon: Icon(Icons.support_agent), label: 'الدعم'),
              NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'الإعدادات'),
            ],
          ),
        ),
      ),
    );
  }
}

ThemeData _buildTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme = ColorScheme.fromSeed(
    seedColor: _green,
    brightness: brightness,
    primary: dark ? const Color(0xFF8BC7B4) : _green,
    secondary: _gold,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? const Color(0xFF101A17) : const Color(0xFFF6F5EF),
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? const Color(0xFF172923) : _green,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
  );
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(children: [
      Positioned.fill(child: Image.asset('assets/images/quran_background.jpg', fit: BoxFit.cover)),
      Positioned.fill(child: Container(color: (dark ? const Color(0xFF06130F) : const Color(0xFF06271E)).withValues(alpha: .76))),
      ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(22, 28, 22, 26),
            decoration: BoxDecoration(
              color: _green.withValues(alpha: .88),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: _gold, width: 1.4),
            ),
            child: const Column(children: [
              Icon(Icons.auto_stories_rounded, color: _gold, size: 52),
              SizedBox(height: 14),
              Text('القرآن الكريم', style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.bold)),
              SizedBox(height: 8),
              Text('نورٌ وهدى وطمأنينة للقلب', style: TextStyle(color: Color(0xFFF0E4C7), fontSize: 15)),
            ]),
          ),
          const SizedBox(height: 22),
          const Text('القائمة الرئيسية', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          _HomeAction(icon: Icons.menu_book_rounded, title: 'قراءة القرآن الكريم', subtitle: 'تصفح سور القرآن واقرأ آياتها', onTap: () => _goToTab(context, 1)),
          _HomeAction(icon: Icons.support_agent_rounded, title: 'فريق الدعم', subtitle: 'تواصل معنا عبر وسائل التواصل', onTap: () => _goToTab(context, 2)),
          _HomeAction(icon: Icons.settings_rounded, title: 'إعدادات التطبيق', subtitle: 'تخصيص المظهر والوضع الداكن', onTap: () => _goToTab(context, 3)),
          const SizedBox(height: 18),
          const Center(child: Text('تطوير البرنامج: يحيى سقيم', style: TextStyle(color: _gold, fontWeight: FontWeight.w600))),
        ],
      ),
    ]);
  }

  static void _goToTab(BuildContext context, int tab) {
    final state = context.findAncestorStateOfType<_RafiqQuranAppState>();
    state?.setState(() => state._tab = tab);
  }
}

class _HomeAction extends StatelessWidget {
  const _HomeAction({required this.icon, required this.title, required this.subtitle, required this.onTap});
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Card(
        color: const Color(0xFF0B3026).withValues(alpha: .90),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(17), side: const BorderSide(color: _gold, width: .65)),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: CircleAvatar(backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: .12), child: Icon(icon, color: Theme.of(context).colorScheme.primary)),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          subtitle: Text(subtitle, style: const TextStyle(color: Color(0xFFE9DFC7))),
          trailing: const Icon(Icons.chevron_left_rounded, color: _gold),
          onTap: onTap,
        ),
      );
}

class SurahListPage extends StatefulWidget {
  const SurahListPage({super.key});
  @override
  State<SurahListPage> createState() => _SurahListPageState();
}

class _SurahListPageState extends State<SurahListPage> {
  late Future<List<dynamic>> _surahs = _loadSurahs();

  Future<List<dynamic>> _loadSurahs() async {
    final response = await http.get(Uri.parse('https://api.alquran.cloud/v1/surah')).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) throw Exception('تعذر تحميل فهرس السور. تحقق من اتصال الإنترنت.');
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    if (json['code'] != 200 || json['data'] is! List) throw Exception('استجابة غير صالحة من مصدر القرآن.');
    return json['data'] as List<dynamic>;
  }

  Future<void> _refresh() async {
    setState(() => _surahs = _loadSurahs());
    try { await _surahs; } catch (_) {}
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<dynamic>>(
        future: _surahs,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return _ErrorView(message: snapshot.error.toString().replaceFirst('Exception: ', ''), onRetry: _refresh);
          final surahs = snapshot.data ?? [];
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: surahs.length,
              itemBuilder: (context, index) {
                final surah = surahs[index] as Map<String, dynamic>;
                return Card(child: ListTile(
                  leading: CircleAvatar(backgroundColor: _green, foregroundColor: Colors.white, child: Text('${surah['number']}')),
                  title: Text('سورة ${surah['name']}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${surah['englishName']} • ${surah['numberOfAyahs']} آية'),
                  trailing: const Icon(Icons.chevron_left_rounded),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => SurahReaderPage(number: surah['number'] as int, name: surah['name'] as String))),
                ));
              },
            ),
          );
        },
      );
}

class SurahReaderPage extends StatefulWidget {
  const SurahReaderPage({super.key, required this.number, required this.name});
  final int number;
  final String name;
  @override
  State<SurahReaderPage> createState() => _SurahReaderPageState();
}

class _SurahReaderPageState extends State<SurahReaderPage> {
  late Future<List<dynamic>> _verses = _loadVerses();
  Future<List<dynamic>> _loadVerses() async {
    final uri = Uri.parse('https://api.alquran.cloud/v1/surah/${widget.number}/quran-uthmani');
    final response = await http.get(uri).timeout(const Duration(seconds: 25));
    if (response.statusCode != 200) throw Exception('تعذر تحميل السورة. تحقق من الإنترنت ثم أعد المحاولة.');
    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body['code'] != 200) throw Exception('تعذر جلب آيات السورة.');
    return body['data']['ayahs'] as List<dynamic>;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text('سورة ${widget.name}')),
        body: FutureBuilder<List<dynamic>>(
          future: _verses,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
            if (snapshot.hasError) return _ErrorView(message: snapshot.error.toString().replaceFirst('Exception: ', ''), onRetry: () => setState(() => _verses = _loadVerses()));
            final verses = snapshot.data ?? [];
            return ListView(padding: const EdgeInsets.all(20), children: [
              if (widget.number != 1 && widget.number != 9)
                const Padding(padding: EdgeInsets.only(bottom: 22), child: Text('بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ', textAlign: TextAlign.center, style: TextStyle(fontSize: 23, height: 2, fontWeight: FontWeight.w600))),
              ...verses.map((item) {
                final verse = item as Map<String, dynamic>;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Text('${verse['text']} ۞', textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, height: 2.0)),
                );
              }),
            ]);
          },
        ),
      );
}

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  Future<void> _open(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) _message(context, 'تعذر فتح التطبيق. تأكد من تثبيته على هاتفك.');
    } catch (_) {
      if (context.mounted) _message(context, 'حدث خطأ أثناء فتح وسيلة التواصل.');
    }
  }

  void _message(BuildContext context, String message) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  @override
  Widget build(BuildContext context) => Stack(children: [
        Positioned.fill(child: Image.asset('assets/images/quran_background.jpg', fit: BoxFit.cover)),
        Positioned.fill(child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [const Color(0xFF05251C).withValues(alpha: .78), const Color(0xFF03140F).withValues(alpha: .91)],
            ),
          ),
        )),
        ListView(padding: const EdgeInsets.all(22), children: [
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: _green.withValues(alpha: .58), borderRadius: BorderRadius.circular(24), border: Border.all(color: _gold, width: 1.2)),
            child: const Column(children: [
              Icon(Icons.support_agent_rounded, size: 76, color: _gold),
              SizedBox(height: 12),
              Text('فريق الدعم الفني', textAlign: TextAlign.center, style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: Colors.white)),
              SizedBox(height: 8),
              Text('يسعدنا استقبال استفساراتك ومساعدتك', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFF0E4C7))),
            ]),
          ),
          const SizedBox(height: 26),
          _ContactButton(label: 'واتساب', icon: Icons.chat_rounded, color: const Color(0xFF168B55), onTap: () => _open(context, 'https://wa.me/$_supportPhone')),
          _ContactButton(label: 'تليجرام', icon: Icons.send_rounded, color: const Color(0xFF229ED9), onTap: () => _open(context, 'https://t.me/+$_supportPhone')),
          _ContactButton(label: 'اتصال مباشر', icon: Icons.call_rounded, color: _green, onTap: () => _open(context, 'tel:+$_supportPhone')),
          const SizedBox(height: 28),
          const Text('مطور التطبيق', textAlign: TextAlign.center, style: TextStyle(color: Colors.white)),
          const SizedBox(height: 5),
          const Text('يحيى سقيم', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _gold)),
        ]),
      ]);
}

class _ContactButton extends StatelessWidget {
  const _ContactButton({required this.label, required this.icon, required this.color, required this.onTap});
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 13),
        child: SizedBox(height: 54, child: FilledButton.icon(
          onPressed: onTap,
          icon: Icon(icon),
          label: Text('التواصل عبر $label', style: const TextStyle(fontWeight: FontWeight.bold)),
          style: FilledButton.styleFrom(backgroundColor: color, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
        )),
      );
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.isDark, required this.onDarkChanged});
  final bool isDark;
  final ValueChanged<bool> onDarkChanged;
  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(18), children: [
        const Text('الإعدادات', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Card(child: SwitchListTile(
          secondary: const Icon(Icons.dark_mode_rounded),
          title: const Text('الوضع الداكن'),
          subtitle: const Text('تفعيل المظهر الليلي أو النهاري'),
          value: isDark,
          onChanged: onDarkChanged,
        )),
        const Card(child: ListTile(leading: Icon(Icons.info_outline), title: Text('حول التطبيق'), subtitle: Text('رفيق القرآن الكريم'))),
        const Card(child: ListTile(leading: Icon(Icons.person_outline), title: Text('مطور التطبيق'), subtitle: Text('يحيى سقيم'))),
      ]);
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.wifi_off_rounded, size: 48, color: _gold),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('إعادة المحاولة')),
        ]),
      ));
}
