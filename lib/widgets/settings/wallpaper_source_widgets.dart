/*
 * FLauncher
 * Copyright (C) 2024 LeanBitLab
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 */

/// 图源相关共享控件：数据源下拉、URL 输入、文件夹选择、换一张/生效、
/// 预览窗。壁纸页与主题页「背景色」共用（2026-11-21 抽取）。
import 'dart:async';
import 'dart:io';

import 'package:flauncher/flauncher_channel.dart';
import 'package:flauncher/l10n/app_localizations.dart';
import 'package:flauncher/providers/settings_service.dart';
import 'package:flauncher/providers/wallpaper_service.dart';
import 'package:flauncher/widgets/settings/focusable_settings_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

/// Shared interval options for the auto-switch schedules.
/// 2026-11-21：0 = 不更新（壁纸页第一项，替代原「自动更新」开关）。
const List<int> imageUpdateIntervalOptions = [0, 1, 5, 15, 30, 60];

/// 壁纸设置页三个下拉框的统一宽度（2026-11-14 用户要求调窄）。
const double kDropdownWidth = 120;

/// 图片提示条统一样式（2026-11-21 用户要求：半透明灰色条，替换默认浅色条）。
/// 提示点（立即取图/生效/无文件管理器）共用；换一张 2026-11-21 起静默。
SnackBar imageSnackBar({
  required Widget content,
  Duration duration = const Duration(seconds: 3),
}) =>
    SnackBar(
      duration: duration,
      backgroundColor: Colors.grey.shade800.withOpacity(0.85),
      elevation: 0,
      // 2026-11-21 用户要求：贴底全宽（左/右/下贴屏幕边缘），默认 behavior
      // 即底部升起动画 + 全宽停靠，无需悬浮参数。
      content: Center(
        child: DefaultTextStyle(
          style: const TextStyle(color: Colors.white),
          child: content,
        ),
      ),
    );

Future<void> fetchNowWithSnack(BuildContext context, String channel) async {
  final localizations = AppLocalizations.of(context)!;
  final ok = await context.read<WallpaperService>().fetchChannel(channel);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    imageSnackBar(
      content: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ok ? Icons.check_circle_outline : Icons.error_outline,
              color: ok ? Colors.lightGreenAccent : Colors.redAccent),
          const SizedBox(width: 8),
          Text(ok
              ? localizations.imageApplied
              : localizations.imageUpdateFailed),
        ],
      ),
    ),
  );
}

/// Generic source dropdown: built-in / local folder / URL.
class SourceDropdown extends StatelessWidget {
  final String label;
  final String value;
  final bool autofocus;
  final ValueChanged<String> onChanged;

  /// 2026-11-21 用户要求：应用页设置只保留 系统自带/本地文件夹，
  /// 隐藏「用户自定义」URL 项。
  final bool includeUrl;

