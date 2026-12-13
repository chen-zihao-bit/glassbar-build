# HANDOVER · 存根液态玻璃 + UI 全量复刻

生成：2026-12-13 · 天罚
**这份文档自包含，转给任何 AI 或人，读完即可接手，不需要问我。**

---

## 0. 一句话现状

`com.cungen.cungen`（应用名「存根」v0.8.1 / code 2015）已完整解剖，真值全挖到手，Flutter 复刻工程
`glassbar_src` 能构建出 APK（5130 行，analyze 零 error 零 warning），但**视觉还原度被用户否决过两次**。
最后一次尝试：已把原版 SPIR-V 反编译出的 GLSL 逐行等价重写（`liquid_glass_v2.glsl`），**尚未接入跑通**。

---

## 1. ★ 本轮最重要的技术定论（不要再猜）

### 为什么「存根」在 Android 10 能跑玻璃，而 Kyant0 的官方 demo 不能

**两者走的是完全不同的技术路线，跟实现水平无关。**

| | 存根（能跑） | Kyant0 backdrop（不能跑） |
|---|---|---|
| 路径 | Flutter `FragmentProgram.fromAsset` + `ui.ImageFilter.shader()` 包 `BackdropFilter` | Android `RenderEffect` + **AGSL** runtime shader |
| shader 谁编译 | **构建期**编译进 APK（SPIR-V），运行时 Impeller/Skia 交给 GPU | **运行时**由 Android 系统的 RenderEngine 编译 |
| 系统门槛 | 有 **OpenGL ES 3.0** 即可（Android 5.0+） | **需要 Android 13+ / SDK 33-34+**，AGSL 编译器 |
| 本机 Android 10 | ✅ 能跑 | ❌ 系统层根本没有 AGSL，必然黑屏 |

**结论：官方 demo 在 Android 10 黑屏不是 bug，是硬门槛。存根能跑是因为它自带 shader，跟系统版本无关。**

### 复刻必须走的路

**必须走 Flutter fragment shader 路线**（`FragmentProgram` + `ImageFilter.shader`），
任何依赖 `RenderEffect` / AGSL / Kyant0 `drawBackdrop` 的方案在 SDK<34 一律作废。

### 排除一个错误猜测

曾经有人（另一个 AI）推测原版用的是 pub.dev 的 `liquid_glass_widgets`。**证据否定：**

1. 原版是**单个自绘 shader**（`assets/shaders/liquid_glass.frag`，26,792 B SPIR-V，
   `main` 函数名 `liquid_glass_fragment_main`，17 个 uniform），不是组件库的 `GlassTabBar`。
2. 常量池 `pp.txt`（1.95MB）grep `perfecto` / `Ninito` 各 **0 次**；`pub.dev/packages/perfecto` **404**。
   → 它们不是 Dart 包，是**字体名和原生/工具链许可**，许可页会合并所有 transitive LICENSE。
3. 真实的 Dart 依赖清单（从 `pp.txt` grep `package:` URI 统计）：
```
1000  package:flutter/
 980  package:cungen/          ← 自家代码，玻璃也在这
 523  package:material_ui/     ← Flutter 3.50 拆分后的官方包
 131  package:material_color_utilities/
  58  package:cupertino_ui/
  25  package:jni/   21 intl   15 source_span   13 http
   6  flutter_local_notifications   5 collection   4 http_parser
   3 listen   2 path   2 flutter_localizations   1 ffi   1 characters
```
`icu 558 / harfbuzz 144 / glslang 100 / libjpeg-turbo 92 / angle 59 / dawn` 这些许可条目全部来自
**Flutter SDK 自带**，不能用来反推业务依赖。

---

## 2. 素材清单（全部路径，直接可用）

