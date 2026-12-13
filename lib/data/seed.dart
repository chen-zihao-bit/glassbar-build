// 演示数据 —— 全部取自原版字符串池（pp.txt）的真实文案
// 「包子豆浆」「煎饼果子」「蜜雪冰城」「山姆会员商店」这些都是原版的 demo 种子

import 'models.dart';

String _id(String s) => s;

DateTime _d(int daysAgo, {int monthsAgo = 0}) {
  final now = DateTime.now();
  final base = DateTime(now.year, now.month - monthsAgo, now.day);
  return base.subtract(Duration(days: daysAgo));
}

final kSeedMethods = <PaymentMethod>[
  PaymentMethod(id: 'wechat', name: '微信', kind: MethodKind.wallet, balance: 1862.40, brand: 'wechat'),
  PaymentMethod(id: 'alipay', name: '支付宝', kind: MethodKind.wallet, balance: 931.75, brand: 'alipay'),
  PaymentMethod(id: 'cmb', name: '招商银行储蓄卡', kind: MethodKind.bank, balance: 12480.00, last4: '6214'),
  PaymentMethod(id: 'ccb', name: '建设银行储蓄卡', kind: MethodKind.bank, balance: 5620.33, last4: '8837'),
  PaymentMethod(id: 'huabei', name: '花呗', kind: MethodKind.credit, balance: -1280.50, limit: 5000),
  PaymentMethod(id: 'jdbt', name: '京东白条', kind: MethodKind.credit, balance: -463.00, limit: 3000),
  PaymentMethod(id: 'cash', name: '现金', kind: MethodKind.cash, balance: 320.00),
];

final kSeedTxns = <Txn>[
  // 今天
  Txn(id: _id('t1'), type: TxnType.expense, amount: 6.0, catKey: 'food',
      methodId: 'wechat', date: _d(0), merchant: 'mixue', note: '蜜雪冰城'),
  Txn(id: _id('t2'), type: TxnType.expense, amount: 12.5, catKey: 'food',
      methodId: 'wechat', date: _d(0), note: '包子豆浆'),
  Txn(id: _id('t3'), type: TxnType.expense, amount: 4.0, catKey: 'transport',
      methodId: 'alipay', date: _d(0), note: '地铁'),
  // 昨天
  Txn(id: _id('t4'), type: TxnType.expense, amount: 32.0, catKey: 'food',
      methodId: 'wechat', date: _d(1), merchant: 'meituan', note: '外卖'),
  Txn(id: _id('t5'), type: TxnType.expense, amount: 18.0, catKey: 'drink',
      methodId: 'alipay', date: _d(1), merchant: 'luckin', note: '瑞幸咖啡'),
  Txn(id: _id('t6'), type: TxnType.expense, amount: 128.0, catKey: 'daily',
      methodId: 'cmb', date: _d(1), merchant: 'hema', note: '盒马'),
  // 前天
  Txn(id: _id('t7'), type: TxnType.expense, amount: 56.0, catKey: 'travel',
      methodId: 'alipay', date: _d(2), merchant: 'didi', note: '滴滴出行'),
  Txn(id: _id('t8'), type: TxnType.income, amount: 15800.0, catKey: 'salary',
      methodId: 'cmb', date: _d(2), title: '工资'),
  // 本周更早
  Txn(id: _id('t9'), type: TxnType.expense, amount: 299.0, catKey: 'shopping',
      methodId: 'cmb', date: _d(3), merchant: 'jd', note: '数码配件'),
  Txn(id: _id('t10'), type: TxnType.expense, amount: 45.0, catKey: 'food',
      methodId: 'wechat', date: _d(3), merchant: 'kfc', note: '晚饭'),
  Txn(id: _id('t11'), type: TxnType.expense, amount: 3200.0, catKey: 'housing',
      methodId: 'cmb', date: _d(5), note: '房租'),
  Txn(id: _id('t12'), type: TxnType.expense, amount: 186.0, catKey: 'telecom',
      methodId: 'alipay', date: _d(5), note: '中国移动话费'),
  Txn(id: _id('t13'), type: TxnType.expense, amount: 88.0, catKey: 'digital',
      methodId: 'alipay', date: _d(6), note: 'Netflix 标准'),
  Txn(id: _id('t14'), type: TxnType.expense, amount: 68.0, catKey: 'fun',
      methodId: 'wechat', date: _d(6), merchant: 'maoyan', note: '电影票 ×2'),
];

