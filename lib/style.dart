import 'dart:ui' as ui;

import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════
// 液态玻璃底栏 · 复刻参数表
// 数据来源：APK 静态解剖 + blutter 快照 + 5 张原版截图逐像素量测
// 基准：720×1600 px 屏 / 密度 2.0 / 1dp = 2px
// ═══════════════════════════════════════════════════════════════

/// 原版 `LiquidStyle`（cid 1467, size 0x48, off 0x8, const 构造）
/// 字段顺序与偏移严格对应：
///   off_8  radius   off_10 blur     off_18 bezel
///   off_20 magnify  off_28 disp     off_30 sat
///   off_38 tint     off_3c rimColor off_40 rim
@immutable
class LiquidStyle {
  final double radius;
  final double blur;
  final double bezel;
  final double magnify;
  final double disp;
  final double sat;
  final Color tint;
  final Color rimColor;
  final double rim;

  const LiquidStyle({
    required this.radius,
    required this.blur,
    required this.bezel,
    required this.magnify,
    required this.disp,
    required this.sat,
    required this.tint,
    required this.rimColor,
    required this.rim,
  });

  LiquidStyle copyWith({
    double? radius,
    double? blur,
    double? bezel,
    double? magnify,
    double? disp,
    double? sat,
    Color? tint,
    Color? rimColor,
    double? rim,
  }) {
    return LiquidStyle(
      radius: radius ?? this.radius,
      blur: blur ?? this.blur,
      bezel: bezel ?? this.bezel,
      magnify: magnify ?? this.magnify,
      disp: disp ?? this.disp,
      sat: sat ?? this.sat,
      tint: tint ?? this.tint,
      rim: rim ?? this.rim,
      rimColor: rimColor ?? this.rimColor,
    );
  }

  // ── 原版 8 个预设（objs.txt 实锚） ──

  /// @381871  r16 blur11 bezel.35 mag1 disp2.5 sat1.2  tint R0.2
  static const s_381871 = LiquidStyle(
    radius: 16, blur: 11, bezel: 0.35, magnify: 1, disp: 2.5, sat: 1.2,
    tint: Color.fromARGB(255, 51, 255, 255),
    rimColor: Color.fromARGB(255, 255, 255, 255), rim: 1,
  );

  /// @3818c1  r14 blur10 bezel.1 mag1 disp10 sat1.4 tint R0.8196
  static const s_3818c1 = LiquidStyle(
    radius: 14, blur: 10, bezel: 0.1, magnify: 1, disp: 10, sat: 1.4,
    tint: Color.fromARGB(255, 209, 255, 255),
    rimColor: Color.fromARGB(255, 255, 255, 255), rim: 0.9,
  );

  /// @381911  r9 blur5.5 bezel.12 mag1.1 disp0 sat1.08 tint R0.0706
  static const s_381911 = LiquidStyle(
    radius: 9, blur: 5.5, bezel: 0.12, magnify: 1.1, disp: 0, sat: 1.08,
    tint: Color.fromARGB(255, 18, 255, 255),
    rimColor: Color.fromARGB(255, 255, 255, 255), rim: 1,
  );

  /// @381961  r26 blur18 bezel.1 mag1 disp9 sat1.25 tint R0.3216
  static const s_381961 = LiquidStyle(
    radius: 26, blur: 18, bezel: 0.1, magnify: 1, disp: 9, sat: 1.25,
    tint: Color.fromARGB(255, 82, 255, 255),
    rimColor: Color.fromARGB(255, 255, 255, 255), rim: 1,
  );

  /// ★ @3819b1 —— 底栏实际预设
  /// 铁证：[pp+0x1bf78] 紧随 [pp+0x1bf68] List<TabItem>(4)
  static const floatingBar = LiquidStyle(
    radius: 14, blur: 9, bezel: 0.2, magnify: 1.24, disp: 0, sat: 1.12,
    tint: Color.fromARGB(255, 15, 255, 255),
    rimColor: Color.fromARGB(255, 20, 255, 255), rim: 1.25,
  );

  /// @381a01  r18 blur13 bezel.15 mag1 disp3 sat1.35
  static const s_381a01 = LiquidStyle(
    radius: 18, blur: 13, bezel: 0.15, magnify: 1, disp: 3, sat: 1.35,
    tint: Color.fromARGB(255, 56, 255, 255),
    rimColor: Color.fromARGB(36, 128, 32, 32), rim: 1,
  );

  /// @381a51  r11 blur7 bezel.08 mag1.2 disp0 sat1.1 tint R0.0392
  static const s_381a51 = LiquidStyle(
    radius: 11, blur: 7, bezel: 0.08, magnify: 1.2, disp: 0, sat: 1.1,
    tint: Color.fromARGB(255, 10, 255, 255),
    rimColor: Color.fromARGB(255, 255, 255, 255), rim: 1,
  );

  /// @381aa1  r11 blur6 bezel.08 mag1 disp4 sat1.1
  static const s_381aa1 = LiquidStyle(
    radius: 11, blur: 6, bezel: 0.08, magnify: 1, disp: 4, sat: 1.1,
    tint: Color.fromARGB(255, 255, 255, 255),
    rimColor: Color.fromARGB(255, 255, 255, 255), rim: 1,
  );

