import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String appName = 'MISBAHA';
const String appTagline = 'Dhikr counter with daily targets';
const String appDesc = 'Tap to count your dhikr, pick a target of 33, 99 or 100, and keep a day-by-day record on the phone. Works offline, nothing is uploaded.';
const String appDescAr = 'عدّاد أذكار بضغطة، بهدف ٣٣ أو ٩٩ أو ١٠٠، وسجل يوم بيوم على الموبايل. يشتغل بدون إنترنت ومفيش حاجة بتترفع.';
const String developer = 'احمد عصام محمد توفيق حسن';
const Color seed = Color(0xFF35E0B8);

void main() => runApp(const App());

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: seed, useMaterial3: true, brightness: Brightness.dark),
        home: const HomePage(),
      );
}

/// Tiny JSON store on the device. Nothing leaves the phone.
class Store {
  static Future<List<Map<String, dynamic>>> load(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    try {
      return (jsonDecode(raw) as List).map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }

  static Future<void> save(String key, List<Map<String, dynamic>> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(items));
  }

  static Future<String> getStr(String key, [String fallback = '']) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key) ?? fallback;
  }

  static Future<void> setStr(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }
}

void showAbout(BuildContext context) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text(appName),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(appDesc),
            const SizedBox(height: 10),
            Text(appDescAr, textDirection: TextDirection.rtl, style: const TextStyle(height: 1.7)),
            const Divider(height: 26),
            const Text('DEVELOPER', style: TextStyle(fontSize: 11, letterSpacing: 1.4)),
            const SizedBox(height: 4),
            const Text(developer, textDirection: TextDirection.rtl, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('Free, works offline, no account, no ads.', style: TextStyle(fontSize: 12)),
          ],
        ),
      ),
      actions: <Widget>[TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close'))],
    ),
  );
}

Widget panel(String title, Widget child, {String? note}) => Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 10),
            child,
            if (note != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(note, style: const TextStyle(fontSize: 12, color: Colors.white60)),
            ],
          ],
        ),
      ),
    );

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
int count = 0;
int target = 33;
List<Map<String, dynamic>> days = <Map<String, dynamic>>[];
bool ready = false;
static const String storeKey = 'misbaha_days';

@override
void initState() {
  super.initState();
  _load();
}

String get _todayKey {
  final DateTime n = DateTime.now();
  return '${n.year}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
}

Future<void> _load() async {
  final List<Map<String, dynamic>> data = await Store.load(storeKey);
  setState(() {
    days = data;
    ready = true;
    final int i = days.indexWhere((Map<String, dynamic> d) => d['date'] == _todayKey);
    count = i >= 0 ? ((days[i]['count'] as num?)?.toInt() ?? 0) : 0;
  });
}

Future<void> _bump() async {
  setState(() {
    count += 1;
    final int i = days.indexWhere((Map<String, dynamic> d) => d['date'] == _todayKey);
    if (i >= 0) {
      days[i]['count'] = count;
    } else {
      days.add(<String, dynamic>{'date': _todayKey, 'count': count});
    }
  });
  await Store.save(storeKey, days);
}

Future<void> _reset() async {
  setState(() {
    count = 0;
    final int i = days.indexWhere((Map<String, dynamic> d) => d['date'] == _todayKey);
    if (i >= 0) {
      days[i]['count'] = 0;
    }
  });
  await Store.save(storeKey, days);
}

@override
Widget build(BuildContext context) {
  int total = 0;
  for (final Map<String, dynamic> d in days) {
    total += (d['count'] as num?)?.toInt() ?? 0;
  }
  final List<Map<String, dynamic>> recent = days.reversed.take(10).toList();
  return Scaffold(
    appBar: AppBar(
      title: const Text(appName),
      actions: <Widget>[IconButton(onPressed: () => showAbout(context), icon: const Icon(Icons.info_outline))],
    ),
    body: !ready
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(14),
            children: <Widget>[
              Center(
                child: GestureDetector(
                  onTap: _bump,
                  child: Container(
                    width: 230,
                    height: 230,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: <Color>[seed, seed.withOpacity(0.35)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text('$count', style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w700)),
                        Text('of $target today', style: const TextStyle(fontSize: 14, color: Colors.white70)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Center(child: Text('Tap the circle to count', style: TextStyle(fontSize: 12, color: Colors.white54))),
              const SizedBox(height: 16),
              panel('Target', Wrap(
                spacing: 8,
                children: <Widget>[
                  for (final int t in <int>[33, 99, 100, 500])
                    ChoiceChip(
                      label: Text('$t'),
                      selected: target == t,
                      onSelected: (bool v) => setState(() => target = t),
                    ),
                ],
              )),
              Row(
                children: <Widget>[
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: _reset,
                      child: const Text('Reset today'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              panel('This device', Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('All time: $total', style: const TextStyle(fontSize: 15)),
                  Text('Days recorded: ${days.length}', style: const TextStyle(fontSize: 13, color: Colors.white60)),
                ],
              )),
              panel('Recent days', Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (final Map<String, dynamic> d in recent)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: <Widget>[
                          Text('${d['date']}', style: const TextStyle(fontSize: 13)),
                          Text('${(d['count'] as num?)?.toInt() ?? 0}', style: const TextStyle(fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                ],
              ), note: 'Saved on this phone only. No account, no server.'),
            ],
          ),
  );
}
}