final kSeedDebts = <Debt>[
  Debt(id: 'd1', name: '花呗', kind: DebtKind.consumer, total: 1280.50, note: '还上个月的信用卡账单'),
  Debt(id: 'd2', name: '京东白条', kind: DebtKind.consumer, total: 463.00, note: '耳机，3 期免息'),
  Debt(id: 'd3', name: '小林', kind: DebtKind.person, total: 2000.00, paid: 0, note: '搬家时周转'),
  Debt(id: 'd4', name: '车贷', kind: DebtKind.loan, total: 48000.00, paid: 12000.00, note: '还剩一年'),
];

final kSeedSubs = <Subscription>[
  Subscription(id: 's1', name: '1Password 个人', amount: 30.0,
      catKey: 'tools', methodId: 'alipay', dayOfMonth: 8, cycleMonths: 12),
  Subscription(id: 's2', name: 'Raycast Pro 年付', amount: 66.0,
      catKey: 'tools', methodId: 'cmb', dayOfMonth: 15, cycleMonths: 12),
  Subscription(id: 's3', name: '黑胶 VIP 年付', amount: 168.0,
      catKey: 'music', methodId: 'alipay', dayOfMonth: 20, cycleMonths: 12),
  Subscription(id: 's4', name: '大会员季卡', amount: 45.0,
      catKey: 'video', methodId: 'wechat', dayOfMonth: 3, cycleMonths: 3),
  Subscription(id: 's5', name: 'Super 年付', amount: 148.0,
      catKey: 'ai', methodId: 'cmb', dayOfMonth: 11, cycleMonths: 12),
  Subscription(id: 's6', name: 'Netflix 标准', amount: 88.0,
      catKey: 'video', methodId: 'alipay', dayOfMonth: 25),
  Subscription(id: 's7', name: '中国移动话费', amount: 186.0,
      catKey: 'telecom', methodId: 'alipay', dayOfMonth: 6),
  Subscription(id: 's8', name: '中国电信宽带', amount: 120.0,
      catKey: 'telecom', methodId: 'cmb', dayOfMonth: 18, cycleMonths: 12),
  Subscription(id: 's9', name: 'X 订阅', amount: 68.0,
      catKey: 'social', methodId: 'cmb', dayOfMonth: 22, status: SubStatus.paused),
];

/// 本月汇总
class MonthSummary {
  final double expense;
  final double income;
  final int txnCount;
  final double budget;

  const MonthSummary({
    required this.expense,
    required this.income,
    required this.txnCount,
    required this.budget,
  });

  double get remain => budget - expense;
  bool get overBudget => expense > budget;
}

MonthSummary summarize(List<Txn> txns, {double budget = 6000}) {
  double e = 0, i = 0;
  int n = 0;
  for (final t in txns) {
    if (t.isTransfer) continue;
    n++;
    if (t.isExpense) {
      e += t.amount;
    } else {
      i += t.amount;
    }
  }
  return MonthSummary(expense: e, income: i, txnCount: n, budget: budget);
}

/// 按天分组
class DayGroup {
  final DateTime day;
  final List<Txn> items;

  const DayGroup({required this.day, required this.items});

  double get expense => items
      .where((t) => t.isExpense)
      .fold(0.0, (a, b) => a + b.amount);

  double get income => items
      .where((t) => t.isIncome)
      .fold(0.0, (a, b) => a + b.amount);
}

List<DayGroup> groupByDay(List<Txn> txns) {
  final map = <String, List<Txn>>{};
  for (final t in txns) {
    final k = '${t.date.year}-${t.date.month}-${t.date.day}';
    map.putIfAbsent(k, () => []).add(t);
  }
  final keys = map.keys.toList()
    ..sort((a, b) {
      final pa = a.split('-').map(int.parse).toList();
      final pb = b.split('-').map(int.parse).toList();
      final da = DateTime(pa[0], pa[1], pa[2]);
      final db = DateTime(pb[0], pb[1], pb[2]);
      return db.compareTo(da);
    });
  return [
    for (final k in keys)
      DayGroup(
        day: DateTime.parse(k.split('-').map((e) => e.padLeft(2, '0')).join('-')),
        items: map[k]!,
      )
  ];
}

/// 分类汇总（报告页用）
class CatStat {
  final String catKey;
  final double amount;
  final int count;

  const CatStat({required this.catKey, required this.amount, required this.count});
}

List<CatStat> statsByCat(List<Txn> txns) {
  final map = <String, List<Txn>>{};
  for (final t in txns) {
    if (!t.isExpense) continue;
    map.putIfAbsent(t.catKey, () => []).add(t);
  }
  final list = [
    for (final e in map.entries)
      CatStat(
        catKey: e.key,
        amount: e.value.fold(0.0, (a, b) => a + b.amount),
        count: e.value.length,
      )
  ];
  list.sort((a, b) => b.amount.compareTo(a.amount));
  return list;
}