// ═══════════════════════════════════════════════════════════════
// 原版数据表 —— 全部从 objs.txt 对象池提取的 const 实例真值
// 来源：com.cungen.cungen v0.8.1 的 Dart AOT 快照对象池
// 提取方式：blutter 还原 Obj!LedgerCat@xxx / Obj!Merchant@xxx / ...
// ═══════════════════════════════════════════════════════════════

import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────
// LedgerCat（分类）—— 原版 29 个，字段偏移 0x8 key / 0xc 标签 / 0x10 图标 / 0x14 色值
// ─────────────────────────────────────────────────────────────
class LedgerCat {
  final String key;      // off_8
  final String label;    // off_c
  final int iconCp;      // off_10 -> IconData.codepoint
  final Color color;     // off_14
  final bool visible;    // off_1c

  const LedgerCat({
    required this.key,
    required this.label,
    required this.iconCp,
    required this.color,
    this.visible = true,
  });

  IconData get icon => IconData(iconCp, fontFamily: 'Tabler');
}

/// 原版全部分类（顺序即对象池顺序）
const kLedgerCats = <LedgerCat>[
  // ── 收入侧 ──
  LedgerCat(key: 'otherin',   label: '其他',     iconCp: 0xEA95, color: Color(0xFF8E8E93)),
  LedgerCat(key: 'refund',    label: '退款',     iconCp: 0xEDFC, color: Color(0xFF64748B)),
  LedgerCat(key: 'redpacket', label: '红包',     iconCp: 0xF3AA, color: Color(0xFFE5484D)),
  LedgerCat(key: 'invest',    label: '理财',     iconCp: 0xEB43, color: Color(0xFF8B5CF6)),
  LedgerCat(key: 'side',      label: '兼职',     iconCp: 0xEA46, color: Color(0xFF0EA5E9)),
  LedgerCat(key: 'bonus',     label: '奖金',     iconCp: 0xEB45, color: Color(0xFFE59E0B)),
  LedgerCat(key: 'salary',    label: '工资',     iconCp: 0xEA55, color: Color(0xFF16A34A)),
  // ── 支出侧 ──
  LedgerCat(key: 'other',     label: '其他',     iconCp: 0xEA95, color: Color(0xFF8E8E93)),
  LedgerCat(key: 'sport',     label: '运动',     iconCp: 0xEC28, color: Color(0xFF5E9E1A)),
  LedgerCat(key: 'travel',    label: '旅行',     iconCp: 0xEB6F, color: Color(0xFF0EA5E9)),
  LedgerCat(key: 'social',    label: '人情',     iconCp: 0xEB68, color: Color(0xFFE8467C)),
  LedgerCat(key: 'learning',  label: '学习',     iconCp: 0xECF7, color: Color(0xFF0891B2)),
  LedgerCat(key: 'health',    label: '医疗',     iconCp: 0xEF5F, color: Color(0xFFE5484D)),
  LedgerCat(key: 'telecom',   label: '通讯',     iconCp: 0xEA8A, color: Color(0xFF4F6BED)),
  LedgerCat(key: 'digital',   label: '订阅',     iconCp: 0xEBB6, color: Color(0xFFD9774F)),
  LedgerCat(key: 'fun',       label: '娱乐',     iconCp: 0xEAFA, color: Color(0xFF8B5CF6)),
  LedgerCat(key: 'housing',   label: '居住',     iconCp: 0xEAC1, color: Color(0xFF0E9AA0)),
  LedgerCat(key: 'daily',     label: '日用',     iconCp: 0xEBE1, color: Color(0xFF1F9D63)),
  LedgerCat(key: 'shopping',  label: '购物',     iconCp: 0xF5F8, color: Color(0xFFE0457B)),
  LedgerCat(key: 'transport', label: '交通',     iconCp: 0xEBE4, color: Color(0xFF2F80ED)),
  LedgerCat(key: 'drink',     label: '咖啡饮品', iconCp: 0xEF0E, color: Color(0xFF9A6A4F)),
  LedgerCat(key: 'food',      label: '餐饮',     iconCp: 0xEEFF, color: Color(0xFFF07A2B)),
  // ── 欠款侧 ──
  LedgerCat(key: 'debt-other',    label: '其他',     iconCp: 0xEB67, color: Color(0xFF8E8E93)),
  LedgerCat(key: 'debt-person',   label: '借的钱',   iconCp: 0xF7CD, color: Color(0xFFF07A2B)),
  LedgerCat(key: 'debt-loan',     label: '贷款',     iconCp: 0xEBE2, color: Color(0xFF0E9AA0)),
  LedgerCat(key: 'debt-consumer', label: '花呗白条', iconCp: 0xF5F8, color: Color(0xFFE0457B)),
  LedgerCat(key: 'debt-card',     label: '信用卡',   iconCp: 0xEA84, color: Color(0xFF4F5BD5)),
  // ── 系统 ──
  LedgerCat(key: 'repay',    label: '还款', iconCp: 0xFD32, color: Color(0xFF6A5ACD)),
  LedgerCat(key: 'transfer', label: '转账', iconCp: 0xF1F4, color: Color(0xFF5B6B8C)),
];

/// 按 key 索引
final Map<String, LedgerCat> kCatByKey = {
  for (final c in kLedgerCats) c.key: c,
};

LedgerCat? catByKey(String k) => kCatByKey[k];

// ─────────────────────────────────────────────────────────────
// Merchant（商户）—— 原版 18 个，字段 0x8 key / 0xc 名称 / 0x10 品牌
// ─────────────────────────────────────────────────────────────
class Merchant {
  final String key;
  final String name;
  final String brand;

