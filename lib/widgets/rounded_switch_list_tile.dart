import 'package:flauncher/widgets/settings/focusable_settings_tile.dart';
import 'package:flutter/material.dart';

class RoundedSwitchListTile extends StatelessWidget {
  final bool value;
  final bool autofocus;
  final ValueChanged<bool> onChanged;
  final Widget title;
  final Widget secondary;
  final bool compact;

  const RoundedSwitchListTile({
    super.key,
    required this.value,
    required this.onChanged,
    required this.title,
    required this.secondary,
    this.autofocus = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    return FocusableSettingsTile(
      autofocus: autofocus,
      compact: compact,
      onPressed: () => onChanged(!value),
      leading: secondary,
      title: title,
      trailing: Transform.scale(
        scale: 0.72,
        child: Switch(
          value: value,
          onChanged: onChanged,
          materialTapTargetSize: MaterialTapTargetSize.padded,
        ),
      ),
    );
  }
}