### 2.1 原版解包产物
```
/sdcard/Download/cungen_source_recon/
├── blutter_out/pp.txt          1.95 MB  常量池：1204 条中文文案、全部常量、8 个 LiquidStyle、4 个 TabItem
├── blutter_out/objs.txt        842 KB   7871 个 const 实例：29 LedgerCat / 18 Merchant / 12 SubCategory / 13 Currency …
├── rebuilt_src/                6140 行 62 文件  ★只有骨架，类名/字段/方法签名/地址，方法体是空的
├── flutter_assets/assets/fonts/        9 个 ttf（见下）
└── flutter_assets/shaders/
    ├── liquid_glass.frag       26,792 B  ★原件 SPIR-V 二进制，唯一真值
    ├── water.frag              69,568 B
    ├── stretch_effect.frag     17,616 B
    └── ink_sparkle.frag        21,784 B
```

### 2.2 复刻工程
```
/storage/emulated/0/工作沙箱/glassbar_src/
├── lib/
│   ├── main.dart               497 行  CungenApp + HomeShell + 搜索面板
│   ├── style.dart              240 行  LiquidStyle 8 预设 + TabItem + BarMetrics
│   ├── glass.dart              232 行  LiquidGlass（shader 宿主）+ OuterShadow
│   ├── tab_bar.dart            474 行  FloatingTabBar + Spring1D + _Capsule + _SearchBlock
│   ├── widgets_common.dart     255 行  Palette / fmtMoney / CatAvatar / MoneyText / GlassCard / EmptyHint
│   ├── data/
│   │   ├── catalog.dart        168 行  29 分类 + 18 商户 + 12 订阅类 + 13 币种（原版真值）
│   │   ├── models.dart         145 行  Txn / PaymentMethod / Debt / Subscription / AppSettings
│   │   └── seed.dart           183 行  种子数据 + summarize / groupByDay / statsByCat
│   └── screens/
│       ├── overview.dart       843 行  概览（_RulerPainter 刻度尺 + _Fan 扇形卡组）
│       ├── calendar.dart       494 行  月历网格 + 当日明细
│       ├── report.dart         777 行  预算环 / 收支双柱 / 分类占比 / 建议卡
│       └── wallet.dart         839 行  账户分组 / 欠款 / 订阅
├── assets/
│   ├── shaders/
│   │   ├── liquid_glass.frag             4,113 B  ← 当前在用的（旧版，简化过）
│   │   ├── liquid_glass_v1_old.frag      4,113 B  ← 备份
│   │   ├── liquid_glass_v2.glsl          8,567 B  ★逐行等价原版，还没接上
│   │   ├── liquid_glass_raw_300es.glsl   5,263 B  ★原件反编译文本，不许删
│   │   ├── liquid_glass_clean.glsl       3,806 B
│   │   ├── liquid_glass_impeller_orig.glsl.txt  3,806 B
│   │   ├── water.frag / stretch_effect.frag / ink_sparkle.frag
│   ├── fonts/     Tabler.ttf 48,156 B + MiSans×4 + Nunito×4
│   └── icons/cover.jpg                    3000×3000 图标源图
├── android/       完整壳 + 五档 mipmap
├── pubspec.yaml
└── HANDOVER.md    旧版交接（已被本文件取代）
```

### 2.3 量测与工具脚本
```
/storage/emulated/0/工作沙箱/_probe/
├── push.py        全量推 GitHub（Git Data API，已修好删除逻辑）
├── put.py         单文件快更（Contents API）
├── lg.py <run_id> 取 Action job 日志（NoRedirect 拿 302 再裸开签名 URL）
├── dl.py          下载 artifact（旧版，会 403）
├── dl2.py         带断点续传（但只取一次签名直链 → 会 403）
├── dl3.py         单实例锁 + 断点续传（同样 403 问题）
├── doubles.txt    643 个 double 值
├── insets.txt     3548 行 EdgeInsets
├── style_vals.txt 319 行
├── strings_cn.txt 1204 条中文文案 ★界面全部文案
├── tabcluster.txt 84 行（底栏常量簇）
├── data_tables.txt 691 行（LedgerCat 等完整字段）
├── objs_detail.txt 等
└── scan.py / scan2.py / checkdollar.py 代码体检脚本
```

### 2.4 原版截图（几何真值来源）
```
/storage/emulated/0/工作沙箱/shots/
orig_full.jpg / orig_bar_crop.jpg / tab0_today / tab1_calendar / tab2_report
tab3_wallet_a / tab3_wallet_b / press_a / press_b / bar_zoom / my_a / my_b
全部 720×1600，density 2.0
```

