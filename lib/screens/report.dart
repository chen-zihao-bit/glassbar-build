// 报告屏 —— 按原版 ui/screens/report/report_screen.dart 还原
//
// 原版类（快照实证）：
//   ReportScreen extends StatefulWidget (cid 2972)
//   _ReportScreenState (cid 3349)  late final AnimationController _grow
//     _setRange / _toggleMode
//
// 原版文案（pp.txt 实锚）：
//   "报告"  "看报告和建议"  "本月预算还剩 "  "本月已超预算 "
//   "。看看哪个分类花得最多"  "点分类看明细"  "日均支出"  "分类占比"
//   "本月"  "近 30 天"  "本年"
//
// 布局：
//   ├─ 头部：报告 + 区间切换（本月/近30天/本年）
//   ├─ 预算卡（环 + 剩余/超支）
//   ├─ 收支对比卡（支出/收入 双柱）
//   ├─ 分类占比（横向条 + 金额 + 占比）
//   └─ 建议卡（原版「看报告和建议」）
import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../widgets_common.dart';

enum _Range { month, d30, year }

class ReportScreen extends StatefulWidget {
  const ReportScreen({
    super.key,
    required this.txns,
    this.budget = 6000,
    this.onPickCat,
  });

  final List<Txn> txns;
  final double budget;
  final ValueChanged<String>? onPickCat;

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen>
    with SingleTickerProviderStateMixin {
  _Range _range = _Range.month;
  late final AnimationController _grow;

  @override
  void initState() {
    super.initState();
    _grow = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..forward();
  }

  @override
  void dispose() {
    _grow.dispose();
    super.dispose();
  }

  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  List<Txn> get _scoped {
    final now = _dayOnly(DateTime.now());
    switch (_range) {
      case _Range.month:
        return widget.txns
            .where((t) => t.date.year == now.year && t.date.month == now.month)
            .toList();
      case _Range.d30:
        final from = now.subtract(const Duration(days: 30));
        return widget.txns.where((t) => !_dayOnly(t.date).isBefore(from)).toList();
      case _Range.year:
        return widget.txns.where((t) => t.date.year == now.year).toList();
    }
  }

  double get _expense => _scoped
      .where((t) => t.isExpense)
      .fold(0.0, (a, b) => a + b.amount);

  double get _income =>
      _scoped.where((t) => t.isIncome).fold(0.0, (a, b) => a + b.amount);

  int get _days {
    switch (_range) {
      case _Range.month:
        final n = DateTime.now();
        return DateTime(n.year, n.month + 1, 0).day;
      case _Range.d30:
        return 30;
      case _Range.year:
        return 365;
    }
  }

  String get _rangeLabel {
    switch (_range) {
      case _Range.month:
        return '本月';
      case _Range.d30:
        return '近 30 天';
      case _Range.year:
        return '本年';
    }
  }

  @override
  Widget build(BuildContext context) {
    final stats = statsByCat(_scoped);
    final total = _expense;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _buildHeader(),
              const SizedBox(height: 16),
              _buildRangeChips(),
              const SizedBox(height: 18),
              _buildBudgetCard(),
              const SizedBox(height: 18),
              _buildFlowCard(),
              const SizedBox(height: 18),
              _buildCatCard(stats, total),
              const SizedBox(height: 18),
              _buildAdviceCard(stats),
              const SizedBox(height: 140),
            ]),
          ),
        ),
      ],
    );
  }

  // ── 头部 ───────────────────────────────────────────────────
  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '报告',
          style: TextStyle(
            fontFamily: 'MiSans',
            fontSize: 22,
            fontWeight: FontWeight.w600,
            color: Palette.text,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          '看报告和建议 · 日均支出 ${fmtMoney(_expense / math.max(_days, 1))}',
          style: const TextStyle(
            fontFamily: 'MiSans',
            fontSize: 11,
            color: Palette.textFaint,
          ),
        ),
      ],
    );
  }

  Widget _buildRangeChips() {
    const items = <(_Range, String)>[
      (_Range.month, '本月'),
      (_Range.d30, '近 30 天'),
      (_Range.year, '本年'),
    ];
    return Row(
      children: [
        for (final it in items) ...[
          GestureDetector(
            onTap: () => setState(() => _range = it.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: _range == it.$1
                    ? Palette.accent.withValues(alpha: 0.15)
                    : Palette.surfaceHi,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _range == it.$1
                      ? Palette.accent.withValues(alpha: 0.5)
                      : Palette.line,
                ),
              ),
              child: Text(
                it.$2,
                style: TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 12,
                  fontWeight: _range == it.$1
                      ? FontWeight.w600
                      : FontWeight.w400,
                  color: _range == it.$1 ? Palette.accent : Palette.textDim,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ],
    );
  }

  // ── 预算卡 ─────────────────────────────────────────────────
  Widget _buildBudgetCard() {
    final budget = widget.budget;
    final ratio = budget <= 0 ? 0.0 : (_expense / budget).clamp(0.0, 1.5);
    final over = _expense > budget;
    final remain = budget - _expense;

    return GlassCard(
      radius: 26,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
      child: Row(
        children: [
          SizedBox(
            width: 96,
            height: 96,
            child: AnimatedBuilder(
              animation: _grow,
              builder: (_, __) => CustomPaint(
                painter: _RingPainter(
                  progress: ratio.clamp(0.0, 1.0) * _grow.value,
                  color: over ? Palette.expense : Palette.accent,
                  bg: Palette.line,
                  stroke: 9,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${(ratio * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: over ? Palette.expense : Palette.text,
                        ),
                      ),
                      const Text(
                        '预算',
                        style: TextStyle(
                          fontFamily: 'MiSans',
                          fontSize: 9,
                          color: Palette.textFaint,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  over
                      ? '本月已超预算 ${fmtMoney(-remain)}'
                      : '本月预算还剩 ${fmtMoney(remain)}',
                  style: TextStyle(
                    fontFamily: 'MiSans',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: over ? Palette.expense : Palette.text,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _kv('预算', fmtMoney(budget), Palette.textDim),
                    const SizedBox(width: 16),
                    _kv('已花', fmtMoney(_expense),
                        over ? Palette.expense : Palette.textDim),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: ratio.clamp(0.0, 1.0).toDouble(),
                    minHeight: 5,
                    backgroundColor: Palette.line,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      over ? Palette.expense : Palette.accent,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kv(String k, String v, Color c) {
    return Row(
      children: [
        Text(
          k,
          style: const TextStyle(
            fontFamily: 'MiSans',
            fontSize: 10.5,
            color: Palette.textFaint,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          v,
          style: TextStyle(
            fontFamily: 'Nunito',
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: c,
          ),
        ),
      ],
    );
  }

  // ── 收支对比 ───────────────────────────────────────────────
  Widget _buildFlowCard() {
    final e = _expense;
    final i = _income;
    final maxV = math.max(math.max(e, i), 1e-6);
    final net = i - e;

    return GlassCard(
      radius: 26,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '$_rangeLabel 收支',
                style: const TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Palette.text,
                ),
              ),
              const Spacer(),
              Text(
                '结余 ${fmtMoney(net)}',
                style: TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: net >= 0 ? Palette.income : Palette.expense,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 74,
            child: AnimatedBuilder(
              animation: _grow,
              builder: (_, __) => Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: _Bar(
                      label: '支出',
                      value: e,
                      ratio: (e / maxV) * _grow.value,
                      color: Palette.expense,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _Bar(
                      label: '收入',
                      value: i,
                      ratio: (i / maxV) * _grow.value,
                      color: Palette.income,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 分类占比 ───────────────────────────────────────────────
  Widget _buildCatCard(List<CatStat> stats, double total) {
    final top = stats.take(9).toList();
    return GlassCard(
      radius: 26,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '分类占比',
                style: TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Palette.text,
                ),
              ),
              const Spacer(),
              const Text(
                '点分类看明细',
                style: TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 10.5,
                  color: Palette.textFaint,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (top.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: EmptyHint(
                iconCp: 0xEA59,
                title: '这个区间还没有支出',
                sub: '换个区间看看，或者记一笔',
              ),
            )
          else
            AnimatedBuilder(
              animation: _grow,
              builder: (_, __) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < top.length; i++)
                    _CatRow(
                      stat: top[i],
                      total: total,
                      progress: _grow.value,
                      onTap: widget.onPickCat == null
                          ? null
                          : () => widget.onPickCat!(top[i].catKey),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ── 建议卡 ─────────────────────────────────────────────────
  Widget _buildAdviceCard(List<CatStat> stats) {
    String text;
    int cp = 0xEA59;
    if (stats.isEmpty) {
      text = '这个区间还没有支出记录。记几笔之后，这里会给你分类占比和花钱建议。';
    } else {
      final top = stats.first;
      final cat = catByKey(top.catKey);
      final pct = _expense <= 0 ? 0 : top.amount / _expense * 100;
      cp = cat?.iconCp ?? 0xEA59;
      text = '「${cat?.label ?? '其他'}」花得最多，'
          '占了 ${pct.toStringAsFixed(0)}%，共 ${fmtMoney(top.amount)}。'
          '看看哪个分类花得最多，先从这一项收一收。';
    }

    return GlassCard(
      radius: 26,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Palette.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(11),
            ),
            alignment: Alignment.center,
            child: Text(
              String.fromCharCode(cp),
              style: const TextStyle(
                fontFamily: 'Tabler',
                fontSize: 17,
                color: Palette.accent,
                height: 1.0,
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '看报告和建议',
                  style: TextStyle(
                    fontFamily: 'MiSans',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Palette.text,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  text,
                  style: const TextStyle(
                    fontFamily: 'MiSans',
                    fontSize: 11.5,
                    color: Palette.textDim,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 子组件
// ─────────────────────────────────────────────────────────────
class _Bar extends StatelessWidget {
  const _Bar({
    required this.label,
    required this.value,
    required this.ratio,
    required this.color,
  });

  final String label;
  final double value;
  final double ratio;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            fmtMoney(value),
            style: TextStyle(
              fontFamily: 'Nunito',
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Container(
            height: 34,
            alignment: Alignment.centerLeft,
            color: Palette.line,
            child: FractionallySizedBox(
              widthFactor: ratio.clamp(0.02, 1.0).toDouble(),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      color.withValues(alpha: 0.9),
                      color.withValues(alpha: 0.45),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'MiSans',
            fontSize: 10.5,
            color: Palette.textFaint,
          ),
        ),
      ],
    );
  }
}

class _CatRow extends StatelessWidget {
  const _CatRow({
    required this.stat,
    required this.total,
    required this.progress,
    this.onTap,
  });

  final CatStat stat;
  final double total;
  final double progress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cat = catByKey(stat.catKey);
    final pct = total <= 0 ? 0.0 : stat.amount / total;
    final c = cat?.color ?? Palette.textDim;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            CatAvatar(catKey: stat.catKey, size: 30),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        cat?.label ?? '其他',
                        style: const TextStyle(
                          fontFamily: 'MiSans',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Palette.text,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        '${stat.count} 笔',
                        style: const TextStyle(
                          fontFamily: 'MiSans',
                          fontSize: 9.5,
                          color: Palette.textFaint,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${(pct * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: c,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: (pct * progress).clamp(0.0, 1.0).toDouble(),
                      minHeight: 3.5,
                      backgroundColor: Palette.line,
                      valueColor: AlwaysStoppedAnimation<Color>(c),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              width: 74,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  fmtMoney(stat.amount),
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Palette.textDim,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 环形进度
// ─────────────────────────────────────────────────────────────
class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.progress,
    required this.color,
    required this.bg,
    required this.stroke,
  });

  final double progress;
  final Color color;
  final Color bg;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = (math.min(size.width, size.height) - stroke) / 2;

    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = bg;
    canvas.drawCircle(center, r, bgPaint);

    if (progress <= 0) return;

    final rect = Rect.fromCircle(center: center, radius: r);
    final fgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: [
          color.withValues(alpha: 0.45),
          color,
        ],
        transform: const GradientRotation(-math.pi / 2),
      ).createShader(rect);

    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      fgPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _RingPainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.bg != bg ||
      old.stroke != stroke;
}