  const SourceDropdown({
    required this.label,
    required this.value,
    required this.onChanged,
    this.autofocus = false,
    this.includeUrl = true,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    // 焦点边框=主题色（2026-11-14 用户要求统一），标签与下拉框同一行。
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Icon(Icons.source_outlined, size: 20),
          const SizedBox(width: 8),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(width: 12),
          Expanded(
            // 2026-12-02 用户要求：下拉框右对齐（面板行内统一靠右）。
            child: Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: kDropdownWidth,
                child: DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: primary, width: 2)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    isDense: true,
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: value,
                  autofocus: autofocus,
                  onChanged: (v) {
                    if (v != null) onChanged(v);
                  },
                  items: [
                    DropdownMenuItem(
                      value: WALLPAPER_SOURCE_BUILTIN,
                      child: Center(
                          child: Text(localizations.wallpaperSourceBuiltin,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall)),
                    ),
                    DropdownMenuItem(
                      value: WALLPAPER_SOURCE_FOLDER,
                      child: Center(
                          child: Text(localizations.wallpaperSourceFolder,
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodySmall)),
                    ),
                    if (includeUrl)
                      DropdownMenuItem(
                        value: WALLPAPER_SOURCE_URL,
                        // 用户自定义地址（原 URL 图源，2026-11-13 更名）。
                        child: Center(
                            child: Text(
                                AppLocalizations.of(context)!
                                    .wallpaperSourceCustom,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodySmall)),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Interval dropdown shared by all channels.
class IntervalDropdown extends StatelessWidget {
  final String label;
  final int value;
  final ValueChanged<int> onChanged;

  const IntervalDropdown(
      {required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final current = imageUpdateIntervalOptions.contains(value)
        ? value
        : imageUpdateIntervalOptions.first;
    // 焦点边框=主题色，标签与下拉框同一行（2026-11-14 用户要求）。
    final primary = Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Icon(Icons.timer_outlined, size: 20),
          const SizedBox(width: 8),
          Text(label, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(width: 12),
          Expanded(
            // 2026-12-02 用户要求：下拉框右对齐（面板行内统一靠右）。
            child: Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                width: kDropdownWidth,
                child: DropdownButtonFormField<int>(
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: primary, width: 2)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    isDense: true,
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: current,
                  onChanged: (newValue) {
                    if (newValue != null) onChanged(newValue);
                  },
                  items: imageUpdateIntervalOptions
                      .map(
                        (minutes) => DropdownMenuItem<int>(
                          value: minutes,
                          child: Center(
                              child: Text(
                            minutes == 0
                                ? localizations.intervalNever
                                : (minutes == 1
                                    ? localizations.intervalMinute
                                    : localizations.intervalMinutes(minutes)),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodySmall,
                          )),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Folder picker + image count status for one channel.
class FolderPickerTile extends StatelessWidget {
  final String label;
  final String path;
  final ValueChanged<String> onPicked;

  const FolderPickerTile(
      {required this.label, required this.path, required this.onPicked});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return Column(
      children: [
        FocusableSettingsTile(
          leading: const Icon(Icons.folder_open),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 2),
              Text(
                path.isEmpty ? localizations.browseFolders : path,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: Colors.white70),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
          trailing: const Icon(Icons.chevron_right),
          onPressed: () async {
            final picked = await showDialog<String>(
              context: context,
              builder: (_) => _FolderBrowserDialog(initialPath: path),
            );
            if (picked != null && picked.isNotEmpty) onPicked(picked);
          },
        ),
        FolderStatusTile(path: path),
      ],
    );
  }
}

class FolderStatusTile extends StatefulWidget {
  final String path;

  const FolderStatusTile({required this.path});

  @override
  State<FolderStatusTile> createState() => FolderStatusTileState();
}

class FolderStatusTileState extends State<FolderStatusTile> {
  /// 每次 App 会话只弹一次系统权限框。
  static bool _storageRequested = false;

  Future<int> _count() async {
    if (widget.path.isEmpty) return 0;
    try {
      final dir = Directory(widget.path);
      if (!await dir.exists()) return 0;
      final entities = await dir.list().toList();
      return entities
          .whereType<File>()
          .where((f) => WallpaperServiceFileFilter.isImage(f.path))
          .length;
    } catch (_) {
      return 0;
    }
  }

  @override
  void initState() {
    super.initState();
    if (_storageRequested) return;
    _storageRequested = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final channel = FLauncherChannel();
      try {
        if (await channel.checkStoragePermission()) return;
        final granted = await channel.requestStoragePermission();
        if (granted && mounted) {
          // 授权后刷新计数（Consumer 重建 → FutureBuilder 重新统计）。
          context.read<SettingsService>().notifyListeners();
        }
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    return FutureBuilder<int>(
      future: _count(),
      builder: (context, snapshot) {
        final count = snapshot.data;
        final Widget text;
        if (widget.path.isEmpty || count == null) {
          text = const SizedBox.shrink();
        } else if (count == 0) {
          text = Text(
            localizations.wallpaperFolderInvalid,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Colors.redAccent),
          );
        } else {
          text = Text(
            localizations.wallpaperFolderImages(count),
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Colors.lightGreenAccent),
          );
        }
        return Padding(
          padding: const EdgeInsets.only(left: 60, right: 24, bottom: 8),
          child: Align(alignment: Alignment.centerLeft, child: text),
        );
      },
    );
  }
}

/// "Next image" tile: downloads the channel's next image into the preview
/// buffer (nothing is applied until 【生效】). Greyed out while the channel's
/// auto-switch is on.
class NextImageTile extends StatelessWidget {
  final String channel;
  final bool enabled;

  /// 历史入参：图源类型。2026-11-13 起所有图源统一走预览流，此参数不再
  /// 影响行为，仅保留以避免连锁改动。
  final String sourceType;
  const NextImageTile({
    required this.channel,
    required this.sourceType,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final textStyle = enabled
        ? Theme.of(context).textTheme.bodyMedium
        : Theme.of(context)
            .textTheme
            .bodyMedium
            ?.copyWith(color: Colors.white38);
    final void Function()? handler = !enabled
        ? null
        : () async {
            // 2026-11-21 用户要求：换一张静默取预览，不弹底部提示
            // （生效的保留）。
            await context.read<WallpaperService>().fetchChannelPreview(channel);
          };
    return Opacity(
      opacity: enabled ? 1 : 0.38,
      child: FocusableSettingsTile(
        leading: Icon(Icons.skip_next_outlined,
            color: enabled ? null : Colors.white38),
        title: Text(localizations.nextImage, style: textStyle),
        onPressed: handler,
      ),
    );
  }
}

/// 【生效】按钮（与【换一张】同行，2026-11-14 用户要求）。仅当预览
/// buffer 有内容时可点；点击后把预览写入正式壁纸通道。
class ApplyPreviewTile extends StatelessWidget {
  final String channel;
  const ApplyPreviewTile({required this.channel});

  Future<void> _apply(BuildContext context) async {
    final ok = await context.read<WallpaperService>().applyPreview(channel);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      imageSnackBar(
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(ok ? Icons.check_circle_outline : Icons.error_outline,
                color: ok ? Colors.lightGreenAccent : Colors.redAccent),
            const SizedBox(width: 8),
            Text(ok
                ? AppLocalizations.of(context)!.appliedLabel
                : AppLocalizations.of(context)!.applyFailedLabel),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = context.watch<WallpaperService>();
    final preview = service.previewBytes(channel);
    return Opacity(
      opacity: preview == null ? 0.38 : 1,
      child: FocusableSettingsTile(
        leading: const Icon(Icons.check),
        title: Text(AppLocalizations.of(context)!.applyLabel,
            style: Theme.of(context).textTheme.bodyMedium),
        onPressed: preview == null ? null : () => _apply(context),
      ),
    );
  }
}

/// Preview box for the two-step wallpaper flow:
/// 【换一张】only fills the preview buffer; 【生效】writes it to the live
/// wallpaper. The box always shows something: pending preview > current
/// channel image ("当前" badge) > a placeholder hint.
class PreviewSection extends StatelessWidget {
  final String channel;
  const PreviewSection({required this.channel});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<WallpaperService>();
    final preview = service.previewBytes(channel);
    final current =
        preview == null ? service.currentChannelImage(channel) : null;

    Widget box;
    if (preview != null) {
      box = Image.memory(preview, fit: BoxFit.cover);
    } else if (current != null) {
      box = Stack(
        fit: StackFit.expand,
        children: [
          Image(image: current, fit: BoxFit.cover),
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.55),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(AppLocalizations.of(context)!.currentLabel,
                  style: const TextStyle(fontSize: 12, color: Colors.white70)),
            ),
          ),
        ],
      );
    } else {
      box = Center(
        child: Text(AppLocalizations.of(context)!.wallpaperPreviewHint,
            style: const TextStyle(fontSize: 13, color: Colors.white38)),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child:
                ColoredBox(color: Colors.white.withOpacity(0.05), child: box),
          ),
        ),
      ),
    );
  }
}

Future<void> pickWallpaperWithExplorer(BuildContext context,
    Future<void> Function(WallpaperService) action) async {
  final localizations = AppLocalizations.of(context)!;
  try {
    await action(context.read<WallpaperService>());
  } on NoFileExplorerException {
    ScaffoldMessenger.of(context).showSnackBar(
      imageSnackBar(
        duration: const Duration(seconds: 8),
        content: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 8),
            Text(localizations.dialogTextNoFileExplorer)
          ],
        ),
      ),
    );
  }
}

/// Image-file filter shared with the service.
class WallpaperServiceFileFilter {
  static bool isImage(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.png') ||
        lower.endsWith('.webp') ||
        lower.endsWith('.bmp') ||
        lower.endsWith('.gif');
  }
}

/// A labelled text field tile for the wallpaper panel; keeps its own
/// controller so the surrounding page can stay stateless. The label sits
/// above the field so the tile fits the narrow settings panel.
class WallpaperTextFieldTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final String initialValue;
  final String hint;
  final ValueChanged<String> onChanged;

  /// 探测通过后自动取图应用的通道（壁纸页=首页；主题页背景色=apps）。
  final String channel;

  const WallpaperTextFieldTile({
    required this.icon,
    required this.label,
    required this.initialValue,
    required this.hint,
    required this.onChanged,
    this.channel = WallpaperService.channelHome,
  });

  @override
  State<WallpaperTextFieldTile> createState() => WallpaperTextFieldTileState();
}

class WallpaperTextFieldTileState extends State<WallpaperTextFieldTile> {
  late final TextEditingController _controller;
  late final FocusNode _tileFocusNode;
  late final FocusNode _fieldFocusNode;
  bool _editing = false;