### 2.5 构建产物
```
/storage/emulated/0/工作沙箱/glassbar_apk/
├── android-apk-0.0.0-18.zip   旧版
└── android-apk-0.0.0-24.zip   ★成功构建但下载被 403 卡住（见第 8 节）

/sdcard/Download/g24/                     解包后的 -24 产物
├── app-arm64-v8a-release.apk  25,583,744 B  md5 0a73fa5dea592adbecb67781503f1eb4
├── app-armeabi-v7a-release.apk
└── app-x86_64-release.apk
```
**这个包已经装机过一次**（当时 shader 修复和扇形修复都在，但玻璃仍不好看）。

---

## 3. 底栏几何真值（720×1600 / density 2.0 / 1dp = 2px）

逐像素扫描 5 张截图交叉验证，全部落在 `style.dart::BarMetrics`：

| 项 | px | dp |
|---|---|---|
| 玻璃上缘 y | 1447 | — |
| 玻璃高 | 153 | 76.5 |
| 左边距 | 29 | 14.5 |
| 左胶囊宽 | 327 | 163.5 |
| **中间缝** | **9** | **4.5** |
| 右块宽 | 326 | 163 |
| 圆角 | 高/2 | 38.25 |
| **选中 pill 宽（=327/4）** | **81.75** | 40.875 |
| pill 高 | 122 | 61 |
| tab 中心间距 | 123.7 | 61.85 |
| 图标 | 42 | 21 |
| 文字 | 21 | 10.5 |

**两条被推翻的早期结论（不要再犯）：**
- ❌ 右侧是正圆搜索球 → ✅ **右块也是胶囊**，与左块同高同形
- ❌ 缝 8px → ✅ **缝 9px**（x 356–363 暗带 lum 25–30，两侧 243 为边缘高光）

**左胶囊是 `Expanded` 撑满**（`SizedBox@395f21` = `w:inf,h:inf` 是铁证），
所以「327」这个数**源码里不存在**，是运行时分配结果。

---

## 4. LiquidStyle 8 个预设（对象池真值）

`style.dart` 里全部落地：

| 常量 | radius | blur | bezel | magnify | disp | sat | tint | 用途 |
|---|---|---|---|---|---|---|---|---|
| `floatingBar` @3819b1 | 14 | 9 | 0.20 | 1.24 | 0 | 1.12 | #0FFFFF | **底栏主预设** |
| `s_381a01` | 18 | 13 | 0.15 | 1.00 | 3 | 1.35 | #38FFFF | 右块；rimColor = ARGB(36,128,32,32) 偏红 |
| `s_381871` | 16 | 11 | 0.35 | — | 2.5 | 1.20 | | |
| `s_3818c1` | 14 | 10 | 0.10 | — | 10 | 1.40 | | 色散版 |
| `s_381911` | 9 | 5.5 | | | | | | |
| `s_381961` | 26 | 18 | | | 9 | | | |
| `s_381a51` | 11 | 7 | | | | | | |
| `s_381aa1` | 11 | 6 | | | 4 | | | |

铁证：`[pp+0x1bf78]` 紧跟 `[pp+0x1bf68] List<TabItem>(4)`。

**TabItem 4 个（Tabler 字体）**：概览 0xEF40 / 日历 0xFD2F / 报告 0xEA59 / 钱包 0xEB75

---

## 5. GLSL 算法（原件 120 行，逐行解读）

原件路径：`glassbar_src/assets/shaders/liquid_glass_raw_300es.glsl`（5,263 B 文本版）

**uniform 声明顺序（重要，`uTexture` 在第二位）**
```glsl
uniform highp vec2      uSize;
uniform highp sampler2D uTexture;   // ← 第二位，Flutter 会自动绑定背后纹理
uniform highp vec4      uRect;
uniform highp float     uRadius;
uniform highp float     uDebug;
uniform highp float     uBezel;
uniform highp float     uRefract;
uniform highp float     uMagnify;
uniform highp float     uDisp;
uniform highp float     uSat;
uniform highp vec4      uTint;
uniform highp float     uDark;
uniform highp vec2      uLight;
uniform highp float     uDpr;
uniform highp float     uRim;
```

