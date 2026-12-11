import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/decimal_input_formatter.dart';
import '../../core/utils/haptics.dart';
import '../../logic/numeric_input.dart';
import '../../models/preset_item.dart';
import '../../state/calculator_controller.dart';
import 'confirm_dialog.dart';

/// Add (when [existing] is null) or edit / delete a quick preset good.
///
/// This is the only place that uses the system keyboard, because a
/// product name needs free text input.
Future<void> showPresetEditor(
  BuildContext context,
  CalculatorController controller, {
  PresetItem? existing,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => _PresetEditorDialog(controller: controller, existing: existing),
  );
}

class _PresetEditorDialog extends StatefulWidget {
  const _PresetEditorDialog({required this.controller, this.existing});

  final CalculatorController controller;
  final PresetItem? existing;

  @override
  State<_PresetEditorDialog> createState() => _PresetEditorDialogState();
}

class _PresetEditorDialogState extends State<_PresetEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(text: widget.existing?.name ?? '');
  late final TextEditingController _price = TextEditingController(
    text: widget.existing == null ? '' : NumericInput.fromValue(widget.existing!.pricePerKg, maxDecimals: 2),
  );

  bool get _isEditing => widget.existing != null;

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      Haptics.error();
      return;
    }
    widget.controller.savePreset(
      id: widget.existing?.id,
      name: _name.text,
      pricePerKg: NumericInput.parse(_price.text),
    );
    Haptics.success();
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final existing = widget.existing!;
    final ok = await confirmAction(
      context,
      title: 'ลบสินค้าด่วน?',
      message: 'ลบ "${existing.name}" ออกจากรายการสินค้าด่วน',
      confirmLabel: 'ลบ',
      destructive: true,
    );
    if (!ok || !mounted) return;
    widget.controller.deletePreset(existing.id);
    Haptics.success();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEditing ? 'แก้ไขสินค้าด่วน' : 'เพิ่มสินค้าด่วน'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                key: const ValueKey('preset_name_field'),
                controller: _name,
                autofocus: !_isEditing,
                textInputAction: TextInputAction.next,
                maxLength: PresetItem.maxNameLength,
                style: const TextStyle(fontSize: 18),
                decoration: const InputDecoration(
                  labelText: 'ชื่อสินค้า',
                  hintText: 'เช่น แตงโม',
                  border: OutlineInputBorder(),
                ),
                validator: PresetItem.validateName,
              ),
              const SizedBox(height: 8),
              TextFormField(
                key: const ValueKey('preset_price_field'),
                controller: _price,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.done,
                inputFormatters: [DecimalTextInputFormatter(maxDecimals: 2)],
                style: const TextStyle(fontSize: 18),
                decoration: const InputDecoration(
                  labelText: 'ราคาต่อกิโลกรัม',
                  suffixText: 'บาท/กก.',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => PresetItem.validatePrice(NumericInput.parse(value ?? '')),
                onFieldSubmitted: (_) => _save(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (_isEditing)
          TextButton(
            onPressed: _delete,
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: const Text('ลบ'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('ยกเลิก'),
        ),
        FilledButton(
          key: const ValueKey('preset_save'),
          onPressed: _save,
          child: const Text('บันทึก'),
        ),
      ],
    );
  }
}
