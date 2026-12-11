import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../state/calculator_controller.dart';

/// App-bar pill showing the number of bill lines and the running total.
class CartButton extends StatelessWidget {
  const CartButton({super.key, required this.controller, required this.onPressed});

  final CalculatorController controller;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final count = controller.cart.length;
        final total = Fmt.baht(controller.cartTotalSatang);
        return Semantics(
          button: true,
          label: count == 0 ? 'บิลว่าง' : 'บิล $count รายการ รวม $total บาท',
          excludeSemantics: true,
          child: FilledButton.tonalIcon(
            key: const ValueKey('cart_button'),
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: count == 0 ? AppColors.keyFunction : AppColors.accentSoft,
              foregroundColor: AppColors.text,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            icon: Badge(
              isLabelVisible: count > 0,
              backgroundColor: AppColors.primaryDark,
              textColor: Colors.white,
              label: Text('$count'),
              child: const Icon(Icons.receipt_long),
            ),
            label: Text(count == 0 ? 'บิล' : '$total ฿'),
          ),
        );
      },
    );
  }
}
