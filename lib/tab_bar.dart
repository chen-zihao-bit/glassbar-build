import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/scheduler.dart';

import 'glass.dart';
import 'style.dart';

// ═══════════════════════════════════════════════════════════════
// 原版结构（pp/objs 实证 + 截图量测）
//
//   pp+0x1bf40  SizedBox  w=inf h=inf   ← 左胶囊用 expand 撑满
//   截图实测      左块 327px | 缝 15px | 右块 321px（720px 屏）
//   选中高亮      = 327/4 = 81.75px 一格，三张截图交叉验证
//   Spring1D      _pos @0x24，Ticker @0x1c
//   _down/_move/_up/_cancel/_tick  五方法 → 支持横向拖拽
//
// 弹簧参数：池子里 pp+0x1bfb8/-0.12、0x1bfc0/3.12、0x1bf20/1.2 相邻，
//   但按对数衰减反推 ζ≈0.019 几乎无阻尼，不像是底栏弹簧。
//   → 保留「池子值」与「体验值」两档，用 kSpringSource 切换。
// ═══════════════════════════════════════════════════════════════

/// 弹簧来源开关
enum SpringSource {
  /// 池子里的裸值（归属未确认）
  pool,

  /// 阻尼比 ζ≈0.85 的体验值（视觉上最接近原生手感）
  tuned,
}

const kSpringSource = SpringSource.tuned;

/// 原版 `Spring1D`（cid 1463, size 0x20, 4 个 double @0x8/0x10/0x18/0x20）
///
/// 字段名未从快照取到（方法体缺失），这里按解析解建模：
///   x(t) = target + (start - target) * e^(-ζωn·t) * (cos(ωd·t) + c·sin(ωd·t))
class Spring1D {
  const Spring1D({
    required this.stiffness,
    required this.damping,
    required this.mass,
    this.initialVelocity = 0,
  });

  final double stiffness;
  final double damping;
  final double mass;
  final double initialVelocity;

  double get _wn => math.sqrt(stiffness / mass);
  double get _zeta => damping / (2 * math.sqrt(stiffness * mass));

  /// 采样 t 秒时的位置（0..1 归一化进度）
  double valueAt(double t, double from, double to) {
    final wn = _wn;
    final zeta = _zeta;
    final d = to - from;

    if (zeta < 1.0) {
      // 欠阻尼
      final wd = wn * math.sqrt(1 - zeta * zeta);
      final a = from - to;
      final b = (initialVelocity + zeta * wn * a) / wd;
      return to + math.exp(-zeta * wn * t) * (a * math.cos(wd * t) + b * math.sin(wd * t));
    } else if (zeta > 1.0) {
      // 过阻尼
      final s = math.sqrt(zeta * zeta - 1);
      final r1 = -wn * (zeta - s);
      final r2 = -wn * (zeta + s);
      final a = from - to;
      final c2 = (initialVelocity - r1 * a) / (r2 - r1);
      final c1 = a - c2;
      return to + c1 * math.exp(r1 * t) + c2 * math.exp(r2 * t);
    } else {
      // 临界阻尼
      final a = from - to;
      final b = initialVelocity + wn * a;
      return to + (a + b * t) * math.exp(-wn * t);
    }
  }

  /// 判定是否已停稳
  bool isSettled(double t, double from, double to) {
    final v = valueAt(t, from, to);
    final t0 = math.max(0.0, t - 0.016);
    final v0 = valueAt(t0, from, to);
    return (v - to).abs() < 0.0015 && (v - v0).abs() < 0.0015;
  }

  // ── 两档预设 ──

  /// 池子值反推（ζ≈0.019，几乎无阻尼，仅作对照）
  static const pool = Spring1D(stiffness: 9.73, damping: 0.118, mass: 1);

  /// 体验值 ζ≈0.85 —— 视觉接近原生，无明显过冲
  static const tuned = Spring1D(stiffness: 420, damping: 34.8, mass: 1);
}

Spring1D get _springPreset =>
    kSpringSource == SpringSource.pool ? Spring1D.pool : Spring1D.tuned;

