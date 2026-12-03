import 'dart:async';
import 'dart:ui' as ui;

import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/providers/douban_service.dart';
import 'package:flauncher/widgets/app_prompts.dart';
import 'package:flauncher/widgets/ensure_visible.dart';
import 'package:flauncher/widgets/category_container_common.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/widgets/app_card_keys.dart';
import 'package:flauncher/widgets/focus_keyboard_listener.dart';
import 'package:flauncher/widgets/shelltv_install_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

/// 首页豆瓣热播影视行：热播电影 / 热播电视剧，各 10 条。
///
/// 版式对齐首页底部的收藏 app 行：半透明黑色圆角面板 + 横向滑动 +
/// 焦点放大；卡片为横版宽卡（左侧竖版海报，右侧片名/年份/评分）。
/// OK / 点击 → 用片名调起 TVBox 快搜；长按 / 菜单键 → 详情面板。
///
/// [fill] 为 true 时（双页首页）按内容自然高度渲染（父列下方有
/// Spacer 吸收余量），海报高 = 时钟卡自然高 − 标题带——运行时量尺
/// 实测，保证海报面板下沿与天气卡下沿齐平、两行海报严格等高，且
/// 任何屏幕高度/字体缩放/天气开关下都不会再溢出（2026-12-03 v3）。
///
/// 2026-11-22 当贝式布局：时钟/天气卡居左，右侧一排 3 张大海报；
/// 下方一排 5 张通栏海报。不显示行标题。[header] 由首页传入
/// （HomeHeader），与本面板第一行同行排布。
class DoubanHotRows extends StatefulWidget {
  final bool enabled;
  final bool fill;
  final FLauncherChannel channel;
  final Widget? header;

  const DoubanHotRows({
    Key? key,
    this.enabled = true,
    this.fill = false,
    this.header,
    required this.channel,
  }) : super(key: key);

  @override
  State<DoubanHotRows> createState() => _DoubanHotRowsState();
}

class _DoubanHotRowsState extends State<DoubanHotRows> {
  /// 时钟卡的自然（未拉伸）高度，首帧后由量尺实测写入。
  double? _headerNaturalH;

  /// 量尺：首帧布局完成后测 header 的自然高。用 getDryLayout 在
  /// 「定宽、高度不限」约束下重算，拿到的是未受 IntrinsicHeight
  /// 拉伸的真实内容高（拉伸后的渲染高会污染测量）。测得后 setState
  /// 触发第二帧按真实卡高排版；一次收敛，之后不再变。
  void _measureHeader() {
    final ctx = _headerKey.currentContext;
    if (ctx == null) return;
    final rb = ctx.findRenderObject();
    if (rb is! RenderBox || !rb.hasSize) return;
    try {
      final h = rb
          .getDryLayout(BoxConstraints(maxWidth: rb.size.width))
          .height;
      if (h.isFinite && h != _headerNaturalH && mounted) {
        setState(() => _headerNaturalH = h);
      }
    } catch (_) {
      // 某些 render object 不支持 dry layout——保持 fallback 值。
    }
  }

