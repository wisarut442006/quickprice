import 'package:flutter/material.dart';

import '../../core/constants/app_info.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/haptics.dart';
import '../../state/calculator_controller.dart';
import '../widgets/about_privacy_dialog.dart';
import '../widgets/cart_button.dart';
import '../widgets/cart_sheet.dart';
import '../widgets/numpad.dart';
import '../widgets/payment_sheet.dart';
import '../widgets/preset_bar.dart';
import '../widgets/quick_toast.dart';
import '../widgets/result_display.dart';

/// The single main screen:
/// * top ~35%  – result display with formula breakdown
/// * middle    – quick preset goods (สินค้าด่วน)
/// * bottom ~50% – thumb-friendly numpad + bill / payment actions
class CalculatorScreen extends StatelessWidget {
  const CalculatorScreen({super.key, required this.controller});

  final CalculatorController controller;

  /// Below this height (landscape phones, split screen) the layout scrolls
  /// instead of squeezing the keys.
  static const double _minContentHeight = 560;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleSpacing: 16,
        title: const Text(
          AppInfo.appName,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.text),
        ),
        actions: [
          CartButton(controller: controller, onPressed: () => _openCart(context)),
          IconButton(
            tooltip: 'เกี่ยวกับและนโยบายความเป็นส่วนตัว',
            icon: const Icon(Icons.info_outline, color: AppColors.text),
            onPressed: () => showAboutPrivacyDialog(context, controller),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: SizedBox.expand(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final content = _buildContent(context);
                  if (constraints.maxHeight >= _minContentHeight) return content;
                  return SingleChildScrollView(
                    child: SizedBox(height: _minContentHeight, child: content),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Column(
        children: [
          Expanded(flex: 35, child: ResultDisplay(controller: controller)),
          const SizedBox(height: 10),
          SizedBox(height: 48, child: PresetBar(controller: controller)),
          const SizedBox(height: 10),
          Expanded(
            flex: 50,
            child: Numpad(
              controller: controller,
              onAddToCart: () => _addToCart(context),
              onCheckout: () => _checkout(context),
            ),
          ),
        ],
      ),
    );
  }

  void _addToCart(BuildContext context) {
    final item = controller.addToCart();
    if (item == null) {
      Haptics.error();
      showQuickToast(
        context,
        controller.mode == CalcMode.byWeight
            ? 'ใส่ราคาและน้ำหนักก่อนเพิ่มลงบิล'
            : 'ใส่ราคาและจำนวนเงินก่อนเพิ่มลงบิล',
        isError: true,
      );
      return;
    }
    Haptics.success();
    showQuickToast(
      context,
      'เพิ่ม ${item.displayName} ${Fmt.baht(item.totalSatang)} บาท • '
      'รวม ${Fmt.baht(controller.cartTotalSatang)} บาท',
    );
  }

  void _checkout(BuildContext context) {
    if (controller.amountDueSatang <= 0) {
      Haptics.error();
      showQuickToast(context, 'ยังไม่มียอดที่ต้องชำระ', isError: true);
      return;
    }
    Haptics.select();
    showPaymentSheet(context, controller);
  }

  void _openCart(BuildContext context) {
    Haptics.select();
    showCartSheet(context, controller, onCheckout: () => _checkout(context));
  }
}