/// 原版 `FloatingTabBar`(cid 2950) + `_FloatingTabBarState`(cid 3342)
class FloatingTabBar extends StatefulWidget {
  const FloatingTabBar({
    super.key,
    required this.tabs,
    required this.index,
    required this.onSelect,
    this.onSearch,
    this.style = LiquidStyle.floatingBar,
    this.searchStyle = LiquidStyle.s_381a01,
    this.dark = 1.0,
  });

  final List<TabItem> tabs;
  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback? onSearch;

  /// 左胶囊样式 —— 原版 LiquidStyle@3819b1
  final LiquidStyle style;

  /// 右搜索块样式 —— 原版 LiquidStyle@381a01（rimColor 为红色系）
  final LiquidStyle searchStyle;

  final double dark;

  @override
  State<FloatingTabBar> createState() => _FloatingTabBarState();
}

class _FloatingTabBarState extends State<FloatingTabBar>
    with SingleTickerProviderStateMixin {
  // 原版字段：late final Spring1D _pos @0x24；late final Ticker _ticker @0x1c
  late final Ticker _ticker;
  late final Spring1D _spring = _springPreset;

  /// _pos 语义：格索引浮点值（0.0..3.0），不是像素
  double _pos = 0;
  double _animFrom = 0;
  double _animTo = 0;
  double _elapsed = 0;

  bool _dragging = false;
  double _dragStartPos = 0;
  double _dragDx = 0;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _pos = widget.index.toDouble();
    _ticker = createTicker(_tick);
  }

  @override
  void didUpdateWidget(covariant FloatingTabBar old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index && !_dragging) {
      _animateTo(widget.index.toDouble());
    }
  }

  void _animateTo(double target) {
    _animFrom = _pos;
    _animTo = target;
    _elapsed = 0;
    _running = true;
    if (!_ticker.isActive) _ticker.start();
  }

  void _tick(Duration d) {
    if (!_running) {
      _ticker.stop();
      return;
    }
    _elapsed = d.inMicroseconds / 1e6;

    final v = _spring.valueAt(_elapsed, _animFrom, _animTo);
    final maxIdx = (widget.tabs.length - 1).toDouble();

    setState(() => _pos = v.clamp(0.0, maxIdx));

    if (_spring.isSettled(_elapsed, _animFrom, _animTo)) {
      setState(() => _pos = _animTo);
      _running = false;
      _ticker.stop();
    }
  }

  // ── 原版四个手势方法 ──

  void _down(PointerDownEvent e) {
    _dragging = true;
    _dragStartPos = _pos;
    _dragDx = 0;
    _running = false;
    if (_ticker.isActive) _ticker.stop();
  }

  void _move(PointerMoveEvent e) {
    if (!_dragging) return;
    _dragDx += e.delta.dx;
    final slot = _slotWidth(context);
    if (slot <= 0) return;
    final maxIdx = (widget.tabs.length - 1).toDouble();
    // 向左拖 → 索引增大
    setState(() =>
        _pos = (_dragStartPos - _dragDx / slot).clamp(0.0, maxIdx));
  }

  void _up(PointerUpEvent e) {
    if (!_dragging) return;
    _dragging = false;
    final target = _pos.round().clamp(0, widget.tabs.length - 1);
    _animateTo(target.toDouble());
    if (target != widget.index) widget.onSelect(target);
  }

  void _cancel(PointerCancelEvent e) {
    _dragging = false;
    _animateTo(widget.index.toDouble());
  }

  double _slotWidth(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final usable = w - BarMetrics.sideMargin * 2 - BarMetrics.gap;
    final left = usable * BarMetrics.leftFlex / BarMetrics.totalFlex;
    return left / widget.tabs.length;
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = BarMetrics.glassHeight;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: BarMetrics.sideMargin),
      child: SizedBox(
        height: h,
        child: Row(
          children: [
            // ── 左胶囊：4 tab（比例 327） ──
            Expanded(
              flex: BarMetrics.leftFlex,
              child: Listener(
                onPointerDown: _down,
                onPointerMove: _move,
                onPointerUp: _up,
                onPointerCancel: _cancel,
                behavior: HitTestBehavior.opaque,
                child: _Capsule(
                  tabs: widget.tabs,
                  pos: _pos,
                  index: widget.index,
                  style: widget.style,
                  dark: widget.dark,
                  onTap: (i) {
                    widget.onSelect(i);
                    _animateTo(i.toDouble());
                  },
                ),
              ),
            ),
            const SizedBox(width: BarMetrics.gap),
            // ── 右搜索块：比例 321（实测较左块窄 6px） ──
            Expanded(
              flex: BarMetrics.rightFlex,
              child: _SearchBlock(
                style: widget.searchStyle,
                dark: widget.dark,
                onTap: widget.onSearch,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 左胶囊：四格等分 + 整格高亮
class _Capsule extends StatelessWidget {
  const _Capsule({
    required this.tabs,
    required this.pos,
    required this.index,
    required this.style,
    required this.dark,
    required this.onTap,
  });

  final List<TabItem> tabs;
  final double pos;
  final int index;
  final LiquidStyle style;
  final double dark;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final r = BarMetrics.glassHeight / 2;

    return OuterShadow(
      radius: r,
      child: LiquidGlass(
        style: style.copyWith(radius: r),
        dark: dark,
        child: LayoutBuilder(
          builder: (context, c) {
            final slot = c.maxWidth / tabs.length;

            return Stack(
              children: [
                // 选中高亮：宽 = 一格 slot，随 _pos 滑动
                Positioned(
                  left: slot * pos,
                  top: BarMetrics.pillVPad,
                  width: slot,
                  height: BarMetrics.pillHeight,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: BarMetrics.pillHPad,
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (var i = 0; i < tabs.length; i++)
                      Expanded(
                        child: _TabButton(
                          item: tabs[i],
                          selected: i == index,
                          onTap: () => onTap(i),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// 原版 `_TabButton`(cid 2676, size 0x18)：图标上、文字下
class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final TabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.white : Colors.white.withValues(alpha: 0.72);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedScale(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            scale: selected ? 1.08 : 1.0,
            child: Text(
              String.fromCharCode(item.icon.codePoint),
              style: TextStyle(
                fontFamily: 'Tabler',
                fontSize: BarMetrics.iconSize,
                color: color,
                height: 1.0,
              ),
            ),
          ),
          const SizedBox(height: BarMetrics.labelGap),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 180),
            style: TextStyle(
              fontFamily: 'MiSans',
              fontSize: BarMetrics.labelSize,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
              color: color,
              height: 1.15,
            ),
            child: Text(item.label),
          ),
        ],
      ),
    );
  }
}

/// 右搜索块（原版 `_SearchOrb` cid 2949 / `_SearchOrbState` cid 3250）
/// 四闭包 = onTapDown / onTapUp / onTapCancel / 动画回调
/// 尺寸：实测 321px 宽 × 153px 高，与左块同高的胶囊，不是圆
class _SearchBlock extends StatefulWidget {
  const _SearchBlock({
    required this.style,
    required this.dark,
    this.onTap,
  });

  final LiquidStyle style;
  final double dark;
  final VoidCallback? onTap;

  @override
  State<_SearchBlock> createState() => _SearchBlockState();
}

class _SearchBlockState extends State<_SearchBlock> {
  bool _pressed = false;

  /// 按压缩放：池子里 0.92 出现 2 次，是最可能的候选值
  static const double _pressedScale = 0.92;

  @override
  Widget build(BuildContext context) {
    final r = BarMetrics.glassHeight / 2;

    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        scale: _pressed ? _pressedScale : 1.0,
        child: OuterShadow(
          radius: r,
          child: LiquidGlass(
            style: widget.style.copyWith(radius: r),
            dark: widget.dark,
            child: Center(
              child: Text(
                String.fromCharCode(0xF002), // Tabler search
                style: TextStyle(
                  fontFamily: 'Tabler',
                  fontSize: BarMetrics.iconSize,
                  color: Colors.white.withValues(alpha: _pressed ? 0.9 : 1.0),
                  height: 1.0,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}