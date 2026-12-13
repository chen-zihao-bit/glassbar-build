// 钱包屏 —— 按原版 ui/screens/wallet/wallet_screen.dart 还原
//
// 原版类（快照实证）：
//   WalletScreen extends StatefulWidget (cid 2974)
//   _WalletScreenState (cid 3351)
//     _addMethod / _addDebt / _addSub / _editMethod / _toggleHide
//
// 原版文案（pp.txt 实锚）：
//   "钱包与余额"  "添加账户"  " 个账户"  "还款，不算支出"
//   "还没账户，可以先保存，之后在「钱包」里添加"  "净资产"  "负债"  "订阅"
//   "每月固定支出"  "已还"  "剩余"  "暂停"  "已取消"
//
// 布局：
//   ├─ 头部：钱包与余额 + 净资产大字
//   ├─ 资产三格：资产 / 负债 / 订阅年付
//   ├─ 账户分组（钱包 / 银行卡 / 信用卡 / 现金）
//   ├─ 欠款区（还款，不算支出）
//   └─ 订阅区（每月固定支出）
import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../data/models.dart';
import '../widgets_common.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({
    super.key,
    required this.methods,
    required this.debts,
    required this.subs,
    this.onAddMethod,
    this.onAddDebt,
    this.onAddSub,
  });

  final List<PaymentMethod> methods;
  final List<Debt> debts;
  final List<Subscription> subs;
  final VoidCallback? onAddMethod;
  final VoidCallback? onAddDebt;
  final VoidCallback? onAddSub;

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  bool _hideHidden = false;

  List<PaymentMethod> get _visible => _hideHidden
      ? widget.methods.where((m) => !m.hidden).toList()
      : widget.methods;

  double get _assets => _visible
      .where((m) => m.balance > 0)
      .fold(0.0, (a, b) => a + b.balance);

  double get _debtOfMethods => _visible
      .where((m) => m.balance < 0)
      .fold(0.0, (a, b) => a + b.balance.abs());

  double get _debtOfList => widget.debts.fold(0.0, (a, b) => a + b.remain);

  double get _subYear => widget.subs
      .where((s) => s.status == SubStatus.active)
      .fold(0.0, (a, b) => a + b.yearly);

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
              _buildStatRow(),
              const SizedBox(height: 26),
              _buildAccounts(),
              const SizedBox(height: 26),
              _buildDebts(),
              const SizedBox(height: 26),
              _buildSubs(),
              const SizedBox(height: 140),
            ]),
          ),
        ),
      ],
    );
  }

  // ── 头部 ───────────────────────────────────────────────────
  Widget _buildHeader() {
    final net = _assets - _debtOfMethods - _debtOfList;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '钱包与余额',
                style: TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  color: Palette.text,
                  letterSpacing: -0.3,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  MoneyText(net, size: 34, weight: FontWeight.w800),
                  const SizedBox(width: 6),
                  const Padding(
                    padding: EdgeInsets.only(bottom: 5),
                    child: Text(
                      '净资产',
                      style: TextStyle(
                        fontFamily: 'MiSans',
                        fontSize: 12,
                        color: Palette.textFaint,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        _IconBtn(iconCp: 0xEB1C, onTap: widget.onAddMethod),
      ],
    );
  }

  // ── 资产三格 ───────────────────────────────────────────────
  Widget _buildStatRow() {
    final debt = _debtOfMethods + _debtOfList;
    return Row(
      children: [
        Expanded(
          child: _StatCell(label: '资产', value: _assets, color: Palette.income),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCell(label: '负债', value: debt, color: Palette.expense),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCell(
              label: '订阅年付', value: _subYear, color: Palette.accent),
        ),
      ],
    );
  }

  // ── 账户区 ─────────────────────────────────────────────────
  Widget _buildAccounts() {
    final rows = <Widget>[];
    const order = [
      MethodKind.wallet,
      MethodKind.bank,
      MethodKind.credit,
      MethodKind.cash,
      MethodKind.crypto,
      MethodKind.other,
    ];
    const groupLabel = {
      MethodKind.wallet: '钱包',
      MethodKind.bank: '银行卡',
      MethodKind.credit: '信用卡',
      MethodKind.cash: '现金',
      MethodKind.crypto: '加密资产',
      MethodKind.other: '其他',
    };

    for (final kind in order) {
      final group = _visible.where((m) => m.kind == kind).toList();
      if (group.isEmpty) continue;
      final total = group.fold(0.0, (a, b) => a + b.balance);
      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10, top: 4),
          child: Row(
            children: [
              Text(
                groupLabel[kind] ?? '其他',
                style: const TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Palette.textDim,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${group.length} 个账户',
                style: const TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 11,
                  color: Palette.textFaint,
                ),
              ),
              const Spacer(),
              MoneyText(
                total,
                size: 12,
                weight: FontWeight.w600,
                color: total < 0 ? Palette.expense : Palette.textDim,
              ),
            ],
          ),
        ),
      );
      for (final m in group) {
        rows.add(_MethodRow(method: m));
      }
      rows.add(const SizedBox(height: 8));
    }

    if (rows.isEmpty) {
      rows.add(const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: EmptyHint(
          iconCp: 0xEB1C,
          title: '还没账户',
          sub: '可以先保存，之后在「钱包」里添加',
        ),
      ));
    }

    return GlassCard(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '账户',
                style: TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Palette.text,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: widget.onAddMethod,
                child: Row(
                  children: const [
                    Icon(Icons.add_rounded, size: 15, color: Palette.accent),
                    SizedBox(width: 3),
                    Text(
                      '添加账户',
                      style: TextStyle(
                        fontFamily: 'MiSans',
                        fontSize: 12,
                        color: Palette.accent,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...rows,
        ],
      ),
    );
  }

  // ── 欠款区 ─────────────────────────────────────────────────
  Widget _buildDebts() {
    return GlassCard(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '欠款',
                style: TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Palette.text,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                '还款，不算支出',
                style: TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 11,
                  color: Palette.textFaint,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: widget.onAddDebt,
                child: const Icon(Icons.add_rounded,
                    size: 17, color: Palette.accent),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (widget.debts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text(
                '还没有欠款记录',
                style: TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 12,
                  color: Palette.textFaint,
                ),
              ),
            )
          else
            for (final d in widget.debts) _DebtRow(debt: d),
        ],
      ),
    );
  }

  // ── 订阅区 ─────────────────────────────────────────────────
  Widget _buildSubs() {
    final active =
        widget.subs.where((s) => s.status != SubStatus.cancelled).toList();
    final monthFixed = active
        .where((s) => s.status == SubStatus.active)
        .fold(0.0, (a, b) => a + b.amount / b.cycleMonths);

    return GlassCard(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '订阅',
                style: TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Palette.text,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '每月固定支出 ${fmtMoney(monthFixed)}',
                style: const TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 11,
                  color: Palette.textFaint,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: widget.onAddSub,
                child: const Icon(Icons.add_rounded,
                    size: 17, color: Palette.accent),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (active.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text(
                '习惯固定支出？把会员、话费、房租放进来，到期会提醒你',
                style: TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 12,
                  color: Palette.textFaint,
                  height: 1.4,
                ),
              ),
            )
          else
            for (final s in active) _SubRow(sub: s),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 子组件
// ─────────────────────────────────────────────────────────────
class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.iconCp, this.onTap});

  final int iconCp;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Palette.surfaceHi,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Palette.line),
        ),
        alignment: Alignment.center,
        child: Text(
          String.fromCharCode(iconCp),
          style: const TextStyle(
            fontFamily: 'Tabler',
            fontSize: 19,
            color: Palette.textDim,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      radius: 18,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 11,
                  color: Palette.textFaint,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: MoneyText(value, size: 17, weight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _MethodRow extends StatelessWidget {
  const _MethodRow({required this.method});

  final PaymentMethod method;

  int get _iconCp {
    switch (method.kind) {
      case MethodKind.wallet:
        return 0xEB1C;
      case MethodKind.bank:
        return 0xEBE2;
      case MethodKind.credit:
        return 0xEA84;
      case MethodKind.cash:
        return 0xEA8A;
      case MethodKind.crypto:
        return 0xF3AA;
      case MethodKind.other:
        return 0xEA95;
    }
  }

  Color get _color {
    switch (method.kind) {
      case MethodKind.wallet:
        return const Color(0xFF1DA858);
      case MethodKind.bank:
        return const Color(0xFF2F80ED);
      case MethodKind.credit:
        return const Color(0xFFE0457B);
      case MethodKind.cash:
        return const Color(0xFFE3A21A);
      case MethodKind.crypto:
        return const Color(0xFFF07A2B);
      case MethodKind.other:
        return Palette.textDim;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _color;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: c.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(11),
            ),
            alignment: Alignment.center,
            child: Text(
              String.fromCharCode(_iconCp),
              style: TextStyle(
                fontFamily: 'Tabler',
                fontSize: 18,
                color: c,
                height: 1.0,
              ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  method.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'MiSans',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w500,
                    color: Palette.text,
                  ),
                ),
                if (method.last4 != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      '•••• ${method.last4}',
                      style: const TextStyle(
                        fontFamily: 'Nunito',
                        fontSize: 10.5,
                        color: Palette.textFaint,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              MoneyText(
                method.balance,
                size: 14,
                weight: FontWeight.w700,
                color: method.balance < 0 ? Palette.expense : Palette.text,
              ),
              if (method.limit != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    '额度 ${fmtMoneyShort(method.limit!)}',
                    style: const TextStyle(
                      fontFamily: 'MiSans',
                      fontSize: 10,
                      color: Palette.textFaint,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DebtRow extends StatelessWidget {
  const _DebtRow({required this.debt});

  final Debt debt;

  Color get _color {
    switch (debt.kind) {
      case DebtKind.person:
        return const Color(0xFFF07A2B);
      case DebtKind.loan:
        return const Color(0xFF0E9AA0);
      case DebtKind.consumer:
        return const Color(0xFFE0457B);
      case DebtKind.card:
        return const Color(0xFF4F5BD5);
      case DebtKind.other:
        return Palette.textDim;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = _color;
    final pct = debt.total <= 0 ? 0.0 : (debt.paid / debt.total).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: c.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(9),
                ),
                alignment: Alignment.center,
                child: Text(
                  String.fromCharCode(0xFD32),
                  style: TextStyle(
                    fontFamily: 'Tabler',
                    fontSize: 15,
                    color: c,
                    height: 1.0,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      debt.name,
                      style: const TextStyle(
                        fontFamily: 'MiSans',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: Palette.text,
                      ),
                    ),
                    if (debt.note != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 1),
                        child: Text(
                          debt.note!,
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
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  MoneyText(
                    debt.remain,
                    size: 13.5,
                    weight: FontWeight.w700,
                    color: Palette.expense,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      '已还 ${(pct * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        fontFamily: 'MiSans',
                        fontSize: 10,
                        color: Palette.textFaint,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (debt.paid > 0) ...[
            const SizedBox(height: 7),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: pct.toDouble(),
                minHeight: 3,
                backgroundColor: Palette.line,
                valueColor: AlwaysStoppedAnimation<Color>(c),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SubRow extends StatelessWidget {
  const _SubRow({required this.sub});

  final Subscription sub;

  SubCategory? get _cat {
    for (final c in kSubCategories) {
      if (c.key == sub.catKey) return c;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final c = _cat?.color ?? Palette.textDim;
    final paused = sub.status == SubStatus.paused;
    final first = (_cat?.label ?? '·').substring(0, 1);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Opacity(
        opacity: paused ? 0.45 : 1.0,
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: c.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(9),
              ),
              alignment: Alignment.center,
              child: Text(
                first,
                style: TextStyle(
                  fontFamily: 'MiSans',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: c,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          sub.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'MiSans',
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Palette.text,
                          ),
                        ),
                      ),
                      if (paused) ...[
                        const SizedBox(width: 5),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: Palette.line,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            '暂停',
                            style: TextStyle(
                              fontFamily: 'MiSans',
                              fontSize: 9,
                              color: Palette.textFaint,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Text(
                      '每月 ${sub.dayOfMonth} 日 · ${_cat?.label ?? '其他'}',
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
              sub.amount,
              size: 13,
              weight: FontWeight.w700,
              color: Palette.textDim,
            ),
          ],
        ),
      ),
    );
  }
}
