import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'dart:ui' as ui;

// Spring1D - snapshot spring.dart (semi-implicit euler, k=420 c=26 m=1)
class Spring1D {
  Spring1D({required this.x, this.stiffness = 420, this.damping = 26, this.mass = 1});
  double x, v = 0;
  final double stiffness, damping, mass;
  bool step(double dt, double target) {
    const maxDt = 1/120.0;
    var rem = dt;
    while (rem > 0) {
      final h = math.min(maxDt, rem);
      final f = -stiffness * (x - target) - damping * v;
      v += f / mass * h;
      x += v * h;
      rem -= h;
    }
    return (x - target).abs() < 0.4 && v.abs() < 6.0;
  }
}

class TabItem {
  const TabItem(this.codepoint, this.label);
  final int codepoint;
  final String label;
}

// Tabler icon font - loaded in pubspec
class TablerIcon extends StatelessWidget {
  const TablerIcon(this.codepoint, {super.key, this.size = 22, this.color});
  final int codepoint;
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Text(
    String.fromCharCode(codepoint),
    style: TextStyle(fontFamily: 'Tabler', fontSize: size, color: color,
      fontFeatures: const [FontFeature.characteristic(0)]),
  );
}

const _kGlassBlue = Color(0x2EFFFFFF);

class LiquidStyle {
  const LiquidStyle({this.radius = 14, this.blur = 9, this.bezel = 0.2,
    this.magnify = 1.24, this.disp = 0, this.sat = 1.12,
    this.tint = const Color(0x2EFFFFFF), this.rimColor = const Color(0x55FFFFFF)});
  final double radius, blur, bezel, magnify, disp, sat;
  final Color tint, rimColor;
}

class LiquidGlass extends StatelessWidget {
  const LiquidGlass({super.key, required this.child, this.borderRadius = 28, this.style = const LiquidStyle()});
  final Widget child;
  final double borderRadius;
  final LiquidStyle style;
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(style.radius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: style.blur, sigmaY: style.blur),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight,
              colors: [Colors.white.withOpacity(0.20), Colors.white.withOpacity(0.06), Colors.white.withOpacity(0.14)],
            ),
            border: Border.all(color: style.rimColor, width: 1),
          ),
          child: child,
        ),
      ),
    );
  }
}

// _SearchOrb - the floating search circle button above the bar
class SearchOrb extends StatefulWidget {
  const SearchOrb({super.key, this.onTap});
  final VoidCallback? onTap;
  @override
  State<SearchOrb> createState() => _SearchOrbState();
}

class _SearchOrbState extends State<SearchOrb> {
  bool _down = false;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) { setState(() => _down = false); widget.onTap?.call(); },
      onTapCancel: () => setState(() => _down = false),
      child: AnimatedScale(
        scale: _down ? 0.88 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: LiquidGlass(
          borderRadius: 26,
          style: const LiquidStyle(radius: 26, blur: 12),
          child: SizedBox(
            width: 52, height: 52,
            child: Center(child: TablerIcon(0xEA59, size: 24, color: Colors.white)),
          ),
        ),
      ),
    );
  }
}

// FloatingTabBar - 4 items + drag + spring highlight + search orb above
class FloatingTabBar extends StatefulWidget {
  const FloatingTabBar({super.key, required this.items, required this.index, required this.onSelect, this.onSearch});
  final List<TabItem> items;
  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback? onSearch;
  @override
  State<FloatingTabBar> createState() => _FloatingTabBarState();
}

class _FloatingTabBarState extends State<FloatingTabBar> with SingleTickerProviderStateMixin {
  late final Spring1D _pos = Spring1D(x: widget.index.toDouble());
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  double _dragX = 0;
  bool _dragging = false;

  void _start() { _ticker.stop(); _last = Duration.zero; _ticker.start(); }
  void _tick(Duration e) {
    final dt = _last == Duration.zero ? 1/60.0 : (e - _last).inMicroseconds / 1e6;
    _last = e;
    if (_pos.step(dt, _dragging ? _pos.x : widget.index.toDouble())) _ticker.stop();
    setState(() {});
  }
  void _down(PointerDownEvent e) { _dragging = true; _dragX = e.localPosition.dx; }
  void _move(PointerMoveEvent e) {
    if (!_dragging) return;
    _dragX = e.localPosition.dx;
    setState(() {});
  }
  void _up(PointerUpEvent e) {
    _dragging = false;
    final per = _barWidth() / widget.items.length;
    final i = (_dragX / per).floor().clamp(0, widget.items.length - 1);
    widget.onSelect(i);
    _start();
  }
  void _cancel(PointerCancelEvent e) { _dragging = false; _start(); }
  double _barWidth() => MediaQuery.of(context).size.width - 48;

  @override
  void didUpdateWidget(covariant FloatingTabBar old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) _start();
  }
  @override
  void dispose() { _ticker.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final n = widget.items.length;
    final barW = _barWidth();
    return Column(mainAxisSize: MainAxisSize.min, children: [
      // search orb floats above-right
      Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.only(right: 10, bottom: 10),
          child: SearchOrb(onTap: widget.onSearch),
        ),
      ),
      LiquidGlass(
        borderRadius: 28,
        style: const LiquidStyle(radius: 14, blur: 9, bezel: 0.2, magnify: 1.24, sat: 1.12),
        child: SizedBox(
          width: barW, height: 52,
          child: Listener(
            onPointerDown: _down, onPointerMove: _move, onPointerUp: _up, onPointerCancel: _cancel,
            child: Stack(children: [
              // spring highlight pill
              AnimatedPositioned(
                duration: _dragging ? Duration.zero : const Duration(milliseconds: 60),
                left: (_pos.x * (barW / n)) + 4,
                top: 4,
                child: Container(
                  width: barW / n - 8, height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.20),
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              Row(children: [
                for (var i = 0; i < n; i++)
                  Expanded(child: Center(child: TablerIcon(
                    widget.items[i].codepoint,
                    size: 22,
                    color: i == widget.index ? Colors.white : Colors.white60,
                  ))),
              ]),
            ]),
          ),
        ),
      ),
    ]);
  }
}
