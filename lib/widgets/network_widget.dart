import 'package:flauncher/providers/network_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// 与 focus_aware_app_bar.dart 的 kStatusBarIconSize/kStatusBarIconSizeFocused
// 保持一致：状态栏全部图标统一尺寸体系，聚焦 24→32dp 回弹放大（用户反馈：
// 网络图标比按钮图标小，看起来没对齐）。
const double _kStatusBarIconSize = 24;
const double _kStatusBarIconSizeFocused = 32;

class NetworkWidget extends StatelessWidget
{
  /// 2026-11-15 状态栏 overlay 高亮同步：把内部按钮的焦点变化上报为下标 4。
  final ValueChanged<bool>? onFocusChange;

  const NetworkWidget({super.key, this.onFocusChange});

  @override
  Widget build(BuildContext context) {
    return Selector<NetworkService, (NetworkType, CellularNetworkType, int, bool)>(
      selector: (_, ns) => (ns.networkType, ns.cellularNetworkType, ns.wirelessNetworkSignalLevel, ns.vpnActive),
      builder: (context, state, _) {
        final (networkType, cellularNetworkType, wirelessSignalLevel, vpnActive) = state;
        final networkService = context.read<NetworkService>();
        IconData physicalIcon = Icons.link_off;
        Color? iconColor;

        switch (networkType)
        {
          case NetworkType.Cellular:
            switch (cellularNetworkType)
            {
              case CellularNetworkType.Cdma || CellularNetworkType.Gsm || CellularNetworkType.Gprs:
                physicalIcon = Icons.g_mobiledata;

              case CellularNetworkType.Edge: physicalIcon = Icons.e_mobiledata;

              case CellularNetworkType.Hspa || CellularNetworkType.Hsdpa || CellularNetworkType.Hsupa:
                physicalIcon = Icons.h_mobiledata;

              case CellularNetworkType.Hspap: physicalIcon = Icons.h_plus_mobiledata;

              case CellularNetworkType.Umts || CellularNetworkType.TdScdma:
                physicalIcon = Icons.three_g_mobiledata; break;

              case CellularNetworkType.Lte: physicalIcon = Icons.four_g_mobiledata_outlined; break;
              case CellularNetworkType.Nr: physicalIcon = Icons.five_g;

              default: physicalIcon = Icons.question_mark; break;
            }
            break;
          case NetworkType.Wifi:
            if (wirelessSignalLevel == 0) {
              physicalIcon = Icons.signal_wifi_0_bar;
            }
            else if (wirelessSignalLevel == 1) {
              physicalIcon = Icons.network_wifi_1_bar;
            }
            else if (wirelessSignalLevel == 2) {
              physicalIcon = Icons.network_wifi_2_bar;
            }
            else if (wirelessSignalLevel == 3) {
              physicalIcon = Icons.network_wifi_3_bar;
            }
            else {
              physicalIcon = Icons.signal_wifi_4_bar;
            }
            break;
          case NetworkType.Vpn: physicalIcon = Icons.vpn_key; break;
          case NetworkType.Wired: physicalIcon = Icons.lan; break; // 2026-11-18 用户选定：lan 拓扑图标=有线网络
          case NetworkType.Unknown: 
            physicalIcon = Icons.link_off;
            iconColor = Colors.red; // Make no connection icon red
            break;
        }

        Widget physicalWidget = _NetworkIconButton(
          icon: physicalIcon,
          iconColor: iconColor,
          onTap: () {
            if (vpnActive || networkType == NetworkType.Vpn) {
              networkService.openVpnSettings();
            } else {
              networkService.openWifiSettings();
            }
          },
          onFocusChange: onFocusChange,
        );

        if (!vpnActive || physicalIcon == Icons.vpn_key) {
          return physicalWidget;
        }

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            physicalWidget,
            const SizedBox(width: 4),
            _NetworkIconButton(
              icon: Icons.vpn_key,
              onTap: () => networkService.openVpnSettings(),
              onFocusChange: onFocusChange,
            ),
          ],
        );
      },
    );
  }
}

class _NetworkIconButton extends StatefulWidget {
  final VoidCallback onTap;
  final IconData icon;
  final Color? iconColor;
  final ValueChanged<bool>? onFocusChange;

  const _NetworkIconButton({
    required this.onTap,
    required this.icon,
    this.iconColor,
    this.onFocusChange,
  });

  @override
  State<_NetworkIconButton> createState() => _NetworkIconButtonState();
}

class _NetworkIconButtonState extends State<_NetworkIconButton> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    // 与状态栏按钮同一套聚焦放大体系：24→32dp，easeOutBack（用户反馈对齐问题）。
    final icon = TweenAnimationBuilder<double>(
      tween: Tween(
          begin: _kStatusBarIconSize,
          end: _focused ? _kStatusBarIconSizeFocused : _kStatusBarIconSize),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutBack,
      builder: (_, size, __) => Icon(
        widget.icon,
        size: size,
        color: widget.iconColor,
        shadows: const [
          Shadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 2))
        ],
      ),
    );
    return Actions(
      actions: <Type, Action<Intent>>{
        ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap()),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => widget.onTap()),
      },
      child: Focus(
        onFocusChange: (hasFocus) {
          setState(() => _focused = hasFocus);
          widget.onFocusChange?.call(hasFocus);
        },
        child: InkWell(
          onTap: widget.onTap,
          canRequestFocus: false,
          focusColor: Colors.transparent,
          hoverColor: Colors.transparent,
          highlightColor: Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: _focused ? Colors.black.withOpacity(0.3) : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              // Constant border width so focus changes never resize the widget.
              border: Border.all(
                color: _focused ? Theme.of(context).colorScheme.primary : Colors.transparent,
                width: 2,
              ),
              boxShadow: _focused
                  ? const [BoxShadow(color: Colors.black54, blurRadius: 8, spreadRadius: 1)]
                  : null,
            ),
            child: icon,
          ),
        ),
      ),
    );
  }
}