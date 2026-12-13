// 日历屏 —— 按原版 ui/screens/calendar/calendar_screen.dart 还原
//
// 原版类（快照实证）：
//   CalendarScreen extends StatefulWidget (cid 2970)
//   _CalendarScreenState (cid 3347)  late final AnimationController _sheet
//     _prevMonth / _nextMonth / _pickDay / _openCalendar
//
// 原版文案（pp.txt 实锚）：
//   "日历"  "打开日历"  "本月"  "这天没有记录"  "记账日历"
//   "点日期看当天明细"  "收入"  "支出"  "共 "  " 笔"
//
// 布局：
//   ├─ 头部：月份大字 + 左右切换 + 打开日历（系统日历）
//   ├─ 月历网格（周一开头，7 列，含支出强度圆点）
//   └─ 选中日的明细列表
import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../widgets_common.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    super.key,
    required this.txns,
    this.initialDay,
    this.onOpenSystemCalendar,
  });

  final List<Txn> txns;
  final DateTime? initialDay;
  final VoidCallback? onOpenSystemCalendar;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen>
    with SingleTickerProviderStateMixin {
  late DateTime _cursor; // 指向当月 1 号
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final now = widget.initialDay ?? DateTime.now();
    _cursor = DateTime(now.year, now.month, 1);
    _selected = DateTime(now.year, now.month, now.day);
  }

  void _shiftMonth(int delta) {
    setState(() {
      _cursor = DateTime(_cursor.year, _cursor.month + delta, 1);
    });
  }

  void _pick(DateTime d) {
    setState(() => _selected = d);
  }

  // 当月每天的支出总额
  Map<int, double> get _dayExpense {
    final m = <int, double>{};
    for (final t in widget.txns) {
      if (!t.isExpense) continue;
      if (t.date.year != _cursor.year || t.date.month != _cursor.month) continue;
      m[t.date.day] = (m[t.date.day] ?? 0) + t.amount;
    }
    return m;
  }

  double get _maxDayExpense {
    final m = _dayExpense;
    if (m.isEmpty) return 0;
    return m.values.reduce((a, b) => a > b ? a : b);
  }

  List<Txn> get _selectedTxns {
    final list = widget.txns
        .where((t) =>
            t.date.year == _selected.year &&
            t.date.month == _selected.month &&
            t.date.day == _selected.day)
        .toList()
      ..sort((a, b) => b.amount.compareTo(a.amount));
    return list;
  }

  double get _selectedExpense => _selectedTxns
      .where((t) => t.isExpense)
      .fold(0.0, (a, b) => a + b.amount);

  double get _selectedIncome => _selectedTxns
      .where((t) => t.isIncome)
      .fold(0.0, (a, b) => a + b.amount);

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _buildHeader(),
              const SizedBox(height: 18),
              _buildGrid(),
              const SizedBox(height: 22),
              _buildDayHead(),
              const SizedBox(height: 10),
              ..._buildDayList(),
              const SizedBox(height: 140),
            ]),
          ),
        ),
      ],
    );
  }

  // ── 头部 ───────────────────────────────────────────────────
  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_cursor.year} 年 ${_cursor.month} 月',
                style: const TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Palette.text,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 3),
              const Text(
                '记账日历 · 点日期看当天明细',
                style: TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 11,
                  color: Palette.textFaint,
                ),
              ),
            ],
          ),
        ),
        _MiniBtn(iconCp: 0xEA63, onTap: () => _shiftMonth(-1)),
        const SizedBox(width: 8),
        _MiniBtn(iconCp: 0xEA65, onTap: () => _shiftMonth(1)),
        const SizedBox(width: 8),
        _MiniBtn(
          iconCp: 0xFD2F,
          onTap: widget.onOpenSystemCalendar,
          tint: Palette.accent,
        ),
      ],
    );
  }

  // ── 月历网格 ───────────────────────────────────────────────
  Widget _buildGrid() {
    final firstWeekday = _cursor.weekday; // 1=周一 .. 7=周日
    final daysInMonth = DateTime(_cursor.year, _cursor.month + 1, 0).day;
    final lead = firstWeekday - 1;
    final cells = <Widget>[];

    for (int i = 0; i < lead; i++) {
      cells.add(const SizedBox.shrink());
    }
    final maxE = _maxDayExpense;
    final exp = _dayExpense;
    for (int d = 1; d <= daysInMonth; d++) {
      final date = DateTime(_cursor.year, _cursor.month, d);
      final isSel = date.year == _selected.year &&
          date.month == _selected.month &&
          date.day == _selected.day;
      final isToday = _isToday(date);
      final e = exp[d] ?? 0;
      final intensity = maxE <= 0 ? 0.0 : (e / maxE).clamp(0.0, 1.0);
      cells.add(
        GestureDetector(
          onTap: () => _pick(date),
          child: Container(
            margin: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: isSel ? Palette.accent.withValues(alpha: 0.16) : null,
              borderRadius: BorderRadius.circular(12),
              border: isSel
                  ? Border.all(color: Palette.accent.withValues(alpha: 0.55))
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$d',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 13.5,
                    fontWeight: isSel ? FontWeight.w800 : FontWeight.w600,
                    color: isSel
                        ? Palette.accent
                        : (isToday ? Palette.text : Palette.textDim),
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: intensity <= 0
                        ? Colors.transparent
                        : Palette.expense.withValues(
                            alpha: 0.25 + 0.65 * intensity),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return GlassCard(
      radius: 26,
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
      child: Column(
        children: [
          Row(
            children: [
              for (final w in const ['一', '二', '三', '四', '五', '六', '日'])
                Expanded(
                  child: Center(
                    child: Text(
                      w,
                      style: const TextStyle(
                        fontFamily: 'MiSans',
                        fontSize: 10.5,
                        color: Palette.textFaint,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 0.92,
            children: cells,
          ),
        ],
      ),
    );
  }

  bool _isToday(DateTime d) {
    final n = DateTime.now();
    return d.year == n.year && d.month == n.month && d.day == n.day;
  }

  // ── 当天汇总头 ─────────────────────────────────────────────
  Widget _buildDayHead() {
    final list = _selectedTxns;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '${_selected.month} 月 ${_selected.day} 日',
                    style: const TextStyle(
                      fontFamily: 'MiSans',
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Palette.text,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    weekdayCn(_selected),
                    style: const TextStyle(
                      fontFamily: 'MiSans',
                      fontSize: 11,
                      color: Palette.textFaint,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                '共 ${list.length} 笔',
                style: const TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 10.5,
                  color: Palette.textFaint,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (list.isNotEmpty)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (_selectedExpense > 0)
                  Row(
                    children: [
                      const Text(
                        '支出 ',
                        style: TextStyle(
                          fontFamily: 'MiSans',
                          fontSize: 10.5,
                          color: Palette.textFaint,
                        ),
                      ),
                      MoneyText(_selectedExpense,
                          size: 13, color: Palette.expense),
                    ],
                  ),
                if (_selectedIncome > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Row(
                      children: [
                        const Text(
                          '收入 ',
                          style: TextStyle(
                            fontFamily: 'MiSans',
                            fontSize: 10.5,
                            color: Palette.textFaint,
                          ),
                        ),
                        MoneyText(_selectedIncome,
                            size: 13, color: Palette.income),
                      ],
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  // ── 当天明细 ───────────────────────────────────────────────
  List<Widget> _buildDayList() {
    final list = _selectedTxns;
    if (list.isEmpty) {
      return const [
        GlassCard(
          radius: 22,
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: EmptyHint(
              iconCp: 0xFD2F,
              title: '这天没有记录',
              sub: '划过别的日子看看，或者记一笔',
            ),
          ),
        ),
      ];
    }
    return [
      GlassCard(
        radius: 22,
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
        child: Column(
          children: [
            for (final t in list) _CalRow(txn: t),
          ],
        ),
      ),
    ];
  }
}

// ─────────────────────────────────────────────────────────────
// 子组件
// ─────────────────────────────────────────────────────────────
class _MiniBtn extends StatelessWidget {
  const _MiniBtn({required this.iconCp, this.onTap, this.tint});

  final int iconCp;
  final VoidCallback? onTap;
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: Palette.surfaceHi,
          borderRadius: BorderRadius.circular(11),
          border: Border.all(color: Palette.line),
        ),
        alignment: Alignment.center,
        child: Text(
          String.fromCharCode(iconCp),
          style: TextStyle(
            fontFamily: 'Tabler',
            fontSize: 16,
            color: tint ?? Palette.textDim,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}

class _CalRow extends StatelessWidget {
  const _CalRow({required this.txn});

  final Txn txn;

  @override
  Widget build(BuildContext context) {
    final cat = catByKey(txn.catKey);
    String? sub;
    if (txn.merchant != null) {
      for (final m in kMerchants) {
        if (m.key == txn.merchant) {
          sub = m.name;
          break;
        }
      }
    }
    sub ??= txn.note ?? txn.title;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          CatAvatar(catKey: txn.catKey, size: 36),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cat?.label ?? '其他',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'MiSans',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: Palette.text,
                  ),
                ),
                if (sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: 'MiSans',
                        fontSize: 10.5,
                        color: Palette.textFaint,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          MoneyText(
            txn.isIncome ? txn.amount : -txn.amount,
            size: 14,
            weight: FontWeight.w700,
            color: txn.isIncome ? Palette.income : Palette.text,
          ),
        ],
      ),
    );
  }
}