import 'package:flutter/material.dart';
import 'tab_bar.dart';

void main() => runApp(const GlassBarDemoApp());

class GlassBarDemoApp extends StatelessWidget {
  const GlassBarDemoApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData.dark(useMaterial3: true),
    home: const DemoPage(),
  );
}

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});
  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  int _tab = 0;
  // Tabler codepoints from snapshot: 概览0xEF40 日历0xFD2F 报告0xEA59 钱包0xEB75
  static const _items = [
    TabItem(0xEF40, '概览'),
    TabItem(0xFD2F, '日历'),
    TabItem(0xEA59, '报告'),
    TabItem(0xEB75, '钱包'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF1B2C4F), Color(0xFF0E1A33), Color(0xFF3A1C4E)]),
        ),
        child: SafeArea(
          child: Stack(children: [
            Center(child: Text(_items[_tab].label,
              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w200, color: Colors.white70))),
            Positioned(left: 0, right: 0, bottom: 18,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: FloatingTabBar(items: _items, index: _tab,
                  onSelect: (i) => setState(() => _tab = i)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}
