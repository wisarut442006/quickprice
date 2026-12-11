import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/haptics.dart';
import '../../state/calculator_controller.dart';
import 'preset_editor_dialog.dart';

/// Horizontal list of quick preset goods (สินค้าด่วน).
/// Tap = use the price, long-press = edit / delete, "+ เพิ่ม" = new preset.
class PresetBar extends StatelessWidget {
  const PresetBar({super.key, required this.controller});

  final CalculatorController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final presets = controller.presets;
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: presets.length + 2,
          separatorBuilder: (context, index) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            if (index == 0) {
              return _Pill(
                key: const ValueKey('preset_add'),
                label: 'เพิ่ม',
                icon: Icons.add,
                outlined: true,
                onTap: () {
                  Haptics.select();
                  showPresetEditor(context, controller);
                },
              );
            }
            if (index == presets.length + 1) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'กดค้างเพื่อแก้ไข',
                    style: TextStyle(fontSize: 13, color: AppColors.textMuted),
                  ),
                ),
              );
            }
            final preset = presets[index - 1];
            return _Pill(
              key: ValueKey('preset_${preset.id}'),
              label: '${preset.name} ${Fmt.priceTag(preset.pricePerKg)}',
              selected: controller.selectedPresetId == preset.id,
              onTap: () {
                Haptics.select();
                controller.applyPreset(preset);
              },
              onLongPress: () {
                Haptics.success();
                showPresetEditor(context, controller, existing: preset);
              },
            );
          },
        );
      },
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    super.key,
    required this.label,
    required this.onTap,
    this.onLongPress,
    this.icon,
    this.selected = false,
    this.outlined = false,
  });

  final String label;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final IconData? icon;
  final bool selected;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final Color bg = selected ? AppColors.accent : (outlined ? AppColors.primarySoft : AppColors.surface);
    final Color border = selected ? AppColors.accent : (outlined ? AppColors.primary : AppColors.border);
    final Color fg = outlined ? AppColors.primaryDark : AppColors.text;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: bg,
        elevation: selected ? 2 : 0,
        shape: StadiumBorder(side: BorderSide(color: border, width: 1.5)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: fg),
                  const SizedBox(width: 4),
                ],
                Text(
                  label,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: fg),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
