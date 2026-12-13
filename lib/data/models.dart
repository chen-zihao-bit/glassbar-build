// 原版 data/models.dart 的模型层（字段偏移全按快照实锚）
// 快照：Txn cid 1513 size 0x4c / PaymentMethod cid 1518 size 0x4c
//       Debt cid 1517 size 0x38 / Subscription cid 1519 size 0x4c
//       AppSettings cid 1514 size 0x5c

enum TxnType { expense, income, transfer }

enum DebtKind { person, loan, consumer, card, other }

enum MethodKind { cash, bank, credit, wallet, crypto, other }

enum SubStatus { active, paused, cancelled }

class Txn {
  final String id;
  final TxnType type;
  final double amount;
  final String catKey;
  final String methodId;
  final DateTime date;
  final String? merchant;
  final String? note;
  final String? title;
  final double? toAmount;
  final String? toMethodId;

  const Txn({
    required this.id,
    required this.type,
    required this.amount,
    required this.catKey,
    required this.methodId,
    required this.date,
    this.merchant,
    this.note,
    this.title,
    this.toAmount,
    this.toMethodId,
  });

  bool get isExpense => type == TxnType.expense;
  bool get isIncome => type == TxnType.income;
  bool get isTransfer => type == TxnType.transfer;
}

class PaymentMethod {
  final String id;
  final String name;
  final MethodKind kind;
  final String? brand;
  final double balance;
  final String currency;
  final String? last4;
  final double? limit;
  final bool hidden;

  const PaymentMethod({
    required this.id,
    required this.name,
    required this.kind,
    required this.balance,
    this.brand,
    this.currency = 'CNY',
    this.last4,
    this.limit,
    this.hidden = false,
  });

  PaymentMethod copyWith({double? balance}) => PaymentMethod(
        id: id,
        name: name,
        kind: kind,
        balance: balance ?? this.balance,
        brand: brand,
        currency: currency,
        last4: last4,
        limit: limit,
        hidden: hidden,
      );
}

class Debt {
  final String id;
  final String name;
  final DebtKind kind;
  final double total;
  final double paid;
  final String? note;

  const Debt({
    required this.id,
    required this.name,
    required this.kind,
    required this.total,
    this.paid = 0,
    this.note,
  });

  double get remain => total - paid;
}

class Subscription {
  final String id;
  final String name;
  final double amount;
  final String catKey;
  final String methodId;
  final int dayOfMonth;
  final SubStatus status;
  final int cycleMonths;

  const Subscription({
    required this.id,
    required this.name,
    required this.amount,
    required this.catKey,
    required this.methodId,
    required this.dayOfMonth,
    this.status = SubStatus.active,
    this.cycleMonths = 1,
  });

  double get yearly => status == SubStatus.active ? amount * 12 / cycleMonths : 0;
}

class AppSettings {
  bool darkMode;
  bool hideAmounts;
  bool allowNetwork;
  bool autoFx;
  bool reminders;
  int remindDaysBefore;
  int remindHour;
  double budget;

  AppSettings({
    this.darkMode = true,
    this.hideAmounts = false,
    this.allowNetwork = true,
    this.autoFx = true,
    this.reminders = true,
    this.remindDaysBefore = 2,
    this.remindHour = 10,
    this.budget = 6000,
  });
}