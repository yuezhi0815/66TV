import 'package:flauncher/actions.dart';
import 'package:flutter/material.dart';

class SidePanelDialog extends StatelessWidget {
  final Widget child;
  final double width;
  final bool isRightSide;
  /// 2026-11-18：嵌套在另一个 SidePanelDialog 里打开时（如 设置→备份与恢复
  /// →局域网推送 复用安装面板），内层面板不再画边框，避免「两层边框」。
  final bool showBorder;

  const SidePanelDialog({
    required this.child,
    this.width = 250,
    this.isRightSide = false,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.horizontal(
      right: isRightSide ? Radius.zero : const Radius.circular(24),
      left: isRightSide ? const Radius.circular(24) : Radius.zero,
    );

    // 2026-11-19 像素级实测（品红探针构建）：嵌套面板（showBorder=false）坐
    // 在设置对话框之上、底层垫着同尺寸合成层时，Material 的 drawPath(RRect)
    // 填充在这类机顶盒 GPU 上会把内容区内角区域栅格化成「洞」，透出遮罩形成
    // 黑三角（面板内亮度 15 处出现亮度 4 的直角楔形，双角对称）。嵌套场景改走
    // ClipRRect + 纯色 Container（drawRect 填充，不经过 RRect 路径三角化），
    // 且嵌套于深色遮罩上无需阴影；独立面板（showBorder=true）保留 Material+阴影。
    final body = Actions(
      actions: { BackIntent: BackAction(context) },
      child: child,
    );

    return Align(
      alignment: isRightSide ? Alignment.centerRight : Alignment.centerLeft,
      child: showBorder
          ? Material(
              color: const Color(0xFF0F0F0F),
              elevation: 24,
              shadowColor: Colors.black,
              borderRadius: borderRadius,
              child: Container(
                width: width,
                decoration: BoxDecoration(
                  borderRadius: borderRadius,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.08),
                    width: 1,
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: body,
              ),
            )
          : ClipRRect(
              borderRadius: borderRadius,
              child: Container(
                width: width,
                color: const Color(0xFF0F0F0F),
                padding: const EdgeInsets.all(16),
                child: body,
              ),
            ),
    );
  }
}