  static const all = <LiquidStyle>[
    s_381871, s_3818c1, s_381911, s_381961,
    floatingBar, s_381a01, s_381a51, s_381aa1,
  ];
}

/// 原版 `TabItem`（cid 1462, size 0x10, off 0x8, const）
/// objs.txt 原文：[pp+0x1bf68] List<TabItem>(4)
///   [@381731, @381721, @381711, @381701]
///   = 概览 / 日历 / 报告 / 钱包
@immutable
class TabItem {
  final IconData icon;   // off 0x8
  final String label;    // off 0xc

  const TabItem({required this.icon, required this.label});
}

const kFloatingTabs = <TabItem>[
  TabItem(icon: IconData(0xEF40, fontFamily: 'Tabler'), label: '概览'),
  TabItem(icon: IconData(0xFD2F, fontFamily: 'Tabler'), label: '日历'),
  TabItem(icon: IconData(0xEA59, fontFamily: 'Tabler'), label: '报告'),
  TabItem(icon: IconData(0xEB75, fontFamily: 'Tabler'), label: '钱包'),
];

/// ─────────────────────────────────────────────────────────────
/// 底栏几何（全部实测，非估算）
///
/// 原版结构（5 张截图交叉验证）：
///   [ 左胶囊 327px ] [缝 8px] [ 右胶囊 327px ]
///   两块同高 153px，全圆角（r = 高/2 ≈ 76.5px）
///   选中高亮 = 左胶囊内的一格 slot，宽 81.75px
///
/// 注意：右块**不是圆**，是与左块同高的胶囊。
/// 早期误判来自圆角弧的视觉错觉 —— 三张截图独立测出 pill 宽 82px
/// 与 327/4 = 81.75 完全吻合，交叉验证成立。
/// ─────────────────────────────────────────────────────────────
class BarMetrics {
  // ═══════ 源码实锚 ═══════

  /// pp+0x1bf60 Double: 52 —— tab 内容行高（非玻璃高）
  static const double contentHeight = 52;

  /// pp+0x1bf20 Double: 1.2 · pp+0x1bfb8 Double: -0.12 · pp+0x1bfc0 Double: 3.12
  /// 三个裸 double 紧邻 tab_bar 常量簇，归属未确认（弹簧候选）
  static const double kRawPool1 = 1.2;
  static const double kRawPool2 = -0.12;
  static const double kRawPool3 = 3.12;

  // ═══════ 截图基准换算 ═══════

  /// 截图 720×1600 px，密度 2.0 → 逻辑宽 360dp
  static const double screenWidthPx = 720;
  static const double screenWidthDp = 360;
  static const double pxToDp = screenWidthDp / screenWidthPx; // 0.5

  // ═══════ 玻璃条（bar_zoom.jpg 逐像素实测） ═══════

  /// 玻璃上缘 y=1447，屏底 y=1600 → 高 153px
  static const double glassHeightPx = 153;
  static const double glassHeight = glassHeightPx * pxToDp; // 76.5

  /// 左边距 x=29px
  static const double sideMarginPx = 29;
  static const double sideMargin = sideMarginPx * pxToDp; // 14.5

  /// 中间缝：x 356..364 暗带 lum 25~30 → 9px
  static const double gapPx = 9;
  static const double gap = gapPx * pxToDp; // 4.5

  /// 左块实测 x 29..355 = 327px
  static const double blockWidthPx = 327;
  static const double blockWidth = blockWidthPx * pxToDp; // 163.5

  /// 右块实测 x 365..690 = 326px（与左块同高，同为胶囊）
  static const double rightBlockWidthPx = 326;

  /// 左右块 flex 比例（实测值）
  static const int leftFlex = 327;
  static const int rightFlex = 326;
  static const int totalFlex = leftFlex + rightFlex;

  /// 全圆角 = 高的一半
  static const double radius = glassHeight / 2; // 38.25

  // ═══════ 选中高亮 pill（三张截图交叉验证 82px） ═══════

  /// 宽 = 一格 slot = 327/4 = 81.75px
  static const double pillWidthPx = blockWidthPx / 4;
  static const double pillWidth = pillWidthPx * pxToDp; // 40.875

  /// 高：y 剖面上界 1456 / 下界 1578 → 122px
  static const double pillHeightPx = 122;
  static const double pillHeight = pillHeightPx * pxToDp; // 61

  /// 垂直内缩 = (153 - 122) / 2
  static const double pillVPadPx = (glassHeightPx - pillHeightPx) / 2;
  static const double pillVPad = pillVPadPx * pxToDp;

  /// 水平内缩：格内左右各留 3dp，避免贴满
  static const double pillHPad = 3;

  // ═══════ 图标与文字 ═══════

  /// 图标实测宽 36..42px → 18..21dp
  static const double iconSize = 21;

  /// 文字实测高 ~14px → 10.5dp
  static const double labelSize = 10.5;

  /// 图标与文字间距
  static const double labelGap = 3;

  // ═══════ 布局节奏 ═══════

  /// tab 中心间距实测 123.7px
  static const double tabSpacing = 123.7 * pxToDp; // 61.85
}
