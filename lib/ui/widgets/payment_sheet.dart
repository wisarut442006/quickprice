import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/haptics.dart';
import '../../logic/price_calculator.dart';
import '../../state/calculator_controller.dart';

/// Opens the quick-change calculator (ระบบคิดเงินทอน) for the current
/// amount due (the bill, or the single displayed line if the bill is empty).
Future<void> showPaymentSheet(BuildContext context, CalculatorController controller) {
  final due = controller.amountDueSatang;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: AppColors.surface,
    builder: (_) => PaymentSheet(dueSatang: due, onComplete: controller.completeSale),
  );
}

class PaymentSheet extends StatefulWidget {
  const PaymentSheet({super.key, required this.dueSatang, required this.onComplete});

  final int dueSatang;
  final VoidCallback onComplete;

  @override
  State<PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<PaymentSheet> {
  /// Cash handed over so far, in satang. Tapping notes accumulates
  /// (e.g. 100 + 100 + 20 = 220).
  int _receivedSatang = 0;

  /// Upper bound so repeated taps cannot overflow the display.
  static const int _maxReceivedSatang = 10000000 * 100;

  static const List<(int, Color)> _notes = [
    (20, AppColors.note20),
    (50, AppColors.note50),
    (100, AppColors.note100),
    (500, AppColors.note500),
    (1000, AppColors.note1000),
  ];

  void _addCash(int baht) {
    Haptics.tap();
    setState(() {
      _receivedSatang = (_receivedSatang + baht * 100).clamp(0, _maxReceivedSatang);
    });
  }

  void _exact() {
    Haptics.tap();
    setState(() => _receivedSatang = widget.dueSatang);
  }

  void _reset() {
    Haptics.select();
    setState(() => _receivedSatang = 0);
  }

  void _complete() {
    Haptics.success();
    widget.onComplete();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final change = PriceCalculator.changeSatang(
      dueSatang: widget.dueSatang,
      receivedSatang: _receivedSatang,
    );
    final paidEnough = _receivedSatang > 0 && change >= 0;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'รับเงิน & ทอนเงิน',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.text),
            ),
            const SizedBox(height: 12),
            _AmountRow(label: 'ยอดที่ต้องชำระ', satang: widget.dueSatang, large: true),
            const SizedBox(height: 4),
            _AmountRow(
              label: 'รับเงินมา',
              satang: _receivedSatang,
              trailing: TextButton(onPressed: _receivedSatang == 0 ? null : _reset, child: const Text('ล้าง')),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 2.1,
              children: [
                for (final (baht, color) in _notes)
                  _CashButton(
                    key: ValueKey('cash_$baht'),
                    label: '+$baht',
                    color: color,
                    semanticLabel: 'รับเงิน $baht บาท',
                    onTap: () => _addCash(baht),
                  ),
                _CashButton(
                  key: const ValueKey('cash_exact'),
                  label: 'พอดี',
                  color: AppColors.primarySoft,
                  semanticLabel: 'ลูกค้าจ่ายพอดี',
                  onTap: _exact,
                ),
              ],
            ),
            const SizedBox(height: 16),
            _ChangeCard(receivedSatang: _receivedSatang, changeSatang: change),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const ValueKey('payment_done'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.text,
              ),
              onPressed: paidEnough ? _complete : null,
              icon: const Icon(Icons.check_circle_outline),
              label: const Text('เสร็จสิ้น • เริ่มบิลใหม่', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.label, required this.satang, this.large = false, this.trailing});

  final String label;
  final int satang;
  final bool large;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    // Label and amount both shrink rather than overflow on narrow phones
    // or with very large amounts.
    return Row(
      children: [
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textMuted),
          ),
        ),
        if (trailing != null) trailing!,
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              '${Fmt.baht(satang)} บาท',
              style: TextStyle(
                fontSize: large ? 28 : 22,
                fontWeight: FontWeight.w900,
                color: AppColors.text,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CashButton extends StatelessWidget {
  const _CashButton({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
    required this.semanticLabel,
  });

  final String label;
  final Color color;
  final VoidCallback onTap;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.text),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The big, bold change-due highlight.
class _ChangeCard extends StatelessWidget {
  const _ChangeCard({required this.receivedSatang, required this.changeSatang});

  final int receivedSatang;
  final int changeSatang;

  @override
  Widget build(BuildContext context) {
    final (Color bg, String title, String value) = switch ((receivedSatang, changeSatang)) {
      (0, _) => (AppColors.keyFunction, 'แตะปุ่มธนบัตรตามที่ลูกค้าจ่าย', '-'),
      (_, < 0) => (AppColors.dangerSoft, 'ยังขาดอีก', Fmt.baht(-changeSatang)),
      _ => (AppColors.accent, 'เงินทอน', Fmt.baht(changeSatang)),
    };
    final insufficient = receivedSatang > 0 && changeSatang < 0;

    return Semantics(
      liveRegion: true,
      label: receivedSatang == 0 ? title : '$title $value บาท',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: insufficient ? Border.all(color: AppColors.danger, width: 1.5) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: insufficient ? AppColors.danger : AppColors.text,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                receivedSatang == 0 ? value : '$value บาท',
                key: const ValueKey('change_value'),
                style: TextStyle(
                  fontSize: 56,
                  fontWeight: FontWeight.w900,
                  color: insufficient ? AppColors.danger : AppColors.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
