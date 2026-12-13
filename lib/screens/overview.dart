// 概览屏 —— 按原版 ui/screens/overview/overview_screen.dart 还原
//
// 原版类结构（快照实证）：
//   _RulerPainter extends CustomPainter  (cid 1268)  static Map<String,TextPainter> _cache @0x868
//   _Fan extends StatelessWidget          (cid 2757)  closure: int compare((double,Widget),(double,Widget))
//   _Header extends StatelessWidget       (cid 2758)  closure: FadeTransition / Stack
//   OverviewScreen extends StatefulWidget (cid 2969)
//   _OverviewScreenState (cid 3344)  late final AnimationController _pos @0x1c
//     方法：_record / _fanStart / _fanUpdate / _fanEnd / _openFront
//           _rulerUpdate / _rulerEnd / _onFocus / _onPos
//
// 原版文案（pp.txt 实锚）：
//   "记一笔，长按随手记"  "本月"  "日均支出"  "点分类看明细"
//   "本月预算还剩 "  "本月已超预算 "  "。看看哪个分类花得最多"

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../data/catalog.dart';
import '../../data/models.dart';
import '../../data/seed.dart';
import '../widgets_common.dart';

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({
    super.key,
    required this.txns,
    required this.methods,
    required this.onRecord,
    this.settings,
  });

  final List<Txn> txns;
  final List<PaymentMethod> methods;
  final VoidCallback onRecord;
  final AppSettings? settings;

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pos = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 640),
  )..forward();

  // 刻度尺状态
  double _rulerValue = 100;

  @override
  void dispose() {
    _pos.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final budget = widget.settings?.budget ?? 6000;
    final sum = summarize(widget.txns, budget: budget);
    final cats = statsByCat(widget.txns);
    final groups = groupByDay(widget.txns);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(),
      slivers: [
        // ── 头部（原版 _Header） ──
        SliverToBoxAdapter(
          child: _Header(
            summary: sum,
            progress: _pos,
            onRecord: widget.onRecord,
          ),
        ),
        // ── 刻度尺（原版 _RulerPainter） ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: _Ruler(
              value: _rulerValue,
              onChanged: (v) => setState(() => _rulerValue = v),
            ),
          ),
        ),
        // ── 扇形卡组（原版 _Fan） ──
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: _Fan(
              methods: widget.methods,
              progress: _pos,
            ),
          ),
        ),
        // ── 分类占比 ──
        if (cats.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: _CatBar(stats: cats, total: sum.expense),
            ),
          ),
        // ── 记录列表 ──
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                const Text(
                  '最近记录',
                  style: TextStyle(
                    fontFamily: 'MiSans',
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Palette.text,
                  ),
                ),
                const Spacer(),
                Text(
                  '共 ${groups.length} 天',
                  style: const TextStyle(
                    fontFamily: 'MiSans',
                    fontSize: 12,
                    color: Palette.textFaint,
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverList.builder(
          itemCount: groups.length,
          itemBuilder: (context, i) => _DayBlock(
            group: groups[i],
            onTap: () {},
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 140)),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// _Header —— 原版 cid 2758
// 「记一笔，长按随手记」+ 本月支出大字 + 预算进度
// ═══════════════════════════════════════════════════════════════
class _Header extends StatelessWidget {
  const _Header({
    required this.summary,
    required this.progress,
    required this.onRecord,
  });

  final MonthSummary summary;
  final Animation<double> progress;
  final VoidCallback onRecord;

  @override
  Widget build(BuildContext context) {
    final pct = summary.budget <= 0
        ? 0.0
        : (summary.expense / summary.budget).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 顶栏：月份 + 记一笔按钮
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${DateTime.now().month} 月',
                    style: const TextStyle(
                      fontFamily: 'MiSans',
                      fontSize: 13,
                      color: Palette.textDim,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    '记一笔，长按随手记',
                    style: TextStyle(
                      fontFamily: 'MiSans',
                      fontSize: 11,
                      color: Palette.textFaint,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              _RoundBtn(iconCp: 0xEB0A, onTap: onRecord), // plus
            ],
          ),
          const SizedBox(height: 26),
          // 本月支出大字
          const Text(
            '本月支出',
            style: TextStyle(
              fontFamily: 'MiSans',
              fontSize: 12,
              color: Palette.textDim,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                '¥',
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Palette.textDim,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                fmtMoneyShort(summary.expense),
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontSize: 46,
                  fontWeight: FontWeight.w800,
                  color: Palette.text,
                  height: 1.0,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          // 预算进度条
          AnimatedBuilder(
            animation: progress,
            builder: (_, __) {
              final v = pct * progress.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(99),
                    child: Stack(
                      children: [
                        Container(height: 6, color: Palette.line),
                        FractionallySizedBox(
                          widthFactor: v,
                          child: Container(
                            height: 6,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: summary.overBudget
                                    ? const [Color(0xFFE5484D), Color(0xFFFF7A45)]
                                    : [Palette.accent, const Color(0xFF3B82F6)],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          summary.overBudget
                              ? '本月已超预算 ${fmtMoney(summary.expense - summary.budget)}'
                              : '本月预算还剩 ${fmtMoney(summary.remain)}',
                          style: TextStyle(
                            fontFamily: 'MiSans',
                            fontSize: 11.5,
                            color: summary.overBudget
                                ? const Color(0xFFE5484D)
                                : Palette.textDim,
                          ),
                        ),
                      ),
                      Text(
                        '收入 ${fmtMoneyShort(summary.income)}',
                        style: const TextStyle(
                          fontFamily: 'MiSans',
                          fontSize: 11.5,
                          color: Palette.income,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  const _RoundBtn({required this.iconCp, required this.onTap});

  final int iconCp;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Palette.accent.withValues(alpha: 0.14),
          border: Border.all(color: Palette.accent.withValues(alpha: 0.3)),
        ),
        child: Text(
          String.fromCharCode(iconCp),
          style: const TextStyle(
            fontFamily: 'Tabler',
            fontSize: 19,
            color: Palette.accent,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// _Ruler —— 原版 _RulerPainter (cid 1268)
// 横向刻度尺，拖拽选金额。原版有 static Map<String,TextPainter> _cache
// 用于缓存刻度文字，避免每帧重建。
// ═══════════════════════════════════════════════════════════════
class _Ruler extends StatefulWidget {
  const _Ruler({required this.value, required this.onChanged});

  final double value;
  final ValueChanged<double> onChanged;

  @override
  State<_Ruler> createState() => _RulerState();
}

class _RulerState extends State<_Ruler> {
  static const double _pxPerUnit = 2.4; // 每 1 元多少像素
  static const double _min = 0;
  static const double _max = 500;

  double _dragStart = 0;
  double _startValue = 0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: (d) {
          _dragStart = d.localPosition.dx;
          _startValue = widget.value;
        },
        onHorizontalDragUpdate: (d) {
          final delta = (_dragStart - d.localPosition.dx) / _pxPerUnit;
          final v = (_startValue + delta).clamp(_min, _max);
          widget.onChanged(v);
        },
        child: CustomPaint(
          painter: _RulerPainter(value: widget.value),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _RulerPainter extends CustomPainter {
  _RulerPainter({required this.value});

  final double value;

  // 原版：static late final Map<String, TextPainter> _cache @0x868
  static final Map<String, TextPainter> _cache = {};

  static TextPainter _tp(String s, Color c, double size) {
    final key = '$s|${c.value}|$size';
    final hit = _cache[key];
    if (hit != null) return hit;
    final tp = TextPainter(
      text: TextSpan(
        text: s,
        style: TextStyle(
          fontFamily: 'Nunito',
          fontSize: size,
          color: c,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    _cache[key] = tp;
    return tp;
  }

  @override
  void paint(Canvas canvas, Size size) {
    const pxPerUnit = 2.4;
    final cx = size.width / 2;
    final cy = size.height * 0.78;

    final paintMinor = Paint()
      ..color = const Color(0x22FFFFFF)
      ..strokeWidth = 1;
    final paintMajor = Paint()
      ..color = const Color(0x55FFFFFF)
      ..strokeWidth = 1.4;

    // 可见范围
    final halfSpan = cx / pxPerUnit;
    final lo = (value - halfSpan).floorToDouble();
    final hi = (value + halfSpan).ceilToDouble();

    for (double v = lo; v <= hi; v += 1) {
      final dx = cx + (v - value) * pxPerUnit;
      if (dx < -10 || dx > size.width + 10) continue;
      final isMajor = v % 10 == 0;
      final h = isMajor ? 14.0 : 7.0;
      canvas.drawLine(
        Offset(dx, cy - h),
        Offset(dx, cy),
        isMajor ? paintMajor : paintMinor,
      );
      if (isMajor && v >= 0) {
        final tp = _tp(v.toInt().toString(), const Color(0x66FFFFFF), 9);
        tp.paint(canvas, Offset(dx - tp.width / 2, cy + 4));
      }
    }

    // 中心指针
    final p = Paint()
      ..color = Palette.accent
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx, cy - 22), Offset(cx, cy + 2), p);

    // 当前值
    final valTp = _tp('¥${value.toStringAsFixed(0)}', Palette.accent, 13);
    valTp.paint(canvas, Offset(cx - valTp.width / 2, cy - 42));
  }

  @override
  bool shouldRepaint(covariant _RulerPainter old) => old.value != value;
}

// ═══════════════════════════════════════════════════════════════
// _Fan —— 原版 cid 2757，扇形展开的账户卡组
// 原版 closure: int compare((double,Widget),(double,Widget))
// → 说明内部存 (角度, widget) 二元组再排序
// ═══════════════════════════════════════════════════════════════
class _Fan extends StatelessWidget {
  const _Fan({required this.methods, required this.progress});

  final List<PaymentMethod> methods;
  final Animation<double> progress;

  @override
  Widget build(BuildContext context) {
    final cards = methods.where((m) => !m.hidden).take(5).toList();
    if (cards.isEmpty) {
      return const EmptyHint(
        iconCp: 0xEB0E,
        title: '还没有账户',
        sub: '先去「钱包」里添加一个',
      );
    }

    return SizedBox(
      height: 158,
      child: AnimatedBuilder(
        animation: progress,
        builder: (_, __) {
          final t = Curves.easeOutCubic.transform(progress.value);
          // 原版 closure: int compare((double,Widget),(double,Widget))
          // → 存 (角度, widget) 二元组，按角度排序后从后往前叠
          final n = cards.length;
          // 存 (角度, 索引, widget) —— 角度用于排序与倾斜，索引用于位移
          final items = <(double, double, Widget)>[];
          for (var i = 0; i < n; i++) {
            final idx = i - (n - 1) / 2.0;
            items.add((idx * 0.055, idx, _FanCard(method: cards[i], index: i)));
          }
          items.sort((a, b) => a.$1.compareTo(b.$1));

          const spreadX = 30.0;
          const liftY = 5.0;

          return Stack(
            alignment: Alignment.bottomCenter,
            children: [
              for (final e in items)
                Transform.translate(
                  offset: Offset(e.$2 * spreadX * t, -e.$2.abs() * liftY * t),
                  child: Transform.rotate(
                    angle: e.$1 * t,
                    alignment: Alignment.bottomCenter,
                    child: Transform.scale(
                      scale: 1 - e.$2.abs() * 0.035 * t,
                      child: e.$3,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FanCard extends StatelessWidget {
  const _FanCard({required this.method, required this.index});

  final PaymentMethod method;
  final int index;

  static const _grads = [
    [Color(0xFF2B4BF2), Color(0xFF1A2FA8)],
    [Color(0xFF0E9AA0), Color(0xFF0A6E72)],
    [Color(0xFF8B5CF6), Color(0xFF5B2FB8)],
    [Color(0xFFE0457B), Color(0xFFA81F4E)],
    [Color(0xFFF07A2B), Color(0xFFB04F12)],
  ];

  @override
  Widget build(BuildContext context) {
    final g = _grads[index % _grads.length];
    final isCredit = method.kind == MethodKind.credit;

    return Container(
      width: 258,
      height: 148,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: g,
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x55000000), blurRadius: 22, offset: Offset(0, -6)),
        ],
        border: Border.all(color: const Color(0x22FFFFFF)),
      ),
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                method.name,
                style: const TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xE6FFFFFF),
                ),
              ),
              const Spacer(),
              const Icon(Icons.contactless_rounded,
                  size: 17, color: Color(0x66FFFFFF)),
            ],
          ),
          const Spacer(),
          Text(
            isCredit ? '待还' : '余额',
            style: const TextStyle(
              fontFamily: 'MiSans',
              fontSize: 10,
              color: Color(0x99FFFFFF),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            fmtMoney(method.balance.abs()),
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.0,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            method.last4 != null ? '•••• ${method.last4}' : method.currency,
            style: const TextStyle(
              fontFamily: 'Nunito',
              fontSize: 11,
              color: Color(0x77FFFFFF),
              letterSpacing: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 分类占比条
// ═══════════════════════════════════════════════════════════════
class _CatBar extends StatelessWidget {
  const _CatBar({required this.stats, required this.total});

  final List<CatStat> stats;
  final double total;

  @override
  Widget build(BuildContext context) {
    final top = stats.take(5).toList();
    if (top.isEmpty || total <= 0) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '点分类看明细',
          style: TextStyle(
            fontFamily: 'MiSans',
            fontSize: 12,
            color: Palette.textFaint,
          ),
        ),
        const SizedBox(height: 10),
        // 堆叠条
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: SizedBox(
            height: 8,
            child: Row(
              children: [
                for (final s in top)
                  Expanded(
                    flex: math.max(1, (s.amount / total * 1000).round()),
                    child: Container(
                      color: catByKey(s.catKey)?.color ?? Palette.textDim,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 14,
          runSpacing: 8,
          children: [
            for (final s in top)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: catByKey(s.catKey)?.color ?? Palette.textDim,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    catByKey(s.catKey)?.label ?? s.catKey,
                    style: const TextStyle(
                      fontFamily: 'MiSans',
                      fontSize: 11.5,
                      color: Palette.textDim,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '${(s.amount / total * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(
                      fontFamily: 'Nunito',
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: Palette.textFaint,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// 日分组块
// ═══════════════════════════════════════════════════════════════
class _DayBlock extends StatelessWidget {
  const _DayBlock({required this.group, required this.onTap});

  final DayGroup group;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                fmtDay(group.day),
                style: const TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Palette.textDim,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                weekdayCn(group.day),
                style: const TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 11,
                  color: Palette.textFaint,
                ),
              ),
              const Spacer(),
              if (group.expense > 0)
                Text(
                  '-${fmtMoneyShort(group.expense)}',
                  style: const TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Palette.textDim,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Column(
            children: [
              for (final t in group.items) _TxnRow(txn: t),
            ],
          ),
        ],
      ),
    );
  }
}

class _TxnRow extends StatelessWidget {
  const _TxnRow({required this.txn});

  final Txn txn;

  @override
  Widget build(BuildContext context) {
    final cat = catByKey(txn.catKey);
    final merchant = txn.merchant != null
        ? kMerchants.firstWhere(
            (m) => m.key == txn.merchant,
            orElse: () => Merchant(key: '', name: '', brand: ''),
          )
        : null;

    final title = txn.title ??
        (merchant != null && merchant.name.isNotEmpty ? merchant.name : null) ??
        txn.note ??
        cat?.label ??
        '未命名';

    final sub = [
      if (cat != null) cat.label,
      if (txn.note != null && txn.note != title) txn.note,
    ].join(' · ');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          CatAvatar(catKey: txn.catKey),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'MiSans',
                    fontSize: 14,
                    color: Palette.text,
                  ),
                ),
                if (sub.isNotEmpty) ...[
                  const SizedBox(height: 3),
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: 'MiSans',
                      fontSize: 11,
                      color: Palette.textFaint,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          MoneyText(
            txn.amount,
            size: 14.5,
            sign: txn.isIncome,
            color: txn.isIncome ? Palette.income : Palette.text,
          ),
        ],
      ),
    );
  }
}Text(
            txn.amount,
            size: 14.5,
            sign: txn.isIncome,
            color: txn.isIncome ? Palette.income : Palette.text,
          ),
        ],
      ),
    );
  }
}