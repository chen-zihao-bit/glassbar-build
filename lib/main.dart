import 'package:flutter/material.dart';
import 'tab_bar.dart';

void main() => runApp(const GlassBarDemoApp());

class GlassBarDemoApp extends StatelessWidget {
  const GlassBarDemoApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      home: const DemoPage(),
    );
  }
}

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});
  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  int _tab = 0;

  static const _items = [
    TabItem(Icons.home_rounded, '主页'),
    TabItem(Icons.calendar_month_rounded, '日历'),
    TabItem(Icons.pie_chart_rounded, '报表'),
    TabItem(Icons.settings_rounded, '设置'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(children: [
        // 彩色渐变背景 — 玻璃折射需要背后有内容才出效果
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Color(0xFF1B2C4F), Color(0xFF0E1A33), Color(0xFF3A1C4E)],
            ),
          ),
        ),
        Center(
          child: Text(
            _items[_tab].label,
            style: const TextStyle(fontSize: 42, fontWeight: FontWeight.w200, color: Colors.white70),
          ),
        ),
        // 液态玻璃悬浮底栏
        Positioned(
          left: 0, right: 0, bottom: 28,
          child: Center(child: FloatingTabBar(items: _items, index: _tab, onTap: (i) => setState(() => _tab = i))),
        ),
      ]),
    );
  }
}
