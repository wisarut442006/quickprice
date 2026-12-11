import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/haptics.dart';
import '../../state/calculator_controller.dart';

/// Large, high-contrast in-app numpad for one-handed thumb use.
///
/// ```
///  7   8   9   ⌫        ⌫ long-press: clear field
///  4   5   6   C        C long-press: clear everything
///  1   2   3   +a       +a / +b depend on the active field & unit
///  0   00  .   +b       (e.g. +0.5 / +1 กก., +50 / +100 กรัม)
/// [ เพิ่มลงบิล  ][รับเงิน]
/// ```
class Numpad extends StatelessWidget {
  const Numpad({
    super.key,
    required this.controller,
    required this.onAddToCart,
    required this.onCheckout,
  });

  final CalculatorController controller;
  final VoidCallback onAddToCart;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final inc = controller.incrementsForActive;

        Widget digit(String d) => NumKey(
              key: ValueKey('numpad_$d'),
              label: d,
              onTap: () => controller.inputKey(d),
            );

        Widget incKey(double step) => NumKey(
              key: ValueKey('numpad_inc_${Fmt.number(step)}'),
              label: '+${Fmt.number(step)}',
              tone: KeyTone.increment,
              semanticLabel: 'เพิ่ม ${Fmt.number(step)}',
              onTap: () => controller.increment(step),
            );

        final canAdd = controller.lineTotalSatang > 0;
        final canPay = controller.amountDueSatang > 0;

        return Column(
          children: [
            _row([
              digit('7'),
              digit('8'),
              digit('9'),
              NumKey(
                key: const ValueKey('numpad_backspace'),
                icon: Icons.backspace_outlined,
                tone: KeyTone.function,
                semanticLabel: 'ลบทีละตัว กดค้างเพื่อล้างช่องนี้',
                onTap: controller.backspace,
                onLongPress: controller.clearActive,
              ),
            ]),
            _row([
              digit('4'),
              digit('5'),
              digit('6'),
              NumKey(
                key: const ValueKey('numpad_clear'),
                label: 'C',
                tone: KeyTone.clear,
                semanticLabel: 'ล้างช่องนี้ กดค้างเพื่อล้างทั้งหมด',
                onTap: controller.clearActive,
                onLongPress: controller.clearAll,
              ),
            ]),
            _row([digit('1'), digit('2'), digit('3'), incKey(inc[0])]),
            _row([
              digit('0'),
              digit('00'),
              NumKey(
                key: const ValueKey('numpad_dot'),
                label: '.',
                semanticLabel: 'จุดทศนิยม',
                onTap: () => controller.inputKey('.'),
              ),
              incKey(inc[1]),
            ]),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: _ActionKey(
                        key: const ValueKey('action_add_to_cart'),
                        label: 'เพิ่มลงบิล',
                        icon: Icons.add_shopping_cart,
                        color: AppColors.primary,
                        enabled: canAdd,
                        onTap: onAddToCart,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: _ActionKey(
                        key: const ValueKey('action_checkout'),
                        label: 'รับเงิน',
                        icon: Icons.payments,
                        color: AppColors.accent,
                        enabled: canPay,
                        onTap: onCheckout,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _row(List<Widget> keys) => Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final k in keys) Expanded(child: Padding(padding: const EdgeInsets.all(4), child: k)),
          ],
        ),
      );
}

enum KeyTone { digit, function, increment, clear }

/// One numpad key. Gives haptic feedback on every press.
class NumKey extends StatelessWidget {
  const NumKey({
    super.key,
    this.label,
    this.icon,
    required this.onTap,
    this.onLongPress,
    this.tone = KeyTone.digit,
    this.semanticLabel,
  }) : assert(label != null || icon != null, 'NumKey needs a label or an icon');

  final String? label;
  final IconData? icon;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final KeyTone tone;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (tone) {
      KeyTone.digit => (AppColors.surface, AppColors.text),
      KeyTone.function => (AppColors.keyFunction, AppColors.text),
      KeyTone.increment => (AppColors.primarySoft, AppColors.primaryDark),
      KeyTone.clear => (AppColors.dangerSoft, AppColors.danger),
    };
    final longPress = onLongPress;

    return Semantics(
      button: true,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: Material(
        color: bg,
        elevation: tone == KeyTone.digit ? 1.5 : 0,
        shadowColor: const Color(0x330F172A),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          enableFeedback: false, // we provide our own haptics
          onTap: () {
            Haptics.tap();
            onTap();
          },
          onLongPress: longPress == null
              ? null
              : () {
                  Haptics.success();
                  longPress();
                },
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: icon != null
                    ? Icon(icon, size: 30, color: fg)
                    : Text(
                        label!,
                        style: TextStyle(
                          fontSize: tone == KeyTone.increment ? 24 : 32,
                          fontWeight: FontWeight.w800,
                          color: fg,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Wide action button in the last numpad row. Stays tappable when
/// "disabled" so the merchant gets a hint instead of a dead button.
class _ActionKey extends StatelessWidget {
  const _ActionKey({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: enabled ? color : AppColors.keyFunction,
        elevation: enabled ? 2 : 0,
        shadowColor: const Color(0x330F172A),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 26, color: enabled ? AppColors.text : AppColors.textHint),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: enabled ? AppColors.text : AppColors.textHint,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
