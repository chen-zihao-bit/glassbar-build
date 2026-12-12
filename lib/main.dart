import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'style.dart';
import 'tab_bar.dart';

void main() {
  runApp(const GlassBarCloneApp());
}

class GlassBarCloneApp extends StatelessWidget {
  const GlassBarCloneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GlassBar Clone',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        fontFamily: 'MiSans',
        scaffoldBackgroundColor: const Color(0xFF0B0B0E),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;
  bool _shaderOk = true;

  static const _titles = ['概览', '日历', '报告', '钱包'];

  @override
  void initState() {
    super.initState();
    // 探测 runtime shader 可用性（Impeller 才支持 FragmentProgram + ImageFilter.shader）
    ui.FragmentProgram.fromAsset('assets/shaders/liquid_glass.frag').then((_) {
      // 成功
    }).catchError((Object e) {
      if (mounted) setState(() => _shaderOk = false);
      return null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          // 背景：与原版一样的暗色 + 彩色光斑（给玻璃提供折射内容）
          const Positioned.fill(child: _BackdropArt()),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _titles[_index],
                    style: const TextStyle(
                      fontFamily: 'MiSans',
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _shaderOk ? '液态玻璃 shader 已加载' : 'shader 不可用，已回退伪玻璃',
                    style: TextStyle(
                      fontFamily: 'MiSans',
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: ListView.separated(
                      padding: EdgeInsets.only(
                        bottom: media.padding.bottom + BarMetrics.glassHeight + 40,
                      ),
                      itemCount: 12,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (_, i) => _DemoCard(index: i),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(bottom: media.padding.bottom + 12),
        child: FloatingTabBar(
          tabs: kFloatingTabs,
          index: _index,
          dark: 1.0,
          onSelect: (i) => setState(() => _index = i),
          onSearch: () => HapticFeedback.lightImpact(),
        ),
      ),
    );
  }
}

class _DemoCard extends StatelessWidget {
  const _DemoCard({required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 84,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.07)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.receipt_long_rounded,
                color: Colors.white70, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              '条目 ${index + 1}',
              style: const TextStyle(
                fontFamily: 'MiSans',
                fontSize: 15,
                color: Colors.white,
              ),
            ),
          ),
          Text(
            '-¥ ${(index + 1) * 12}.00',
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}

/// 背景光斑：给玻璃折射提供真实内容（原版同款做法）
class _BackdropArt extends StatelessWidget {
  const _BackdropArt();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A0A0C), Color(0xFF101418), Color(0xFF0B0D12)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: -60,
            bottom: 90,
            child: _Blob(color: const Color(0xFF1D5FFF), size: 260),
          ),
          Positioned(
            right: -40,
            bottom: 190,
            child: _Blob(color: const Color(0xFF00E5D0), size: 200),
          ),
          Positioned(
            left: 90,
            bottom: -40,
            child: _Blob(color: const Color(0xFF7B2CFF), size: 230),
          ),
          Positioned(
            right: 60,
            bottom: 40,
            child: _Blob(color: const Color(0xFFFF3D71), size: 150),
          ),
        ],
      ),
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.color, required this.size});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: 0.70), color.withValues(alpha: 0.0)],
            stops: const [0.0, 1.0],
          ),
        ),
      ),
    );
  }
}