  const Merchant({required this.key, required this.name, required this.brand});
}

const kMerchants = <Merchant>[
  Merchant(key: 'maoyan',       name: '猫眼',         brand: 'fun'),
  Merchant(key: 'samsclub',     name: '山姆会员商店',  brand: 'daily'),
  Merchant(key: 'hema',         name: '盒马',         brand: 'daily'),
  Merchant(key: 'pinduoduo',    name: '拼多多',       brand: 'shopping'),
  Merchant(key: 'jd',           name: '京东',         brand: 'shopping'),
  Merchant(key: 'taobao',       name: '淘宝',         brand: 'shopping'),
  Merchant(key: 'ctrip',        name: '携程旅行',      brand: 'travel'),
  Merchant(key: 'railway12306', name: '铁路12306',    brand: 'travel'),
  Merchant(key: 'didi',         name: '滴滴出行',      brand: 'transport'),
  Merchant(key: 'mixue',        name: '蜜雪冰城',      brand: 'drink'),
  Merchant(key: 'heytea',       name: '喜茶',         brand: 'drink'),
  Merchant(key: 'starbucks',    name: '星巴克',        brand: 'drink'),
  Merchant(key: 'luckin',       name: '瑞幸咖啡',      brand: 'drink'),
  Merchant(key: 'haidilao',     name: '海底捞',        brand: 'food'),
  Merchant(key: 'kfc',          name: '肯德基',        brand: 'food'),
  Merchant(key: 'mcdonalds',    name: '麦当劳',        brand: 'food'),
  Merchant(key: 'eleme',        name: '饿了么',        brand: 'food'),
  Merchant(key: 'meituan',      name: '美团',         brand: 'food'),
];

// ─────────────────────────────────────────────────────────────
// Category（订阅分类）—— 原版 12 个
// ─────────────────────────────────────────────────────────────
class SubCategory {
  final String key;
  final String label;
  final Color color;

  const SubCategory({required this.key, required this.label, required this.color});
}

const kSubCategories = <SubCategory>[
  SubCategory(key: 'other',    label: '其他',         color: Color(0xFF8E8E93)),
  SubCategory(key: 'learning', label: '学习',         color: Color(0xFF59B32C)),
  SubCategory(key: 'tools',    label: '效率',         color: Color(0xFFE3A21A)),
  SubCategory(key: 'social',   label: '社交',         color: Color(0xFF8C6BE0)),
  SubCategory(key: 'telecom',  label: '通讯',         color: Color(0xFF00A3C4)),
  SubCategory(key: 'net',      label: '服务器与代理',  color: Color(0xFF0F8A80)),
  SubCategory(key: 'cloud',    label: '云与存储',      color: Color(0xFF2E8FE6)),
  SubCategory(key: 'game',     label: '游戏',         color: Color(0xFFC04FD8)),
  SubCategory(key: 'music',    label: '音乐',         color: Color(0xFF1DA858)),
  SubCategory(key: 'video',    label: '视频',         color: Color(0xFFE0475B)),
  SubCategory(key: 'dev',      label: '开发',         color: Color(0xFF4B5BD6)),
  SubCategory(key: 'ai',       label: 'AI 工具',      color: Color(0xFFD9774F)),
];

// ─────────────────────────────────────────────────────────────
// Currency（币种）—— 原版 13 个，字段 0x8 code / 0xc 符号 / 0x10 名称 / 0x14 小数位 / 0x1c 是否加密
// ─────────────────────────────────────────────────────────────
class Currency {
  final String code;
  final String symbol;
  final String name;
  final int decimals;
  final bool isCrypto;

  const Currency({
    required this.code,
    required this.symbol,
    required this.name,
    required this.decimals,
    required this.isCrypto,
  });
}

const kCurrencies = <Currency>[
  Currency(code: 'BNB',  symbol: 'BNB',  name: '币安币',   decimals: 4, isCrypto: true),
  Currency(code: 'SOL',  symbol: 'SOL',  name: 'Solana',  decimals: 4, isCrypto: true),
  Currency(code: 'ETH',  symbol: 'ETH',  name: '以太坊',   decimals: 6, isCrypto: true),
  Currency(code: 'BTC',  symbol: 'BTC',  name: '比特币',   decimals: 8, isCrypto: true),
  Currency(code: 'USDC', symbol: 'USDC', name: 'USD Coin', decimals: 2, isCrypto: true),
  Currency(code: 'USDT', symbol: 'USDT', name: '泰达币',   decimals: 2, isCrypto: true),
  Currency(code: 'TRY',  symbol: '₺',    name: '土耳其里拉', decimals: 2, isCrypto: false),
  Currency(code: 'JPY',  symbol: 'JP¥',  name: '日元',     decimals: 0, isCrypto: false),
  Currency(code: 'HKD',  symbol: 'HK\$',  name: '港币',     decimals: 2, isCrypto: false),
  Currency(code: 'GBP',  symbol: '£',    name: '英镑',     decimals: 2, isCrypto: false),
  Currency(code: 'EUR',  symbol: '€',    name: '欧元',     decimals: 2, isCrypto: false),
  Currency(code: 'USD',  symbol: '\$',    name: '美元',     decimals: 2, isCrypto: false),
  Currency(code: 'CNY',  symbol: '¥',    name: '人民币',   decimals: 2, isCrypto: false),
];

final Map<String, Currency> kCurrencyByCode = {
  for (final c in kCurrencies) c.code: c,
};