**算法十步（原件变量编号 → 语义）**

1. `_90 = uRect.zw*0.5` 半尺寸；`_99 = fragCoord - (uRect.xy+_90)` 局部坐标
2. `_477` = 圆角矩形 SDF：`(abs(p)-halfB+r)` 取 `min(max(q.x,q.y),0)+length(max(q,0))-r`
3. `_483 = uSize - 0.5`；`_486 = clamp(fragCoord,0.5,_483)/uSize`，**y 翻转**
4. `_493 = texture(uTexture,_486)` —— SDF 外（`_477>1`）直接输出原图
5. SDF 内：四点差分求梯度（±0.75px）→ `_193` 梯度 → `_196` 长度 →
   `_693` 归一化法线（长度 < 1e-5 时退化为 `(0,-1)`）
6. `_214 = -sdf` 深度；`_223 = 1 - clamp(depth,0,uBezel)/max(uBezel,1)`；
   `_231 = 1 - sqrt(max(1-bez²,0))` 弧面剖面
7. `_239 = (-normal * uRefract) * arc` 折射偏移；
   `_249 = p/max(uMagnify,0.01) - p` 放大偏移
8. `_258 = uDisp*(0.35+0.65*arc)`；`_283 = _258*0.04`
   - 中心采样 `_590` → `_597`，`alpha=_597.w`
   - R 通道 `_606`：`refrOff*(1+_258) + magOff*(1+_283)`
   - B 通道 `_622`：`refrOff*(1-_258) + magOff*(1-_283)`
   - `_699 = vec4(R.r, C.g, B.b, alpha)` 色散合成
9. 饱和度 `_324 = mix(vec3(luma), rgb, uSat)`，luma 权重 `0.2126/0.7152/0.0722`
10. tint `_342 = mix(sat, uTint.xyz*alpha, uTint.w)`；
    内缘提亮 `_367 = tinted + (1.0*pow(bez,3)*mix(0.10,0.05,uDark))*alpha`；
    双层边缘光：
    - 窄：`(1-smoothstep(0,1.6*uDpr,depth)) * ((0.22+0.78*pow(ndl,1.4)) + 0.42*pow(max(-ndl,0),2)) * mix(0.62,0.40,uDark)`
    - 宽：`(1-smoothstep(0,5.0*uDpr,depth)) * pow(ndl,2) * mix(0.16,0.08,uDark)`
    - `_443 = lit + (1.0 * (uRim*(窄+宽)) * alpha)`

**注意：SDF 外部（`_477 > 1.0`）不是透明，而是直接吐原图 `_493`。**
所以玻璃区域必须靠 `ClipRRect` 裁形——shader 自己不做裁剪。

---

## 6. 下一步要做的（按优先级）

### ★ 第一步：把 `liquid_glass_v2.glsl` 接上并跑通

已经写好 `assets/shaders/liquid_glass_v2.glsl`（8,567 B，179 行），与原件的**唯一差别**是入口：
- 原件：`in highp vec2 _fragCoord;` + `void main()`（缺左花括号，反编译产物）
- v2：`FlutterFragCoord().xy` + `void main() {`

**接入步骤：**
1. `pubspec.yaml` 的 `shaders:` 段改成该文件（Flutter 只认 `.frag` 后缀，需改名或调整）
2. `glass.dart` 的 uniform 写入**严格按新顺序**（`uTexture` 不占 slot，所以从 0 开始仍然是
   `uSize(0,1) uRect(2..5) uRadius(6) uDebug(7) uBezel(8) uRefract(9) uMagnify(10) uDisp(11)
   uSat(12) uTint(13..16) uDark(17) uLight(18,19) uDpr(20) uRim(21)`）
3. **所有尺寸类 uniform 必须乘 dpr**（`FlutterFragCoord()` 是物理像素，`LayoutBuilder` 是逻辑像素）
4. 先设 `uDebug = 1.0` 跑一次——屏幕上应出现**红蓝格 + 形状轮廓**。看到格子 = shader 通了。
   再把 `uDebug` 改 0 看正式效果。

