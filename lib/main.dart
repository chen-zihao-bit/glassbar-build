// main.dart —— 按原版 lib/main.dart + ui/shell.dart 还原
//
// 原版类（快照实证）：
//   CungenApp extends StatefulWidget (cid 3441)
//   _CungenAppState (cid 3443)  late final AnimationController _fade @0x2c
//                               late String _theme @0x20  late bool _hideAll @0x1c
//   HomeShell extends StatefulWidget (cid 2957)
//   _HomeShellState (cid 3437)  static late final ValueNotifier<int> shellTab @0x588
//                               _select(int) / _onExternalTab() / dispose()
//
// 复刻取舍：
//   底栏选中由 FloatingTabBar 的 Spring1D 弹簧驱动；
//   页面切换用 AnimatedSwitcher + 轻微位移，跟原版 _fade 的意图一致。
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'data/models.dart';
import 'data/seed.dart';
import 'screens/calendar.dart';
import 'screens/overview.dart';
import 'screens/report.dart';
import 'screens/wallet.dart';
import 'style.dart';
import 'tab_bar.dart';
import 'widgets_common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF08080A),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const CungenApp());
}

// ─────────────────────────────────────────────────────────────
// 应用根
// ─────────────────────────────────────────────────────────────
class CungenApp extends StatefulWidget {
  const CungenApp({super.key});

  @override
  State<CungenApp> createState() => _CungenAppState();
}