  final _headerKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    // 2026-11-23：【首页→热播推荐】开关控制本组件显隐（跨页面切换不重新加载数据）。
    final hotEnabled =
        context.select<SettingsService, bool>((s) => s.showHotRecommendations);
    final child = Consumer<DoubanService>(
      builder: (context, service, _) {
        final hasHot = widget.enabled && hotEnabled && service.hasData;
        if (!hasHot) {
          final built = widget.header ?? const SizedBox.shrink();
          if (!widget.fill) return built;
          // 2026-11-23 修复：热播推荐关闭时若仍 tight fill，纯时钟卡会被
          // Flexible 拉伸变高。纯时钟卡用 loose，剩余空间交给下方 Spacer，
          // 保持原高度。
          return Flexible(
            flex: 2,
            fit: FlexFit.loose,
            child: built,
          );
        }
        final movies = service.movies;
        final tvShows = service.tvShows;
        final top = movies.isNotEmpty ? movies : tvShows;
        final bottom = movies.isNotEmpty ? tvShows : movies;
        final topTitle =
            movies.isNotEmpty ? l.doubanHotMovies : l.doubanHotTvShows;
        final bottomTitle =
            movies.isNotEmpty ? l.doubanHotTvShows : l.doubanHotMovies;

        // 2026-12-03 mbox 1080p 实测：双页首页两行固定 180 高会在
        // Flexible 区溢出 46px（底部黄黑条纹）。fill 时改为按 LayoutBuilder
        // 分到的实际高度反算海报高；非 fill（单页滚动）保持 180。
        Widget rows(double posterH) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // IntrinsicHeight 让时钟卡拉伸到与右侧列（标题+面板）等高：
            // 上沿齐标题、下沿齐面板底。不用 CrossAxisAlignment.stretch，
            // 在 SingleChildScrollView 无界高度下会布局异常。
            // header 为 null（时钟卡被隐藏）时不加间隔，保证电影行与
            // 下方电视剧行面板左边对齐。
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 时钟卡 + 间隔（天气关闭时两者都不渲染，保证电影行
                  // 与下方面板左边对齐）。
                  if (widget.header != null) ...[
                    KeyedSubtree(
                        key: _headerKey, child: widget.header!),
                    const SizedBox(width: 16),
                  ],
                  if (top.isNotEmpty)
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionTitle(context, topTitle),
                          _DoubanPosterStrip(
                              items: top,
                              height: posterH,
                              channel: widget.channel),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            if (bottom.isNotEmpty) ...[
              const SizedBox(height: 10),
              _sectionTitle(context, bottomTitle),
              _DoubanPosterStrip(
                  items: bottom,
                  height: posterH,
                  channel: widget.channel),
            ],
          ],
        );

        if (!widget.fill) return rows(180);
        // 2026-12-03 v3：不再用 tight Flexible 硬卡高度（v1/v2 在 1080p
        // 都溢出画黄条）。改为按内容自然高渲染，父列下方 Spacer 吸收
        // 余量。海报高 = 时钟卡自然高 − 标题带(36) − 面板 padding(16)，
        // 首帧后由量尺实测（_measureHeader）：海报面板下沿与天气卡下沿
        // 齐平，两行海报严格等高；IntrinsicHeight+stretch 兜底吸收常量
        // ±几 px 的误差，对齐关系恒成立。
        if (widget.header != null) {
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _measureHeader());
        }
        final headerH = _headerNaturalH;
        // 首帧兜底取 180（与非 fill 一致，也接近 1080p 实测终态
        // headerH≈232 → 232-52=180），避免首帧 164 → 量尺后跳变造成的
        // 「海报行上移/回弹」观感。
        final posterH = (headerH != null ? headerH - 36 - 16 : 180.0)
            .clamp(120.0, 240.0)
            .toDouble();
        return rows(posterH);
      },
    );
    return child;
  }
}

/// 分类标题，样式仿 app 分类区（titleLarge + 阴影）。
Widget _sectionTitle(BuildContext context, String text) => Padding(
      padding: const EdgeInsets.only(left: 16, bottom: 6),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleLarge!.copyWith(
          shadows: const [
            Shadow(color: Colors.black54, offset: Offset(1, 1), blurRadius: 8),
          ],
        ),
      ),
    );

/// 一排大海报，横向滚动显示全部 10 条（当贝式，可见宽度约 4-5 张）。
/// 结构参照 app 分类：categoryPanel 半透明底 + 圆角 + ListView 横向滚动。
class _DoubanPosterStrip extends StatelessWidget {
  final List<DoubanMedia> items;
  final double height;
  final FLauncherChannel channel;

  const _DoubanPosterStrip({
    required this.items,
    required this.height,
    required this.channel,
  });