### 第二步：验证 Impeller vs Skia
Android 10 上 Flutter 可能走 Skia 而非 Impeller。Skia 的 runtime effect 对 `sampler2D`
支持有坑。若 shader 完全没效果，用 `flutter run --enable-impeller` / `--no-enable-impeller` 分别测。

### 第三步：剩余待补
1. `Spring1D` 真值：池里有 `1.2 / -0.12 / 3.12` 三个裸 double，阻尼比反推 ζ≈0.019
   （几乎无阻尼，不像底栏）。两档并存，`kSpringSource` 切换，默认 `tuned`（ζ≈0.85）。
2. pill 精确高度 122px：需深色模式截图才能定死。
3. `OuterShadow` 的 blur/offset 数值：color 已定（ARGB(36,128,32,32)），数值没挖到。
4. `_Fan` 扇形卡组拖拽角度参数：结构有（存 `(double,Widget)` 二元组再排序），角度没挖到。
5. **「记一笔」底部面板**：原版结构未还原，当前只是插一笔 + SnackBar。

---

## 7. 构建流水线（已打通）

```
GitHub 用户：chen-zihao-bit
Token：见 04_FAILURE_LOG.md（本文件不明写，避免被 secret scanning 拦）
仓库：chen-zihao-bit/glassbar-build
     带模板自带的 android-build.yml + ios-build.yml，不可改
     Token 只有 repo scope，没有 workflow scope
     要新 workflow 只能用 "Use this template" API 从
     hoangnd107/flutter-app-template 生成新仓库
```

**工具链真值**：Flutter 3.50.3 / Dart 3.14.3 / Gradle 9.5.0 / AGP 9.3.1 /
KGP 2.4.20 / NDK 28.2.13676358 / compileSdk 36 / minSdk 24

**命令**
```bash
cd '/storage/emulated/0/工作沙箱/_probe' && python3 push.py
# 等 3 分钟后查：
curl -s -H "Authorization: token $T" \
 'https://api.github.com/repos/chen-zihao-bit/glassbar-build/actions/runs?per_page=2'
python3 lg.py <run_id>     # 看日志
```

**`flutter analyze` 对 warning 和 info 都返回非零** —— 必须零 warning 才能过。

### ★ artifact 下载的正确姿势（本机实测）

GitHub artifact 的签名直链 **1 分钟就过期**，断点续传必然 403。终端链路只 ~8KB/s，48MB 下不完。

**用 `download_file` 工具，带三个 header，一次拉完（实测 48MB 秒下）：**
```
url:         https://api.github.com/repos/chen-zihao-bit/glassbar-build/actions/artifacts/<artifact_id>/zip
destination: /sdcard/Download/glass.zip
headers:     {"Authorization":"token <TOKEN>","Accept":"application/vnd.github+json","User-Agent":"gb"}
```
取 artifact_id：
```bash
curl -s -H "Authorization: token $T" \
 'https://api.github.com/repos/chen-zihao-bit/glassbar-build/actions/runs/<run_id>/artifacts'
```

**装包路径**：`install_app` 不认 `/sdcard` 路径，必须先
`cp` 到 `/data/user/0/com.ai.assistance.operit/files/` 再装。

---

## 8. 已踩过的坑（完整表）

