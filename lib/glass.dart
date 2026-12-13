import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'style.dart';

// ═══════════════════════════════════════════════════════════════
// 原版渲染管线（快照实证）
//   LiquidGlassLayer  extends ContainerLayer
//   RenderLiquidBackdrop extends RenderProxyBox
//   LiquidBackdrop    extends SingleChildRenderObjectWidget
//   LiquidGlass       extends StatelessWidget
//   OuterShadow       extends StatelessWidget
//   _OuterShadowPainter extends CustomPainter
// ═══════════════════════════════════════════════════════════════

/// 玻璃层。
///
/// 原版是自定义 `ContainerLayer` + `RenderProxyBox` 捕获背后图层，
/// 再用 FragmentShader 处理。Flutter 官方等价能力：
/// `ui.ImageFilter.shader()` —— Impeller 下即 runtime-effect backdrop filter，
/// 背后纹理自动绑定到 shader 的第一个 sampler2D。
class LiquidGlass extends StatefulWidget {
  const LiquidGlass({
    super.key,
    required this.style,
    required this.child,
    this.dark = 0.0,
    this.light = const Offset(-0.4, -0.9),
    this.enabled = true,
  });

  final LiquidStyle style;
  final Widget child;

  /// 0 = 亮色，1 = 暗色（喂 uDark）
  final double dark;

  /// 光照方向（喂 uLight，需归一化）
  final Offset light;

  /// false 时退回纯色兜底
  final bool enabled;

  @override
  State<LiquidGlass> createState() => _LiquidGlassState();
}

class _LiquidGlassState extends State<LiquidGlass> {
  static ui.FragmentProgram? _program;
  static bool _loadTried = false;

  ui.FragmentShader? _shader;

  static Future<void> _load() async {
    if (_loadTried) return;
    _loadTried = true;
    try {
      _program = await ui.FragmentProgram.fromAsset(
        'assets/shaders/liquid_glass.frag',
      );
    } catch (_) {
      _program = null; // 静默降级
    }
  }

  @override
  void initState() {
    super.initState();
    _load().then((_) {
      if (!mounted) return;
      final p = _program;
      if (p != null) {
        setState(() => _shader = p.fragmentShader());
      }
    });
  }

  @override
  void dispose() {
    _shader?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final shader = _shader;
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;

    if (!widget.enabled || shader == null) {
      // 兜底：同色调半透明填充，绝不白屏
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(style.radius),
          color: style.tint.withValues(alpha: 0.35),
        ),
        child: widget.child,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth.isFinite ? constraints.maxWidth : 0.0;
        final h = constraints.maxHeight.isFinite ? constraints.maxHeight : 0.0;

        // ── 坐标系注意 ──
        // FlutterFragCoord() 返回的是**物理像素**，而 LayoutBuilder 给的是
        // 逻辑像素。所以所有尺寸类 uniform 都必须乘 dpr，否则 uv 会偏 2 倍，
        // 玻璃纹理整个错位。（这个坑踩过一次，记在这。）
        final dpr2 = dpr <= 0 ? 2.0 : dpr;
        final wp = w * dpr2;
        final hp = h * dpr2;

        // uniform 顺序必须与 frag 声明严格一致：
        //  0,1 uSize | 2..5 uRect | 6 uRadius | 7 uDebug | 8 uBezel
        //  9 uRefract | 10 uMagnify | 11 uDisp | 12 uSat
        //  13..16 uTint | 17 uDark | 18,19 uLight | 20 uDpr | 21 uRim
        shader
          ..setFloat(0, wp)
          ..setFloat(1, hp)
          ..setFloat(2, 0)
          ..setFloat(3, 0)
          ..setFloat(4, wp)
          ..setFloat(5, hp)
          ..setFloat(6, style.radius * dpr2)
          ..setFloat(7, 0)
          ..setFloat(8, style.bezel * 24 * dpr2)
          ..setFloat(9, 12 * dpr2)
          ..setFloat(10, style.magnify)
          ..setFloat(11, style.disp)
          ..setFloat(12, style.sat)
          ..setFloat(13, style.tint.r / 255)
          ..setFloat(14, style.tint.g / 255)
          ..setFloat(15, style.tint.b / 255)
          ..setFloat(16, style.tint.a / 255)
          ..setFloat(17, widget.dark)
          ..setFloat(18, widget.light.dx)
          ..setFloat(19, widget.light.dy)
          ..setFloat(20, dpr2)
          ..setFloat(21, style.rim);

        return ClipRRect(
          borderRadius: BorderRadius.circular(style.radius),
          child: BackdropFilter(
            filter: ui.ImageFilter.shader(shader),
            child: widget.child,
          ),
        );
      },
    );
  }
}

/// 原版 `OuterShadow`(cid 2678) / `_OuterShadowPainter`(cid 1260)
///
/// 默认色取 `LiquidStyle@381a01` 的 rimColor：
///   rgba(0.50196, 0.12549, 0.12549, 0.14118)
///   = ARGB(36, 128, 32, 32) —— 14% 不透明的偏红暗色
class OuterShadow extends StatelessWidget {
  const OuterShadow({
    super.key,
    required this.radius,
    required this.child,
    this.blur = 18,
    this.offset = const Offset(0, 8),
    this.color = const Color.fromARGB(36, 128, 32, 32),
    this.spread = 0,
  });

  final double radius;
  final Widget child;
  final double blur;
  final Offset offset;
  final Color color;
  final double spread;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _OuterShadowPainter(
        radius: radius,
        blur: blur,
        offset: offset,
        color: color,
        spread: spread,
      ),
      child: child,
    );
  }
}

class _OuterShadowPainter extends CustomPainter {
  _OuterShadowPainter({
    required this.radius,
    required this.blur,
    required this.offset,
    required this.color,
    required this.spread,
  });

  final double radius;
  final double blur;
  final Offset offset;
  final Color color;
  final double spread;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      offset.dx - spread,
      offset.dy - spread,
      size.width + spread * 2,
      size.height + spread * 2,
    );
    final paint = Paint()
      ..color = color
      ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, blur / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius + spread)),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _OuterShadowPainter old) =>
      old.radius != radius ||
      old.blur != blur ||
      old.offset != offset ||
      old.color != color ||
      old.spread != spread;
}