  @override
  Widget build(BuildContext context) {
    // 与 app 分类一致：面板两侧不留额外 margin（左/右边界由外层 padding
    // 统一对齐）。
    return categoryPanel(
      SizedBox(
        height: height + 16,
        child: ListView.builder(
          clipBehavior: Clip.none,
          cacheExtent: 240.0,
          padding: const EdgeInsets.all(8),
          physics: const ClampingScrollPhysics(),
          scrollDirection: Axis.horizontal,
          itemCount: items.length,
          itemBuilder: (context, index) => Padding(
            key: ValueKey('${items[index].id}_$index'),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: EnsureVisible(
              alignment: 0.5,
              child: _DoubanMediaCard(
                media: items[index],
                channel: channel,
                width: height * 0.7,
                height: height,
                // 2026-12-01：热播两行在焦点到行首/行尾后继续按方向键，
                // 卡片按 app_card 同款 bump 动画晃动提示到头。
                isFirstInRow: index == 0,
                isLastInRow: index == items.length - 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DoubanMediaCard extends StatefulWidget {
  final DoubanMedia media;
  final FLauncherChannel channel;
  final double width;
  final double height;
  // 2026-12-01 用户要求：焦点在行两端再按方向键时卡片晃动（bump）提示到头，
  // 与 app_card 同款交互。行位置由 itemBuilder 传入。
  final bool isFirstInRow;
  final bool isLastInRow;

  const _DoubanMediaCard({
    required this.media,
    required this.channel,
    this.width = 32.0,
    this.height = 48.0,
    this.isFirstInRow = false,
    this.isLastInRow = false,
  });

  @override
  State<_DoubanMediaCard> createState() => _DoubanMediaCardState();
}

class _DoubanMediaCardState extends State<_DoubanMediaCard>
    with TickerProviderStateMixin {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;
  bool _clicked = false;
  DateTime? _clickedAt;
  // 2026-11-23 用户指正：安装提示框弹出后又被详情页覆盖——长按 OK 时
  // key down 先触发 _activate（弹安装框），500ms 长按定时器到点再弹
  // 详情页，两层叠加。_flowActive 在 _activate 流程内为 true，
  // onLongPress 见到即吞掉按键不再弹详情。
  bool _flowActive = false;
  // 海报字节缓存迁移到共享 fetchPosterBytes（与详情弹窗同源同缓存）。
  // 海报字节缓存：future 只建一次，焦点切换不再重载，避免闪烁
  // （与 app_card 的 _appImageLoadFuture 同策略）。
  late final Future<Uint8List> _posterFuture;
  // 2026-12-01 行端 bump 动画（app_card 同款：向边界方向平移 8px 回弹）。
  double _bumpDirection = 0;
  late final AnimationController _bumpController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
  );
  late final Animation<double> _bumpAnimation = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 8.0).chain(CurveTween(curve: Curves.easeOut)), weight: 1),
    TweenSequenceItem(tween: Tween(begin: 8.0, end: 0.0).chain(CurveTween(curve: Curves.easeIn)), weight: 1),
  ]).animate(_bumpController);
  // 焦点光晕动画（与 app_card 的 _animation 同节奏）。
  late final AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _posterFuture = fetchPosterBytes(widget.media.posterUrl);
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _focusNode.addListener(() {
      if (!mounted) return;
      final focused = _focusNode.hasFocus;
      setState(() => _focused = focused);
      if (focused) {
        _glowController.repeat(reverse: true);
      } else {
        _glowController.stop();
        _glowController.value = 0;
      }
    });
  }

  @override
  void dispose() {
    _glowController.dispose();
    _bumpController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _activate() async {
    if (!mounted) return;
    // 2026-11-23 db 盒按键逻辑对齐 app_card：确定键 key down 即触发，
    // 完整 down+up 周期会调两次 onPressed（FocusKeyboardListener 两端都
    // 触发），用与 app_card 相同的时间戳防抖（1.5s TTL），防重复拉起。
    final clickedFresh = _clicked &&
        _clickedAt != null &&
        DateTime.now().difference(_clickedAt!) <
            const Duration(milliseconds: 1500);
    if (clickedFresh) return;
    if (_clicked) _clicked = false;
    setState(() => _clicked = true);
    _clickedAt = DateTime.now();
    _flowActive = true;
    // 2026-11-23 用户要求:海报确定时先检测 shelltv（含版本号），未安装或
    // 版本低于 kShelltvMinVersionCode（21，对应 2.1）都弹下载安装提示框，
    // 旧版走升级提示文案。
    final shelltvVersionCode = await widget.channel.getShelltvVersionCode();
    if (!mounted) return;
    // 2026-11-23 db 盒实测：已停用（-2）引导去设置启用，不引导安装
    // （引导装旧版会被系统以 INSTALL_FAILED_VERSION_DOWNGRADE 拒绝）。
    if (shelltvVersionCode == -2) {
      setState(() {
        _clicked = false;
        _clickedAt = null;
      });
      await showDialog(
        context: context,
        builder: (_) => ShelltvInstallDialog(
          channel: widget.channel,
          disabled: true,
        ),
      );
      if (!mounted) return;
      _flowActive = false;
      return;
    }
    if (shelltvVersionCode < kShelltvMinVersionCode) {
      setState(() {
        _clicked = false;
        _clickedAt = null;
      });
      // 2026-11-23 当贝 ROM 实证：已装应用可能对 PM 查询隐身（版本检测误报
      // 未安装 → 引导下载旧版 → INSTALL_FAILED_VERSION_DOWNGRADE）。
      // 未安装判定先直拉快搜探活，能起就不打扰；起不来再弹安装。
      if (shelltvVersionCode < 0) {
        final m0 = widget.media;
        final launched = await widget.channel.tryLaunchShelltvSearch(
          m0.title,
          year: m0.year?.toString(),
          actors: m0.actors,
          directors: m0.directors,
          regions: m0.regions,
          genres: m0.genres,
        );
        if (!mounted) return;
        if (launched) {
          _flowActive = false;
          return;
        }
      }
      await showDialog(
        context: context,
        builder: (_) => ShelltvInstallDialog(
          channel: widget.channel,
          versionTooOld: shelltvVersionCode >= 0,
        ),
      );
      if (!mounted) return;
      _flowActive = false;
      return;
    }
    final m = widget.media;
    final ok = await widget.channel.launchTvBoxSearch(
      m.title,
      year: m.year?.toString(),
      actors: m.actors,
      directors: m.directors,
      regions: m.regions,
      genres: m.genres,
    );
    if (!mounted) return;
    _flowActive = false;
    setState(() {
      _clicked = false;
      _clickedAt = null;
    });
    if (!ok) {
      final l = AppLocalizations.of(context)!;
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(l.doubanTvBoxNotFound)),
      );
    }
  }

  void _showDetails() {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => _DoubanDetailDialog(
        media: widget.media,
        // 2026-11-23 用户要求：详情页加【观看】按钮，动作复用卡片 OK 键的
        // 快搜流程（含 shelltv 版本检测）。先关弹窗再拉起。
        onWatch: () {
          Navigator.of(context).pop();
          _activate();
        },
      ),
    );
  }