class _CungenAppState extends State<CungenApp>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fade = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    )..forward();
    _fadeAnim = CurvedAnimation(parent: _fade, curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '存根',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Palette.bg,
        colorScheme: const ColorScheme.dark(
          primary: Palette.accent,
          surface: Palette.surface,
          onSurface: Palette.text,
        ),
        fontFamily: 'MiSans',
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: {
            TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          },
        ),
      ),
      home: FadeTransition(
        opacity: _fadeAnim,
        child: const HomeShell(),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 原版 ui/shell.dart —— HomeShell
// 原版有 `static late final ValueNotifier<int> shellTab @0x588`
// 复刻保留同名单例，供外部跳转复用
// ─────────────────────────────────────────────────────────────
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  static final ValueNotifier<int> shellTab = ValueNotifier<int>(0);

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _tab;

  // 本地数据（原版走 provider/仓库，这里用种子数据顶上）
  final List<Txn> _txns = List<Txn>.from(kSeedTxns);
  final List<PaymentMethod> _methods = List<PaymentMethod>.from(kSeedMethods);
  final List<Debt> _debts = List<Debt>.from(kSeedDebts);
  final List<Subscription> _subs = List<Subscription>.from(kSeedSubs);
  final AppSettings _settings = AppSettings();

  @override
  void initState() {
    super.initState();
    _tab = HomeShell.shellTab.value;
    HomeShell.shellTab.addListener(_onExternalTab);
  }

  @override
  void dispose() {
    HomeShell.shellTab.removeListener(_onExternalTab);
    super.dispose();
  }

  /// 外部（通知、快捷方式）切 tab
  void _onExternalTab() {
    if (!mounted) return;
    final v = HomeShell.shellTab.value;
    if (v != _tab) setState(() => _tab = v);
  }

  void _select(int i) {
    if (i == _tab) return;
    HapticFeedback.selectionClick();
    setState(() => _tab = i);
    HomeShell.shellTab.value = i;
  }

  // 记一笔 —— 原版弹底部记账面板；这里落到「最近一笔 + 提示」
  void _record() {
    HapticFeedback.lightImpact();
    final now = DateTime.now();
    final cat = _pickQuickCat();
    setState(() {
      _txns.insert(
        0,
        Txn(
          id: 'q${now.microsecondsSinceEpoch}',
          type: TxnType.expense,
          amount: 25.0,
          catKey: cat,
          methodId: _methods.isNotEmpty ? _methods.first.id : 'cash',
          date: now,
          note: '随手记',
        ),
      );
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: Palette.surfaceHi,
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 110),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          content: const Text(
            '已记一笔 ¥25.00',
            style: TextStyle(
              fontFamily: 'MiSans',
              fontSize: 13,
              color: Palette.text,
            ),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  String _pickQuickCat() {
    // 原版「随手记」默认走餐饮，没有就落到 other
    return 'food';
  }

  // 搜索 —— 原版进全库搜索页；这里先给个轻量结果页
  void _search() {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => _SearchSheet(txns: _txns),
    );
  }

  Widget _buildBody() {
    switch (_tab) {
      case 0:
        return OverviewScreen(
          txns: _txns,
          methods: _methods,
          onRecord: _record,
          settings: _settings,
        );
      case 1:
        return CalendarScreen(
          txns: _txns,
          onOpenSystemCalendar: () => _select(0),
        );
      case 2:
        return ReportScreen(
          txns: _txns,
          budget: _settings.budget,
          onPickCat: (k) => _select(1),
        );
      case 3:
        return WalletScreen(
          methods: _methods,
          debts: _debts,
          subs: _subs,
          onAddMethod: _noop,
          onAddDebt: _noop,
          onAddSub: _noop,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  void _noop() {
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      backgroundColor: Palette.bg,
      extendBody: true,
      body: Stack(
        children: [
          // 背景微光（原版有一层极淡的色斑，不是纯黑）
          const Positioned.fill(child: _AmbientBackdrop()),

          // 页面
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, anim) {
                return FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.018),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                );
              },
              child: KeyedSubtree(
                key: ValueKey<int>(_tab),
                child: SafeArea(
                  bottom: false,
                  child: _buildBody(),
                ),
              ),
            ),
          ),

          // 底栏
          Positioned(
            left: 0,
            right: 0,
            bottom: bottomInset > 0 ? bottomInset * 0.35 : 10,
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: BarMetrics.sideMargin,
                ),
                child: FloatingTabBar(
                  tabs: kFloatingTabs,
                  index: _tab,
                  onSelect: _select,
                  onSearch: _search,
                  dark: 1.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 背景微光
// ─────────────────────────────────────────────────────────────
class _AmbientBackdrop extends StatelessWidget {
  const _AmbientBackdrop();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(color: Palette.bg),
      child: Stack(
        children: [
          Positioned(
            top: -120,
            left: -60,
            child: _blob(const Color(0xFF14FFFF), 300, 0.055),
          ),
          Positioned(
            top: 180,
            right: -100,
            child: _blob(const Color(0xFF8B5CF6), 340, 0.045),
          ),
          Positioned(
            bottom: 60,
            left: 40,
            child: _blob(const Color(0xFFF07A2B), 280, 0.030),
          ),
        ],
      ),
    );
  }

  Widget _blob(Color c, double size, double alpha) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [c.withValues(alpha: alpha), c.withValues(alpha: 0.0)],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// 搜索面板
// ─────────────────────────────────────────────────────────────
class _SearchSheet extends StatefulWidget {
  const _SearchSheet({required this.txns});

  final List<Txn> txns;

  @override
  State<_SearchSheet> createState() => _SearchSheetState();
}

class _SearchSheetState extends State<_SearchSheet> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final list = _q.isEmpty
        ? const <Txn>[]
        : widget.txns.where((t) {
            final cat = t.catKey;
            final hay = [
              t.note ?? '',
              t.title ?? '',
              t.merchant ?? '',
              cat,
            ].join(' ').toLowerCase();
            return hay.contains(_q.toLowerCase());
          }).toList();

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.72,
        decoration: const BoxDecoration(
          color: Palette.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: Palette.line,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
              child: Container(
                decoration: BoxDecoration(
                  color: Palette.surfaceHi,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Palette.line),
                ),
                child: TextField(
                  autofocus: true,
                  style: const TextStyle(
                    fontFamily: 'MiSans',
                    fontSize: 14,
                    color: Palette.text,
                  ),
                  cursorColor: Palette.accent,
                  decoration: const InputDecoration(
                    hintText: '搜备注、商户、分类',
                    hintStyle: TextStyle(
                      fontFamily: 'MiSans',
                      fontSize: 13,
                      color: Palette.textFaint,
                    ),
                    prefixIcon: Icon(Icons.search_rounded,
                        size: 19, color: Palette.textDim),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 14),
                  ),
                  onChanged: (v) => setState(() => _q = v),
                ),
              ),
            ),
            Expanded(
              child: _q.isEmpty
                  ? const EmptyHint(
                      iconCp: 0xEB1C,
                      title: '输入关键字开始搜索',
                      sub: '备注、商户、分类都能搜',
                    )
                  : list.isEmpty
                      ? const EmptyHint(
                          iconCp: 0xEA95,
                          title: '没有匹配的记录',
                          sub: '换个词试试',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 30),
                          itemCount: list.length,
                          itemBuilder: (_, i) {
                            final t = list[i];
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 7),
                              child: Row(
                                children: [
                                  CatAvatar(catKey: t.catKey, size: 34),
                                  const SizedBox(width: 11),
                                  Expanded(
                                    child: Text(
                                      t.note ?? t.title ?? t.catKey,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontFamily: 'MiSans',
                                        fontSize: 13,
                                        color: Palette.text,
                                      ),
                                    ),
                                  ),
                                  MoneyText(
                                    t.isIncome ? t.amount : -t.amount,
                                    size: 13,
                                    color: t.isIncome
                                        ? Palette.income
                                        : Palette.textDim,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}