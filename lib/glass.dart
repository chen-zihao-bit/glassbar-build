// 原版 `_OuterShadowPainter`(cid 1260) / `OuterShadow`(cid 2678) 的等价实现
//
// 参数来源：objs.txt `LiquidStyle@381a01` 的 rimColor
//   off_3c_Obj!Color@388271 = rgba(0.50196, 0.12549, 0.12549, 0.14118)
//   = Color.fromARGB(36, 128, 32, 32)  ← 14% 不透明度的偏红暗色
//
// 这个色在 pp+0x1bf48 紧跟 tab_bar 常量簇，判定为外阴影用色。
// 不用通用黑色投影 —— 原版是带红调的暖阴影。

import 'dart:ui' as ui;

import 'package:flutter/material.dart';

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

  /// 默认取原版 LiquidStyle@381a01 的 rimColor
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

/// 原版 `_OuterShadowPainter extends CustomPainter` (cid 1260, size 0x24)
/// 用 blur maskFilter 画一圈柔边，比 BoxShadow 更贴近原版的 painter 实现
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