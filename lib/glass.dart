import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'style.dart';

// ═══════════════════════════════════════════════════════════════
// 液态玻璃容器 —— 走 Flutter fragment shader 路线
//
// 为什么不用 Kyant0 的 drawBackdrop：
//   那条路依赖 Android RenderEffect + AGSL，需要 SDK 33/34+。
//   本机 Android 10 系统层没有 AGSL 编译器，必然黑屏。
//   存根（原版）走的是 Flutter FragmentProgram，构建期把 shader
//   编成 SPIR-V 打进 APK，运行时由 Impeller/Skia 交给 GPU，
//   与系统版本无关 —— 这才是能在 Android 10 跑的原因。
//
// 渲染方式：
//   BackdropFilter + ui.ImageFilter.shader(shader)
//   背后图层由 Flutter 自动绑定到 shader 的第一个 sampler2D (uTexture)。
// ═══════════════════════════════════════════════════════════════

/// 调试模式：把 shader 输出成红蓝棋盘 + 形状轮廓。
/// true 时只要能看到棋盘，就证明 shader 真的在跑。
const bool kGlassDebug = false;

class LiquidGlass extends StatefulWidget {
  const LiquidGlass({
    super.key,
    required this.style,
    required this.child,
    this.dark = 1.0,
    this.light = const Offset(-0.4, -0.9),
    this.enabled = true,
    this.debug,
  });

  final LiquidStyle style;
  final Widget child;

  /// 0 = 亮色，1 = 暗色（喂 uDark）
  final double dark;

  /// 光照方向（喂 uLight，内部会归一化）
  final Offset light;

  /// false 时直接走兜底填充
  final bool enabled;

  /// 覆盖全局 kGlassDebug
  final bool? debug;

  @override
  State<LiquidGlass> createState() => _LiquidGlassState();
}

class _LiquidGlassState extends State<LiquidGlass> {
  /// FragmentProgram 全局只加载一次
  static ui.FragmentProgram? _program;
  static bool _loadTried = false;
  static String? _loadError;

  ui.FragmentShader? _shader;

  static Future<void> _load() async {
    if (_loadTried) return;
    _loadTried = true;
    try {
      _program = await ui.FragmentProgram.fromAsset(
        'assets/shaders/liquid_glass.frag',
      );
      _loadError = null;
    } catch (e) {
      _program = null;
      _loadError = e.toString();
      debugPrint('[LiquidGlass] shader 加载失败: $_loadError');
    }
  }

  /// 供外部诊断
  static String get diagnostics =>
      'program=${_program != null} tried=$_loadTried error=${_loadError ?? "none"}';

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
    final dbg = widget.debug ?? kGlassDebug;

    if (!widget.enabled || shader == null) {
      // 兜底：同色调半透明填充，绝不留白屏
      return DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(style.radius),
          color: style.tint.withValues(alpha: 0.28),
        ),
        child: widget.child,
      );
    }

    // ── 坐标系 ──
    // FlutterFragCoord() 是物理像素，LayoutBuilder 给的是逻辑像素。
    // 所有尺寸类 uniform 必须乘 dpr，否则 uv 会偏 dpr 倍、纹理整个错位。
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2.0;
    final dpr2 = dpr <= 0 ? 2.0 : dpr;

    // 光照方向归一化
    final lightLen = widget.light.distance;
    final lx = lightLen == 0 ? 0.0 : widget.light.dx / lightLen;
    final ly = lightLen == 0 ? -1.0 : widget.light.dy / lightLen;

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth.isFinite ? constraints.maxWidth : 0.0;
        final h = constraints.maxHeight.isFinite ? constraints.maxHeight : 0.0;
        final wp = w * dpr2;
        final hp = h * dpr2;

        // ══ uniform 赋值顺序 ══
        // sampler2D 不占 float slot，所以 slot 编号只看 float 型 uniform：
        //   0,1   uSize (vec2)
        //   2..5  uRect (vec4)
        //   6     uRadius
        //   7     uDebug
        //   8     uBezel
        //   9     uRefract
        //   10    uMagnify
        //   11    uDisp
        //   12    uSat
        //   13..16 uTint (vec4)
        //   17    uDark
        //   18,19 uLight (vec2)
        //   20    uDpr
        //   21    uRim
        shader
          ..setFloat(0, wp)
          ..setFloat(1, hp)
          ..setFloat(2, 0) // uRect.x
          ..setFloat(3, 0) // uRect.y
          ..setFloat(4, wp) // uRect.z
          ..setFloat(5, hp) // uRect.w
          ..setFloat(6, style.radius * dpr2)
          ..setFloat(7, dbg ? 1.0 : 0.0)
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
          ..setFloat(18, lx)
          ..setFloat(19, ly)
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
///   rgba(0.50196, 0.12549, 0.12549, 0.14118) = ARGB(36,128,32,32)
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