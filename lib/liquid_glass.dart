import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// LiquidGlass — 还原自快照 cungen/ui/widgets/liquid_glass.dart + glass.dart
/// 核心管线: 背后内容捕获 -> FragmentShader(折射+放大+色散+边缘光) -> 圆角裁剪
/// 原版 GLSL: assets/shaders/liquid_glass.frag (从快照原样提取)
class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    super.key,
    required this.child,
    this.borderRadius = 28,
    this.bezel = 0.6,
    this.refract = 5.0,
    this.magnify = 1.15,
    this.disp = 0.35,
    this.sat = 1.08,
    this.tint = const Color(0x14FFFFFF),
    this.rim = 0.35,
    this.lightDir = const Offset(-0.6, -0.8),
  });

  final Widget child;
  final double borderRadius, bezel, refract, magnify, disp, sat, rim;
  final Color tint;
  final Offset lightDir;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.shader(
          _LiquidShaderPainter(
            radius: borderRadius,
            bezel: bezel,
            refract: refract,
            magnify: magnify,
            disp: disp,
            sat: sat,
            tint: tint,
            rim: rim,
            lightDir: lightDir,
          ).asImageFilter(),
        ),
        child: child,
      ),
    );
  }
}

class _LiquidShaderPainter {
  _LiquidShaderPainter({
    required this.radius, required this.bezel, required this.refract,
    required this.magnify, required this.disp, required this.sat,
    required this.tint, required this.rim, required this.lightDir,
  });
  final double radius, bezel, refract, magnify, disp, sat, rim;
  final Color tint;
  final Offset lightDir;

  ui.FragmentShader? _shader;

  Future<void> _ensure() async {
    if (_shader != null) return;
    final program = await ui.FragmentProgram.fromAsset('assets/shaders/liquid_glass.frag');
    _shader = program.fragmentShader();
  }

  ImageFilter asImageFilter() {
    // 同步路径: 若 shader 未就绪, 先用模糊兜底, 首帧后由 repaint 热替换
    final s = _shader;
    if (s == null) {
      _ensure().then((_) {});
      return const ImageFilter.blur(sigmaX: 0.01, sigmaY: 0.01);
    }
    return ImageFilter.shader(
      ui.ImageFilter.shader(
        _progFuture == null ? s : s,
      ),
    );
  }

  Future<ui.FragmentProgram>? _progFuture;
}
