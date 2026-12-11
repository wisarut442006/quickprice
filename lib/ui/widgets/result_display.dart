import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/haptics.dart';
import '../../models/weight_unit.dart';
import '../../state/calculator_controller.dart';

/// Top card: unit toggle, mode toggle, the two input fields, the formula
/// breakdown and the big live result. No "=" button: every key press
/// recalculates instantly.
class ResultDisplay extends StatelessWidget {
  const ResultDisplay({super.key, required this.controller});

  final CalculatorController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final c = controller;
        final isBudget = c.mode == CalcMode.byBudget;

        final String resultValue;
        final String resultSuffix;
        if (isBudget) {
          final w = c.budgetWeight;
          resultValue = w == null ? '0' : Fmt.number(w, maxDecimals: c.unit.maxDecimals);
          resultSuffix = c.unit.label;
        } else {
          resultValue = Fmt.baht(c.lineTotalSatang);
          resultSuffix = 'บาท';
        }

        return Container(
          decoration: AppDecorations.card(),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 40,
                child: Row(
                  children: [
                    Expanded(child: UnitSelector(selected: c.unit, onChanged: c.setUnit)),
                    const SizedBox(width: 8),
                    _ModeToggle(
                      active: isBudget,
                      onTap: () => c.setMode(isBudget ? CalcMode.byWeight : CalcMode.byBudget),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                flex: 5,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: InputTile(
                        key: const ValueKey('field_price'),
                        label: 'ราคา / กก.',
                        value: c.priceBuffer,
                        suffix: 'บาท',
                        active: c.activeField == InputField.price,
                        onTap: () => c.setActiveField(InputField.price),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: isBudget
                          ? InputTile(
                              key: const ValueKey('field_budget'),
                              label: 'ลูกค้าซื้อ (เงิน)',
                              value: c.budgetBuffer,
                              suffix: 'บาท',
                              active: c.activeField == InputField.budget,
                              onTap: () => c.setActiveField(InputField.budget),
                            )
                          : InputTile(
                              key: const ValueKey('field_weight'),
                              label: 'น้ำหนัก',
                              value: c.weightBuffer,
                              suffix: c.unit.label,
                              active: c.activeField == InputField.weight,
                              onTap: () => c.setActiveField(InputField.weight),
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 24,
                child: Row(
                  children: [
                    if (c.itemName.isNotEmpty) ...[
                      _NameTag(name: c.itemName),
                      const SizedBox(width: 6),
                    ],
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          c.formulaText,
                          key: const ValueKey('formula_text'),
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 6,
                child: Semantics(
                  liveRegion: true,
                  label: isBudget ? 'ได้น้ำหนัก $resultValue $resultSuffix' : 'ราคารวม $resultValue บาท',
                  excludeSemantics: true,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          resultValue,
                          key: const ValueKey('result_value'),
                          style: const TextStyle(
                            fontSize: 64,
                            height: 1.05,
                            fontWeight: FontWeight.w900,
                            color: AppColors.text,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          resultSuffix,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A tappable "virtual field". It is NOT a TextField, so the system soft
/// keyboard is never summoned; the in-app numpad types into it.
class InputTile extends StatelessWidget {
  const InputTile({
    super.key,
    required this.label,
    required this.value,
    required this.suffix,
    required this.active,
    required this.onTap,
  });

  final String label;
  final String value;
  final String suffix;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(
        color: active ? AppColors.primary : AppColors.border,
        width: active ? 2.5 : 1.2,
      ),
    );
    return Semantics(
      button: true,
      selected: active,
      label: '$label ${value.isEmpty ? '0' : value} $suffix',
      excludeSemantics: true,
      child: Material(
        color: active ? const Color(0xFFF0FDF4) : AppColors.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Haptics.select();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: active ? AppColors.primaryDark : AppColors.textMuted,
                  ),
                ),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: Fmt.buffer(value),
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w800,
                              color: value.isEmpty ? AppColors.textHint : AppColors.text,
                            ),
                          ),
                          TextSpan(
                            text: ' $suffix',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Segmented toggle: กก. | กรัม | ขีด.
class UnitSelector extends StatelessWidget {
  const UnitSelector({super.key, required this.selected, required this.onChanged});

  final WeightUnit selected;
  final ValueChanged<WeightUnit> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.keyFunction,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          for (final unit in WeightUnit.values)
            Expanded(
              child: Semantics(
                button: true,
                selected: unit == selected,
                label: 'หน่วย ${unit.fullLabel}',
                excludeSemantics: true,
                child: Material(
                  key: ValueKey('unit_${unit.name}'),
                  color: unit == selected ? AppColors.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(9),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(9),
                    onTap: () {
                      Haptics.select();
                      onChanged(unit);
                    },
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          unit.label,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: unit == selected ? FontWeight.w900 : FontWeight.w600,
                            color: unit == selected ? AppColors.text : AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// "ตามงบ" toggle: switches to buy-by-amount mode (amount ÷ price = weight).
class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'คิดน้ำหนักจากจำนวนเงินที่ลูกค้าต้องการ',
      child: Semantics(
        button: true,
        toggled: active,
        label: 'โหมดซื้อตามงบ',
        excludeSemantics: true,
        child: Material(
          key: const ValueKey('mode_toggle'),
          color: active ? AppColors.accent : AppColors.surface,
          shape: StadiumBorder(
            side: BorderSide(color: active ? AppColors.accent : AppColors.border, width: 1.2),
          ),
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () {
              Haptics.select();
              onTap();
            },
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.payments_outlined, size: 18, color: AppColors.text),
                  SizedBox(width: 4),
                  Text(
                    'ตามงบ',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.text),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NameTag extends StatelessWidget {
  const _NameTag({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 140),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.accent),
      ),
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.text),
      ),
    );
  }
}