  // URL 可达性探测状态（2026-11-21 用户要求：输入完毕后台测试，
  // 提示 ✅/❌）。_probedText 记录探测对应的文本，文本再变即隐藏旧结论。
  String? _probedText;
  bool _probing = false;
  bool? _probeOk;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _tileFocusNode = FocusNode();
    _fieldFocusNode = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _tileFocusNode.dispose();
    _fieldFocusNode.dispose();
    super.dispose();
  }

  void _startEditing() {
    setState(() => _editing = true);
    // 焦点竞争修复（2026-11-14 Mbox 实测）：edit 模式下 TextField 的
    // autofocus 与来源下拉框的 autofocus 竞争，焦点可能落到下拉框，
    // 导致键盘不弹、输入丢失。构建完成后显式要到焦点。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_editing) _fieldFocusNode.requestFocus();
    });
  }

  /// 网址格式校验（2026-11-14 用户要求：无效 URL 即时提示）。
  /// 空串=未设置（用缺省提示），不算错误。
  bool get _urlValid {
    final t = _controller.text.trim();
    if (t.isEmpty) return true;
    final uri = Uri.tryParse(t);
    return uri != null &&
        (uri.scheme == "http" || uri.scheme == "https") &&
        uri.host.isNotEmpty;
  }

  static const String _kInvalidUrlHint = "网址无效：需要 http:// 或 https:// 开头的完整地址";

  void _stopEditing() {
    setState(() => _editing = false);
    _tileFocusNode.requestFocus();
    // 输入完毕：后台探测 URL 是否可获取图片。
    _maybeProbe();
  }

  /// 与当前文本一致且已有结论时不重复探测；无效/空串直接清除旧结论。
  void _maybeProbe() {
    final text = _controller.text.trim();
    if (text.isEmpty || !_urlValid) {
      if (_probedText != null) setState(() => _probedText = null);
      return;
    }
    if (_probing) return; // 上次探测未完成期间不叠加
    setState(() {
      _probing = true;
      _probedText = text;
    });
    unawaited(_probe(text));
  }

  Future<void> _probe(String text) async {
    final ok = await WallpaperService.probeImageUrl(text);
    if (!mounted) return;
    setState(() {
      _probing = false;
      _probeOk = ok;
    });
    if (ok) {
      // 验证通过即生效：取图并应用为壁纸（验证前已是缺省内置壁纸）。
      unawaited(context.read<WallpaperService>().fetchChannel(widget.channel));
    }
  }

  KeyEventResult _onTileKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final k = event.logicalKey;
    if (k == LogicalKeyboardKey.select ||
        k == LogicalKeyboardKey.enter ||
        k == LogicalKeyboardKey.numpadEnter ||
        k == LogicalKeyboardKey.space) {
      _startEditing();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _clearField() {
    _controller.clear();
    widget.onChanged("");
    setState(() {
      _probedText = null;
      _probeOk = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelRow = Row(
      children: [
        const SizedBox(width: 16),
        Icon(widget.icon, size: 20),
        const SizedBox(width: 8),
        Text(widget.label, style: theme.textTheme.bodyMedium),
      ],
    );

    if (!_editing) {
      // Read-only row: DPAD-traversable like every other tile. EditableText
      // swallows arrow keys, so the actual TextField only enters the focus
      // chain in edit mode (entered with OK, exited with BACK).
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            labelRow,
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Focus(
                focusNode: _tileFocusNode,
                onKeyEvent: _onTileKey,
                child: GestureDetector(
                  onTap: _startEditing,
                  child: _EditableBorder(
                    focusNode: _tileFocusNode,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _controller.text.isEmpty
                                ? widget.hint
                                : _controller.text,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: _controller.text.isEmpty
                                  ? Colors.white38
                                  : (_urlValid ? null : Colors.redAccent),
                            ),
                          ),
                        ),
                        if (!_urlValid)
                          const Padding(
                            padding: EdgeInsets.only(right: 6),
                            child: Icon(Icons.error_outline,
                                size: 16, color: Colors.redAccent),
                          ),
                        const SizedBox(width: 8),
                        const Icon(Icons.edit, size: 16, color: Colors.white38),
                        // ✕ 清空按钮：内容非空时显示，焦点从 URL 行按 ▶ 到达
                        // （2026-11-14 用户要求：遥控删长网址太痛苦）。
                        if (_controller.text.isNotEmpty)
                          Focus(
                            onKeyEvent: (node, event) {
                              if (event is KeyDownEvent &&
                                  (event.logicalKey ==
                                          LogicalKeyboardKey.select ||
                                      event.logicalKey ==
                                          LogicalKeyboardKey.enter ||
                                      event.logicalKey ==
                                          LogicalKeyboardKey.numpadEnter)) {
                                _clearField();
                                return KeyEventResult.handled;
                              }
                              return KeyEventResult.ignored;
                            },
                            child: Builder(
                              builder: (ctx) {
                                final focused = Focus.of(ctx).hasFocus;
                                return GestureDetector(
                                  onTap: _clearField,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: focused
                                          ? Theme.of(ctx)
                                              .colorScheme
                                              .primary
                                              .withOpacity(0.35)
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Icon(Icons.clear,
                                        size: 16, color: Colors.white38),
                                  ),
                                );
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (!_urlValid)
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, top: 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(_kInvalidUrlHint,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(color: Colors.redAccent)),
                ),
              ),
            // URL 可达性结论（2026-11-21 用户要求）：仅当结论对应当前文本时显示。
            if (_urlValid &&
                _probedText != null &&
                _probedText == _controller.text.trim())
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, top: 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _probing
                        ? AppLocalizations.of(context)!.urlProbeChecking
                        : (_probeOk == true
                            ? AppLocalizations.of(context)!.urlProbeOk
                            : AppLocalizations.of(context)!.urlProbeFail),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: _probing
                          ? Colors.white38
                          : (_probeOk == true
                              ? Colors.lightGreenAccent
                              : Colors.redAccent),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _stopEditing();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            labelRow,
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _controller,
                focusNode: _fieldFocusNode,
                autofocus: true,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  focusedBorder: OutlineInputBorder(
                      borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                          width: 2)),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  hintText: widget.hint,
                  hintStyle: theme.textTheme.bodySmall
                      ?.copyWith(color: Colors.white38),
                  isDense: true,
                ),
                style: theme.textTheme.bodySmall,
                onChanged: (v) {
                  widget.onChanged(v);
                  setState(() {}); // 触发网址有效性提示刷新
                },
                onSubmitted: (_) => _stopEditing(),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                _urlValid
                    ? AppLocalizations.of(context)!.wallpaperUrlEditingHint
                    : _kInvalidUrlHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: _urlValid ? Colors.white38 : Colors.redAccent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Draws the white focus border around the read-only URL row.
class _EditableBorder extends StatelessWidget {
  final FocusNode focusNode;
  final Widget child;

  const _EditableBorder({required this.focusNode, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: focusNode,
      builder: (context, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          border: Border.all(
            color: focusNode.hasFocus ? Colors.white : Colors.white24,
            width: focusNode.hasFocus ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: child,
      ),
    );
  }
}

/// A TV-friendly folder browser: big focusable rows, OK enters a directory,
/// the header button selects the current folder.
class _FolderBrowserDialog extends StatefulWidget {
  final String initialPath;

  const _FolderBrowserDialog({required this.initialPath});

  @override
  State<_FolderBrowserDialog> createState() => _FolderBrowserDialogState();
}

class _FolderBrowserDialogState extends State<_FolderBrowserDialog> {
  late String _current;
  List<String> _dirs = const [];
  bool _loading = true;
  bool _unreadable = false;

  @override
  void initState() {
    super.initState();
    _current = widget.initialPath.isNotEmpty
        ? widget.initialPath
        : '/storage/emulated/0';
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _unreadable = false;
    });
    try {
      final dir = Directory(_current);
      if (!await dir.exists()) throw const FileSystemException("not found");
      final list = (await dir.list().toList())
          .whereType<Directory>()
          .map((d) => d.path)
          .where((p) {
        final name = p.split('/').last;
        return name.isNotEmpty && !name.startsWith('.');
      }).toList()
        ..sort();
      if (!mounted) return;
      setState(() {
        _dirs = list;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _dirs = const [];
        _loading = false;
        _unreadable = true;
      });
    }
  }

  void _enter(String path) {
    setState(() => _current = path);
    _load();
  }

  void _up() {
    final parent = Directory(_current).parent.path;
    if (parent != _current) _enter(parent);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final canGoUp = Directory(_current).parent.path != _current;

    return Dialog(
      child: SizedBox(
        width: 780,
        height: 580,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
              child: Row(
                children: [
                  const Icon(Icons.folder_open),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _current,
                      style: Theme.of(context).textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    autofocus: true,
                    onPressed: () => Navigator.of(context).pop(_current),
                    icon: const Icon(Icons.check),
                    label: Text(localizations.selectThisFolder),
                  ),
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _unreadable
                      ? Center(
                          child: Text(
                            localizations.wallpaperFolderInvalid,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          children: [
                            if (canGoUp)
                              FocusableSettingsTile(
                                leading: const Icon(Icons.arrow_upward),
                                title: Text(localizations.parentFolder),
                                onPressed: _up,
                              ),
                            ..._dirs.map(
                              (path) => FocusableSettingsTile(
                                leading: const Icon(Icons.folder),
                                title: Text(
                                  path.split('/').last,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                onPressed: () => _enter(path),
                              ),
                            ),
                          ],
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