| 坑 | 症状 | 解法 |
|---|---|---|
| Dart 单引号里裸 `$` | `Expected an identifier` | 转义 `\$`（catalog 的 `'HK$'`、`'$'` 踩过） |
| `IconData(cp)` 在 const 上下文 | `non_const_argument_for_const_parameter` warning → analyze 失败 | 用 `Text(String.fromCharCode(cp))` |
| SAF 不支持 `.dart` 扩展名 | `Unsupported file extension` | 先写 `.txt` 再 `mv` |
| heredoc 在 super_admin 终端被吃 | 输出丢失/脚本被改坏 | **一律 create_file 落盘再执行** |
| `push.py` 删除逻辑失效 | 旧文件 `lib/liquid_glass.dart`/`spring.dart` 留在仓库，抢同名符号 → `ambiguous_import`，报 `'Text' is defined in ...` | 建树时必须带 `{'sha': None}` 才是真删除 |
| 编辑时括号粘连 | 出现 `}Text(` 这种合并行 → `'Text' isn't a class` | 落盘后跑括号平衡检查 |
| token 明文写进 md | GitHub secret scanning 422 拒绝推送 | 文档里打码 |
| shader 同时进 `assets:` 与 `shaders:` | 构建报错 | 只放 `shaders:` |
| `math.max(0, x)` 返回 num | 不能赋 double | 写 `math.max(0.0, x)` |
| `_fragCoord` 当入口 | 编译失败 | `#include <flutter/runtime_effect.glsl>` + `FlutterFragCoord()` |
| uniform 用逻辑像素 | 玻璃纹理错位 2 倍 | 全部尺寸类 uniform 乘 dpr |
| 两个 dl 进程同时写同一文件 | zip 损坏 `bad zipfile offset` | 单实例锁 `/tmp/dl.lock` |
| `wwawp.lanzouu.com` 全系 | `code=000` 秒断，连 download_file 也 `Connection closed by peer` | 本机代理规则未覆盖，只能浏览器手动下 |
| Shizuku 周期性掉线 | `shell` / 默认文件工具全失效 | 改走 `super_admin:terminal`（proot，独立通道） |

---

## 9. 素材真值速查（可直接抄代码）

### 29 个 LedgerCat（key / 中文 / Tabler codepoint / 色值）
```
otherin 其他 0xEA95 #8E8E93   refund 退款 0xEDFC #64748B
redpacket 红包 0xF3AA #E5484D  invest 理财 0xEB43 #8B5CF6
side 兼职 0xEA46 #0EA5E9      bonus 奖金 0xEB45 #E59E0B
salary 工资 0xEA55 #16A34A
other 其他 0xEA95 #8E8E93     sport 运动 0xEC28 #5E9E1A
travel 旅行 0xEB6F #0EA5E9    social 人情 0xEB68 #E8467C
learning 学习 0xECF7 #0891B2  health 医疗 0xEF5F #E5484D
telecom 通讯 0xEA8A #4F6BED   digital 订阅 0xEBB6 #D9774F
fun 娱乐 0xEAFA #8B5CF6       housing 居住 0xEAC1 #0E9AA0
daily 日用 0xEBE1 #1F9D63     shopping 购物 0xF5F8 #E0457B
transport 交通 0xEBE4 #2F80ED drink 咖啡饮品 0xEF0E #9A6A4F
food 餐饮 0xEEFF #F07A2B
debt-other 其他 0xEB67 #8E8E93        debt-person 借的钱 0xF7CD #F07A2B
debt-loan 贷款 0xEBE2 #0E9AA0         debt-consumer 花呗白条 0xF5F8 #E0457B
debt-card 信用卡 0xEA84 #4F5BD5
repay 还款 0xFD32 #6A5ACD      transfer 转账 0xF1F4 #5B6B8C
```

### 12 个订阅分类
```
other 其他 #8E8E93      learning 学习 #59B32C   tools 效率 #E3A21A
social 社交 #8C6BE0     telecom 通讯 #00A3C4    net 服务器与代理 #0F8A80
cloud 云与存储 #2E8FE6  game 游戏 #C04FD8       music 音乐 #1DA858
video 视频 #E0475B      dev 开发 #4B5BD6        ai AI 工具 #D9774F
```

### 13 个 Currency
```
BNB 4位 / SOL 4位 / ETH 6位 / BTC 8位 / USDC 2位 / USDT 2位   （isCrypto=true）
TRY ₺ / JPY JP¥(0位) / HKD HK$ / GBP £ / EUR € / USD $ / CNY ¥ （isCrypto=false）
```

### 18 个 Merchant
```
maoyan 猫眼(fun)   samsclub 山姆会员商店(daily)  hema 盒马(daily)
pinduoduo 拼多多   jd 京东      taobao 淘宝        （以上 shopping）
ctrip 携程旅行     railway12306 铁路12306          （travel）
didi 滴滴出行                                        （transport）
mixue 蜜雪冰城  heytea 喜茶  starbucks 星巴克  luckin 瑞幸咖啡  （drink）
haidilao 海底捞  kfc 肯德基  mcdonalds 麦当劳  eleme 饿了么  meituan 美团 （food）
```