  /// 2026-11-23 用户要求：照 APP 页 app_card 的按键逻辑（db 盒 Android 9
  /// ROM 丢失/不分发 key up，确定键必须以 key down 触发）。按键处理全部
  /// 交给共享组件 FocusKeyboardListener：down 即调 onPressed（内部
  /// _handledKeys 抑制 repeat、paused 清残留），500ms 定时器出长按。
  @override
  Widget build(BuildContext context) {
    final rating = widget.media.rating;
    // 2026-11-23 用户要求：焦点高亮样式完整跟随主题/颜色设置，与 APP 页
    // app_card 逐项对齐（形状/颜色/高亮动画/隐藏高亮框设置全部生效）。
    final String themes =
        context.select<SettingsService, String>((s) => s.themes);
    final String accentColorHex =
        context.select<SettingsService, String>((s) => s.accentColorHex);
    final bool highlightAnimationEnabled = context
        .select<SettingsService, bool>((s) => s.appHighlightAnimationEnabled);
    final bool hideHighlightOutline = context.select<SettingsService, bool>(
        (s) => s.hideHighlightOutlineOnHomescreen);
    final Color accentColor =
        Color(int.tryParse('0xFF$accentColorHex') ?? 0xFF7C4DFF);
    double borderRadius = 8;
    switch (themes) {
      case 'premium':
      case 'modern':
        borderRadius = 16;
        break;
      case 'glow':
        borderRadius = 12;
        break;
      case 'squircle':
        borderRadius = 24;
        break;
      case 'classic':
        borderRadius = 0;
        break;
      case 'minimal':
        borderRadius = 4;
        break;
      case 'capsule':
        borderRadius = 100;
        break;
    }
    // 2026-11-23 用户要求：上下移动焦点时热播两行不允许像现在这样
    // "左右移动"，按 APP 页做——APP 页应用卡焦点态只做描边光晕+抬升，
    // 不改几何尺寸；本卡片此前的 1.08 缩放虽是绘制层变换，但首卡放大
    // 会向左溢出面板内边距，整行看起来横移。焦点缩放删除，保留呼吸
    // 描边/抬升/点击回缩。
    return AnimatedBuilder(
      animation: _bumpAnimation,
      builder: (context, child) => Transform.translate(
        offset: Offset(_bumpAnimation.value * _bumpDirection, 0),
        child: child,
      ),
      child: AnimatedScale(
      scale: _clicked ? 0.94 : 1.0,
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: _clicked ? 0.6 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: FocusKeyboardListener(
          onPressed: (key) {
            // 2026-12-01 行端 bump：行首按左/行尾按右时晃动提示到头
            // （app_card._onPressed 同款），事件吃掉不放行。
            if (key == LogicalKeyboardKey.arrowLeft && widget.isFirstInRow) {
              _bumpDirection = -1.0;
              if (!_bumpController.isAnimating) {
                _bumpController.forward(from: 0.0);
              }
              return KeyEventResult.handled;
            } else if (key == LogicalKeyboardKey.arrowRight && widget.isLastInRow) {
              _bumpDirection = 1.0;
              if (!_bumpController.isAnimating) {
                _bumpController.forward(from: 0.0);
              }
              return KeyEventResult.handled;
            }
            if (AppCardKeys.validationKeys.contains(key)) {
              _activate();
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          onLongPress: (key) {
            // 2026-11-23 用户指正：安装框等 _activate 流程进行中不再弹
            // 详情页（否则详情盖在安装框上）。
            if (_flowActive) return KeyEventResult.handled;
            _showDetails();
            return KeyEventResult.handled;
          },
          builder: (context) => SizedBox(
            width: widget.width,
            height: widget.height,
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(borderRadius),
              clipBehavior: Clip.antiAlias,
              // 与 app_card 同规则：minimal=6 / classic=8 / 其它=16，
              // 未聚焦保持海报卡原有的轻微投影 2。
              elevation: _focused
                  ? (themes == 'minimal' ? 6 : (themes == 'classic' ? 8 : 16))
                  : 2,
              // glow 主题用主题色投影做光晕（app_card 同款）。
              shadowColor: (_focused && themes == 'glow')
                  ? accentColor.withOpacity(0.85)
                  : Colors.black87,
              child: Focus(
                focusNode: _focusNode,
                child: InkWell(
                  canRequestFocus: false,
                  focusColor: Colors.transparent,
                  onTap: _activate,
                  onLongPress: _showDetails,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      // 海报铺满整卡
                      widget.media.posterUrl.isNotEmpty
                          ? FutureBuilder<Uint8List>(
                              future: _posterFuture,
                              builder: (context, snapshot) {
                                if (!snapshot.hasData ||
                                    snapshot.data!.isEmpty) {
                                  return const ColoredBox(
                                    color: Colors.black38,
                                    child: Icon(Icons.movie,
                                        color: Colors.white38, size: 22),
                                  );
                                }
                                return Image.memory(snapshot.data!,
                                    fit: BoxFit.cover);
                              },
                            )
                          : const ColoredBox(
                              color: Colors.black38,
                              child: Icon(Icons.movie,
                                  color: Colors.white38, size: 22),
                            ),
                      // 底部渐变黑幕，保证片名可读
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        height: 28,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withOpacity(0.0),
                                Colors.black
                                    .withOpacity(_focused ? 0.92 : 0.78),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // 片名叠加底部
                      Positioned(
                        left: 3,
                        right: 3,
                        bottom: 2,
                        child: Text(
                          widget.media.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                            shadows: const [
                              Shadow(
                                  color: Colors.black,
                                  offset: Offset(0.5, 0.5),
                                  blurRadius: 3),
                            ],
                          ),
                        ),
                      ),
                      // 评分徽章右上角（无星图标，纯数字放大）
                      if (rating != null && rating > 0)
                        Positioned(
                          top: 3,
                          right: 6,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.65),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              rating.toStringAsFixed(1),
                              style: const TextStyle(
                                  color: Color(0xFFFFD54F),
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      // 2026-11-23 用户要求：焦点高亮与 APP 页 app_card
                      // 完全同款（主题形状/颜色/高亮动画/隐藏高亮框设置）：
                      // premium=无描边(靠抬升) classic=主题色4px minimal=2px
                      // glow=3px+主题色投影 默认=呼吸双描边(可关动画/可隐藏)。
                      if (_focused && !hideHighlightOutline)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: _buildHighlight(
                              themes,
                              accentColor,
                              borderRadius,
                              highlightAnimationEnabled,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }

  /// 焦点描边，与 app_card 逐主题对齐（2026-11-23 用户要求）。
  /// premium=无描边（靠抬升投影）；classic=主题色4px；minimal=2px；
  /// glow=3px（光晕由 Material 主题色投影负责）；默认=双描边
  /// （外主题色+内黑），按"高亮动画"设置在呼吸/静态间切换。
  Widget _buildHighlight(
    String themes,
    Color accentColor,
    double borderRadius,
    bool animationEnabled,
  ) {
    final innerRadius = (borderRadius - 2).clamp(0, double.infinity).toDouble();
    Widget staticBorder(double width) => Stack(
          fit: StackFit.expand,
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(borderRadius),
                border: Border.all(color: accentColor, width: width),
              ),
            ),
          ],
        );
    if (themes == 'premium') return const SizedBox();
    if (themes == 'classic') return staticBorder(4);
    if (themes == 'minimal') return staticBorder(2);
    if (themes == 'glow') return staticBorder(3);
    if (animationEnabled) {
      return AnimatedBuilder(
        animation: _glowController,
        builder: (context, child) {
          final opacity = 0.4 + (_glowController.value * 0.6);
          return Stack(
            fit: StackFit.expand,
            children: [
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(borderRadius),
                  border: Border.all(
                      color: accentColor.withOpacity(opacity), width: 2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(2),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(innerRadius),
                    border: Border.all(
                        color: Colors.black.withOpacity(opacity), width: 2),
                  ),
                ),
              ),
            ],
          );
        },
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: accentColor, width: 2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(2),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(innerRadius),
              border: Border.all(color: Colors.black, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

/// 详情弹窗与海报卡共用的海报字节加载器（2026-11-23 实证 Image.network
/// 在详情弹窗里加载同一 URL 会走 errorBuilder，而此路径稳定成功——
/// 统一走 http.Client 取字节 + Image.memory，消除两条加载链差异）。
final Map<String, Future<Uint8List>> _posterBytesCache = {};
const String _posterFetchUa =
    'Mozilla/5.0 (Linux; Android 10; K) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0 Mobile Safari/537.36';
Future<Uint8List> fetchPosterBytes(String url) =>
    _posterBytesCache.putIfAbsent(url, () async {
      try {
        final resp = await http.get(Uri.parse(url), headers: const {
          'Referer': 'https://m.douban.com/',
          'User-Agent': _posterFetchUa,
        }).timeout(const Duration(seconds: 10));
        return resp.statusCode == 200 ? resp.bodyBytes : Uint8List(0);
      } catch (_) {
        return Uint8List(0);
      }
    });

/// 长按 / 菜单键弹出的详情面板，字段对齐豆瓣影片详情页。
class _DoubanDetailDialog extends StatelessWidget {
  final DoubanMedia media;
  final VoidCallback onWatch;

  const _DoubanDetailDialog({required this.media, required this.onWatch});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    // 2026-11-23 用户要求：详情页风格与提示框统一——雾面玻璃底
    // （blur28 + 主题色半透明 + 白15%边）+ 主题胶囊按钮；
    // 高度随内容（简介区上限 240、超出滚动），不再固定 600 撑空白。
    return Dialog(
      backgroundColor: Colors.transparent,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 28, sigmaY: 28),
          child: Container(
            width: 1000,
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              color: const Color(0xFF181A22).withOpacity(0.36),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x70000000),
                    blurRadius: 40,
                    offset: Offset(0, 16)),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        width: 122,
                        height: 176,
                        child: media.posterUrl.isEmpty
                            ? _posterPlaceholder(l)
                            : FutureBuilder<Uint8List>(
                                future: fetchPosterBytes(media.posterUrl),
                                builder: (_, snap) {
                                  if (!snap.hasData || snap.data!.isEmpty) {
                                    return _posterPlaceholder(l);
                                  }
                                  return Image.memory(snap.data!,
                                      fit: BoxFit.cover);
                                },
                              ),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${media.title}${media.year == null ? '' : ' (${media.year})'}',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 2026-11-23 用户要求：左列 人+类型（4 行），
                              // 制片国家/语言移到右列、排在"上映日期"上面。
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _info(context, l.doubanDirector,
                                        media.directors),
                                    _info(context, l.doubanWriters,
                                        media.writers),
                                    _info(context, l.doubanCast, media.actors),
                                    _info(context, l.doubanGenre, media.genres),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _info(
                                        context, l.doubanRegion, media.regions),
                                    _info(context, l.doubanLanguage,
                                        media.languages),
                                    _info(context, l.doubanRelease,
                                        media.releaseDate),
                                    _info(context, l.doubanDuration,
                                        media.durations),
                                    if (media.kind == 'tv')
                                      _info(context, l.doubanEpisodesInfo,
                                          media.episodesInfo),
                                    _info(context, l.doubanAka, media.aka),
                                    // 2026-11-24 用户要求：详情页去掉【原名】行。
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    _ratingBox(context, l),
                  ],
                ),
                const SizedBox(height: 14),
                const Divider(color: Colors.white12, height: 1),
                const SizedBox(height: 10),
                // 2026-11-23 用户要求：简介移出信息区、整宽置底并以分隔线隔开——
                // 长主演列表（多行换行）曾挤压简介区造成版面重叠。
                Text(
                  l.doubanIntroTitle(media.title),
                  style: const TextStyle(
                      color: Color(0xFF4CAF50),
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                // 2026-11-23 用户要求：简介区高度随内容（上限 240，超出滚动）。
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 240),
                  child: SingleChildScrollView(
                    child: Text(
                      media.intro?.isNotEmpty == true
                          ? media.intro!
                          : l.doubanNoIntro,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 15, height: 1.7),
                    ),
                  ),
                ),
                // 2026-11-23 用户要求：简介下方并排【观看】【返回】，
                // 观看复用卡片 OK 键快搜流程（autofocus 默认焦点）；
                // 按钮与提示框统一（主题胶囊，2026-11-23 用户要求）。
                const SizedBox(height: 12),
                // 2026-11-23 用户要求：按钮靠右。
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    AppPillButton(
                      label: l.doubanWatch,
                      primary: true,
                      autofocus: true,
                      onPressed: onWatch,
                    ),
                    const SizedBox(width: 14),
                    AppPillButton(
                      label: l.doubanBack,
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 无海报/加载失败的占位块。
  Widget _posterPlaceholder(AppLocalizations l) {
    return ColoredBox(
      color: Colors.black26,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.movie_outlined, size: 44, color: Colors.white38),
          const SizedBox(height: 6),
          Text(l.doubanNoPoster,
              style: const TextStyle(color: Colors.white30, fontSize: 12)),
        ],
      ),
    );
  }

  // 2026-11-23：行恒渲染（空值显"—"，稀疏元数据不塌版面）；maxLines 限高
  // 防长名单（如主演十几人）挤压下方简介区。
  Widget _info(BuildContext context, String label, String? value,
      {int maxLines = 3}) {
    final text = (value == null || value.trim().isEmpty) ? '—' : value;
    return RichText(
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(
        style:
            const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5),
        children: [
          TextSpan(
              text: '$label: ', style: const TextStyle(color: Colors.white54)),
          TextSpan(text: text, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  Widget _ratingBox(BuildContext context, AppLocalizations l) {
    final stars = media.ratingStats;
    final rating = media.rating;
    // 2026-11-23 用户指正：无评分占位「暂无」不能套 38 磅大字。
    final hasRating = rating != null && rating > 0;
    final ratingText = hasRating ? rating.toStringAsFixed(1) : l.doubanNoRating;
    // 2026-11-23 用户要求：评分框缩窄（220 → 170）。
    return SizedBox(
      width: 170,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l.doubanRating,
              style: const TextStyle(color: Colors.white54, fontSize: 13)),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // 2026-11-23 用户指正：无评分占位「暂无」用小字，评分才用大字。
              Text(ratingText,
                  style: hasRating
                      ? const TextStyle(
                          color: Colors.white,
                          fontSize: 38,
                          fontWeight: FontWeight.bold)
                      : const TextStyle(color: Colors.white70, fontSize: 18)),
              const SizedBox(width: 8),
              if (media.ratingCount > 0)
                Text('${media.ratingCount}${l.doubanRatingCountSuffix}',
                    style: const TextStyle(
                        color: Color(0xFF64B5F6), fontSize: 13)),
            ],
          ),
          if (media.nullRatingReason?.isNotEmpty == true)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(media.nullRatingReason!,
                  style: const TextStyle(color: Colors.white38, fontSize: 12)),
            ),
          const SizedBox(height: 12),
          if (stars != null && stars.length == 5)
            ...List.generate(5, (i) {
              final star = 5 - i;
              final v = stars[star - 1].clamp(0.0, 1.0);
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    SizedBox(
                        width: 30,
                        child: Text('$star${l.doubanStarUnit}',
                            style: const TextStyle(
                                color: Colors.white38, fontSize: 11))),
                    Expanded(
                      child: LinearProgressIndicator(
                        value: v,
                        minHeight: 7,
                        backgroundColor: Colors.white10,
                        valueColor:
                            const AlwaysStoppedAnimation(Color(0xFFFFB74D)),
                      ),
                    ),
                    const SizedBox(width: 6),
                    SizedBox(
                        width: 42,
                        child: Text('${(v * 100).toStringAsFixed(1)}%',
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 11))),
                  ],
                ),
              );
            })
          else
            Text(l.doubanNoDistribution,
                style: const TextStyle(color: Colors.white38, fontSize: 12)),
          const SizedBox(height: 12),
          if (media.typeRanks != null)
            ...media.typeRanks!.map((r) {
              final rank = (r['rank'] as num? ?? 0) * 100;
              return Text(
                l.doubanBetterThan(
                    rank.toStringAsFixed(0), '${r['type'] ?? ''}'),
                style: const TextStyle(
                    color: Color(0xFF64B5F6), fontSize: 13, height: 1.6),
              );
            }),
        ],
      ),
    );
  }
}
