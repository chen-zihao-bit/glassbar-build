// 共用 UI 组件 —— 按原版 ui/widgets/common.dart 的类结构还原
// 原版类：GlassPill / GlassCircleButton / Glass / Toast / StatusFade …
// 金额格式按原版 core/money.dart 的 formatMoneyShort / uiMoneyShort

import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/models.dart';
import 'glass.dart';
import 'style.dart';

// ─────────────────────────────────────────────────────────────
// 颜色板（原版暗色主题，从截图取样 + LiquidStyle tint 推导）
// ─────────────────────────────────────────────────────────────
class Palette {
  static const bg = Color(0xFF08080A);
  static const surface = Color(0xFF131316);
  static const surfaceHi = Color(0xFF1C1C20);
  static const line = Color(0x14FFFFFF);
  static const text = Color(0xFFF2F2F4);
  static const textDim = Color(0x99F2F2F4);
  static const textFaint = Color(0x55F2F2F4);
  static const accent = Color(0xFF14FFFF);
  static const expense = Color(0xFFF07A2B);
  static const income = Color(0xFF16A34A);
}

// ─────────────────────────────────────────────────────────────
// 金额格式化
// ─────────────────────────────────────────────────────────────
String fmtMoney(double v, {bool sign = false, int decimals = 2}) {
  final neg = v < 0;
  final abs = v.abs();
  String s;
  if (abs >= 10000) {
    s = '${(abs / 10000).toStringAsFixed(2)}万';
  } else {
    s = abs.toStringAsFixed(decimals);
  }
  // 千分位
  final parts = s.split('.');
  final buf = StringBuffer();
  final ip = parts[0];
  for (int i = 0; i < ip.length; i++) {
    if (i > 0 && (ip.length - i) % 3 == 0) buf.write(',');
    buf.write(ip[i]);
  }
  if (parts.length > 1) buf.write('.' + parts[1]);
  final prefix = neg ? '-' : (sign ? '+' : '');
  return '$prefix¥$buf';
}

String fmtMoneyShort(double v) {
  if (v.abs() >= 10000) return '${(v / 10000).toStringAsFixed(1)}万';
  return v.toStringAsFixed(v == v.roundToDouble() ? 0 : 2);
}

String fmtDay(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final that = DateTime(d.year, d.month, d.day);
  final diff = today.difference(that).inDays;
  if (diff == 0) return '今天';
  if (diff == 1) return '明天';
  if (diff == -1) return '昨天';
  if (diff < 0) return '${-diff} 天后';
  return '${d.month}月${d.day}日';
}

String weekdayCn(DateTime d) {
  const w = ['一', '二', '三', '四', '五', '六', '日'];
  return '周${w[d.weekday - 1]}';
}

// ─────────────────────────────────────────────────────────────
// 分类图标块
// ─────────────────────────────────────────────────────────────
class CatAvatar extends StatelessWidget {
  const CatAvatar({super.key, required this.catKey, this.size = 40});

  final String catKey;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = catByKey(catKey);
    final color = c?.color ?? Palette.textDim;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      alignment: Alignment.center,
      child: Text(
        String.fromCharCode(c?.iconCp ?? 0xEA95),
        style: TextStyle(
          fontFamily: 'Tabler',
          fontSize: size * 0.5,
          color: color,
          height: 1.0,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 金额文字（Nunito，数字专用字体）
// ─────────────────────────────────────────────────────────────
class MoneyText extends StatelessWidget {
  const MoneyText(
    this.amount, {
    super.key,
    this.size = 16,
    this.color = Palette.text,
    this.weight = FontWeight.w700,
    this.sign = false,
  });

  final double amount;
  final double size;
  final Color color;
  final FontWeight weight;
  final bool sign;

  @override
  Widget build(BuildContext context) {
    return Text(
      fmtMoney(amount, sign: sign),
      style: TextStyle(
        fontFamily: 'Nunito',
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: 1.1,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 玻璃卡片（原版 Glass / GlassPill 的等价物）
// ─────────────────────────────────────────────────────────────
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.radius = 22,
    this.padding = const EdgeInsets.all(16),
    this.style = LiquidStyle.floatingBar,
    this.blur = true,
  });

  final Widget child;
  final double radius;
  final EdgeInsets padding;
  final LiquidStyle style;
  final bool blur;

  @override
  Widget build(BuildContext context) {
    if (!blur) {
      return Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Palette.surfaceHi,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: Palette.line),
        ),
        child: child,
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: LiquidGlass(
        style: style.copyWith(radius: radius),
        dark: 1.0,
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: Palette.surface.withValues(alpha: 0.55),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Palette.line),
          ),
          child: child,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 空状态
// ─────────────────────────────────────────────────────────────
class EmptyHint extends StatelessWidget {
  const EmptyHint({
    super.key,
    required this.iconCp,
    required this.title,
    this.sub,
  });

  final int iconCp;
  final String title;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              String.fromCharCode(iconCp),
              style: const TextStyle(
                fontFamily: 'Tabler',
                fontSize: 40,
                color: Palette.textFaint,
                height: 1.0,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'MiSans',
                fontSize: 14,
                color: Palette.textDim,
                height: 1.5,
              ),
            ),
            if (sub != null) ...[
              const SizedBox(height: 6),
              Text(
                sub!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 12,
                  color: Palette.textFaint,
                  height: 1.5,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}