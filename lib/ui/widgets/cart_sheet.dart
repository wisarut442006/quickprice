import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/haptics.dart';
import '../../models/cart_item.dart';
import '../../state/calculator_controller.dart';
import 'confirm_dialog.dart';

/// Bottom sheet listing every line on the current bill with the grand total.
Future<void> showCartSheet(
  BuildContext context,
  CalculatorController controller, {
  required VoidCallback onCheckout,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (sheetContext) => _CartSheet(
      controller: controller,
      onCheckout: () {
        Navigator.of(sheetContext).pop();
        onCheckout();
      },
    ),
  );
}

class _CartSheet extends StatelessWidget {
  const _CartSheet({required this.controller, required this.onCheckout});

  final CalculatorController controller;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.8;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final items = controller.cart;
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'บิลปัจจุบัน (${items.length} รายการ)',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.text),
                  ),
                  const SizedBox(height: 8),
                  if (items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Text(
                        'ยังไม่มีสินค้าในบิล\nใส่ราคาและน้ำหนัก แล้วกด "เพิ่มลงบิล"',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: AppColors.textMuted),
                      ),
                    )
                  else
                    Flexible(
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: items.length,
                        separatorBuilder: (context, index) => const Divider(height: 1),
                        itemBuilder: (context, index) => _CartRow(
                          index: index,
                          item: items[index],
                          onRemove: () {
                            Haptics.select();
                            controller.removeCartItem(items[index].id);
                          },
                        ),
                      ),
                    ),
                  const Divider(thickness: 1.5),
                  Row(
                    children: [
                      const Text(
                        'รวมทั้งสิ้น',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.text),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            '${Fmt.baht(controller.cartTotalSatang)} บาท',
                            key: const ValueKey('cart_total'),
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.text),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(56),
                            foregroundColor: AppColors.danger,
                            side: const BorderSide(color: AppColors.danger),
                          ),
                          onPressed: items.isEmpty ? null : () => _confirmClear(context),
                          icon: const Icon(Icons.delete_sweep_outlined),
                          label: const Text('ล้างบิล', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(56),
                            backgroundColor: AppColors.accent,
                            foregroundColor: AppColors.text,
                          ),
                          onPressed: items.isEmpty ? null : onCheckout,
                          icon: const Icon(Icons.payments),
                          label: const Text('รับเงิน', style: TextStyle(fontSize: 18)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await confirmAction(
      context,
      title: 'ล้างบิลทั้งหมด?',
      message: 'รายการทั้งหมดในบิลนี้จะถูกลบ',
      confirmLabel: 'ล้างบิล',
      destructive: true,
    );
    if (ok) {
      Haptics.success();
      controller.clearCart();
    }
  }
}

class _CartRow extends StatelessWidget {
  const _CartRow({required this.index, required this.item, required this.onRemove});

  final int index;
  final CartItem item;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        color: AppColors.dangerSoft,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: AppColors.danger),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 4),
        title: Text(
          '${index + 1}. ${item.displayName}',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.text),
        ),
        subtitle: Text(
          '${Fmt.number(item.weight, maxDecimals: item.unit.maxDecimals)} ${item.unit.label}'
          ' × ${Fmt.number(item.pricePerKg)} บาท/กก.',
          style: const TextStyle(fontSize: 14, color: AppColors.textMuted),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              Fmt.baht(item.totalSatang),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.text),
            ),
            IconButton(
              tooltip: 'ลบรายการ',
              icon: const Icon(Icons.close, color: AppColors.textMuted),
              onPressed: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}
