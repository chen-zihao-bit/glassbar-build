import 'package:flutter/material.dart';
import 'spring.dart';
import 'liquid_glass.dart';

/// FloatingTabBar — 还原自快照 cungen/ui/widgets/tab_bar.dart
/// 结构: LiquidGlass 胶囊 + Spring1D 驱动的滑动高亮 + 搜索悬浮球

class TabItem {
  const TabItem(this.icon, this.label);
  final IconData icon;
  final String label;
}

class FloatingTabBar extends StatefulWidget {
  const FloatingTabBar({super.key, required this.items, required this.index, required this.onTap});
  final List<TabItem> items;
  final int index;
  final ValueChanged<int> onTap;

  @override
  State<FloatingTabBar> createState() => _FloatingTabBarState();
}

class _FloatingTabBarState extends State<FloatingTabBar> with SingleTickerProviderStateMixin {
  late final Spring1D _pos = Spring1D(x: widget.index.toDouble());
  late final Ticker _ticker = createTicker(_onTick);
  TickerFuture? _active;

  void _animateTo(int i) {
    if (_active != null && !_active!.elapsed.isNegative) _ticker.stop();
    _active = _ticker.start();
    _last = Duration.zero;
    _target = i.toDouble();
  }

  Duration _last = Duration.zero;
  double _target = 0;

  void _onTick(Duration elapsed) {
    final dt = _last == Duration.zero ? 1 / 60.0 : (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (_pos.step(dt, _target)) {
      _ticker.stop();
    }
    setState(() {});
  }

  @override
  void didUpdateWidget(covariant FloatingTabBar old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) _animateTo(widget.index);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.items.length;
    return LiquidGlass(
      borderRadius: 32,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < n; i++)
              _TabButton(
                item: widget.items[i],
                selected: i == widget.index,
                progress: (_pos.x - i).abs().clamp(0.0, 1.0),
                onTap: () => widget.onTap(i),
              ),
          ],
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({required this.item, required this.selected, required this.progress, required this.onTap});
  final TabItem item;
  final bool selected;
  final double progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color.lerp(Colors.white70, Colors.white, 1 - progress)!;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: EdgeInsets.symmetric(horizontal: selected ? 18 : 14, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? Colors.white.withOpacity(0.18) : Colors.transparent,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(children: [
          Icon(item.icon, color: color, size: 22),
          if (selected)
            Padding(
              padding: const EdgeInsets.only(left: 8),
              child: Text(item.label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
            ),
        ]),
      ),
    );
  }
}