### 字体
```
Tabler.ttf      48,156 B  md5 a4d01be481db5fbd9b5a4aca5e187716
MiSans-Regular/Medium/Semibold/Bold   各约 1.69 MB
Nunito-600/700/800/900                各约 132 KB
```
Tabler 的 4 个 codepoint 在 cmap format4 的 seg 10/51/90/120 逐条命中。

### 模型层字段（快照实锚）
```
Txn            cid 1513 size 0x4c
PaymentMethod  cid 1518 size 0x4c  (off_8 id / c name / 10 kind / 14 brand /
                                    18 balance / 1c currency / 24 last4 / 28 limit / 38 hidden)
Debt           cid 1517 size 0x38
Subscription   cid 1519 size 0x4c
AppSettings    cid 1514 size 0x5c（17 字段）
枚举 TxnType / DebtKind / MethodKind / SubStatus  cid 4335–4338
```

### 概览屏原版结构（cid 实锚）
```
_RulerPainter  cid 1268 size 0x24  static Map<String,TextPainter> _cache @0x868
_Fan           cid 2757 size 0x24  closure int compare((double,Widget),(double,Widget))
_Header        cid 2758 size 0x18
_OverviewScreenState cid 3344 size 0x5c  late final AnimationController _pos @0x1c
  方法：_record / _fanStart / _fanUpdate / _fanEnd / _openFront /
        _rulerUpdate / _rulerEnd / _onFocus / _onPos（共 20 个闭包）
```

### Shell 与路由
```
ui/shell.dart   HomeShell cid 2957 / _HomeShellState cid 3437 size 0x34
                static late final ValueNotifier<int> shellTab @0x588
                _select(int) / _onExternalTab() / dispose()
ui/routes.dart  static late final GlobalKey<NavigatorState> appNavigator @0xba8
                static late final ValueNotifier<DateTime?> overviewFocus @0xba4
main.dart       _CungenAppState cid 3443 size 0x3c
                late final AnimationController _fade @0x2c
                late String _theme @0x20   late bool _hideAll @0x1c
```

---

## 10. 核心认知（给接手方最重要的一句话）

**blutter 只还原结构，不还原逻辑。**

| 层 | 内容 | 有没有 |
|---|---|---|
| 常量池 `pp.txt` | 字符串、数字、类名、字段名、方法签名 | ✅ 全有 |
| 对象池 `objs.txt` | 所有 const 实例的字段值 | ✅ 全有 |
| 骨架 `rebuilt_src/` | 类结构、字段、方法签名、地址 | ✅ 全有 |
| **方法体** | 函数内部逻辑、布局计算、动画曲线 | ❌ **永久缺失**（三轮 OOM 全灭） |

所以「327px」这种数**源码里根本不存在**，它是 `Expanded` 运行时分配的结果。

**池子给参数，截图给布局，缺一不可。**
上一手之所以翻车，是因为只有池子没有截图，只能瞎猜布局。
再上一手（这次）翻车，是因为**先猜了布局，后挖池子**——顺序反了。

---

## 11. 应用身份

| | 原版 | 复刻 |
|---|---|---|
| 包名 | `com.cungen.cungen` | `com.cungen.glassbar` |
| 应用名 | 存根 | 存根（已改） |
| 版本 | 0.8.1 / 2015 | 1.0.0+26 |
| 架构 | Flutter Release AOT，Dart 3.14.0 compressed-pointers，arm64-v8a only，无壳无混淆 | Flutter 3.50.3 |
| libapp.so | 7,341,016 B | — |
| minSdk / targetSdk | 24 / 36 | 24 / 36 |

两者签名不同，**不可共存**，但可以对照验证。原版仍可运行（许可页可见）。

---

## 12. 一句话交接

**shader 原件在 `assets/shaders/liquid_glass_raw_300es.glsl`，等价重写在 `liquid_glass_v2.glsl`，
接上并按 dpr 喂 uniform 就行。所有真值都在 `_probe/` 里，别猜。**
