import 'package:flutter/material.dart';

import '../../core/constants/app_info.dart';
import '../../core/theme/app_colors.dart';
import '../../state/calculator_controller.dart';
import 'confirm_dialog.dart';
import 'quick_toast.dart';

/// In-app "About & Privacy Policy" dialog (Google Play readiness).
///
/// The same policy text should be hosted at a public URL and entered in
/// Play Console > App content > Privacy policy.
Future<void> showAboutPrivacyDialog(BuildContext context, CalculatorController controller) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      titlePadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      title: const Row(
        children: [
          Icon(Icons.storefront, color: AppColors.primary, size: 28),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              AppInfo.appName,
              style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.text),
            ),
          ),
        ],
      ),
      content: const SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(child: _PolicyBody()),
      ),
      actionsOverflowButtonSpacing: 4,
      actions: [
        TextButton(
          onPressed: () => showLicensePage(
            context: dialogContext,
            applicationName: AppInfo.appName,
            applicationVersion: AppInfo.version,
          ),
          child: const Text('สัญญาอนุญาต'),
        ),
        TextButton(
          style: TextButton.styleFrom(foregroundColor: AppColors.danger),
          onPressed: () => _resetData(dialogContext, context, controller),
          child: const Text('ล้างข้อมูลทั้งหมด'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('ปิด'),
        ),
      ],
    ),
  );
}

Future<void> _resetData(
  BuildContext dialogContext,
  BuildContext screenContext,
  CalculatorController controller,
) async {
  final ok = await confirmAction(
    dialogContext,
    title: 'ล้างข้อมูลทั้งหมด?',
    message: 'สินค้าด่วนที่สร้างเอง บิลที่ค้างอยู่ และการตั้งค่า จะถูกลบออกจากเครื่องนี้ '
        'และกลับเป็นค่าเริ่มต้น',
    confirmLabel: 'ล้างข้อมูล',
    destructive: true,
  );
  if (!ok) return;
  await controller.resetAllData();
  if (dialogContext.mounted) Navigator.of(dialogContext).pop();
  if (screenContext.mounted) showQuickToast(screenContext, 'ล้างข้อมูลเรียบร้อยแล้ว');
}

class _PolicyBody extends StatelessWidget {
  const _PolicyBody();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${AppInfo.appNameEn}\nเวอร์ชัน ${AppInfo.version}',
          style: TextStyle(fontSize: 14, color: AppColors.textMuted),
        ),
        SizedBox(height: 8),
        Text(
          'เครื่องคิดเลขราคาตามน้ำหนักและเงินทอนสำหรับพ่อค้าแม่ค้า ใช้งานได้แบบออฟไลน์ 100%',
          style: TextStyle(fontSize: 15, color: AppColors.text),
        ),
        _Heading('นโยบายความเป็นส่วนตัว'),
        _Para('มีผลตั้งแต่: ${AppInfo.policyEffectiveDate}'),
        _Heading('1. ข้อมูลที่เราเก็บ'),
        _Para('แอปนี้ไม่เก็บ ไม่รวบรวม และไม่ส่งข้อมูลส่วนบุคคลใด ๆ ของคุณ '
            'ไม่ต้องสมัครสมาชิกหรือเข้าสู่ระบบ'),
        _Heading('2. ข้อมูลที่บันทึกในเครื่อง'),
        _Para('รายการสินค้าด่วน บิลที่ยังไม่ปิด และหน่วยน้ำหนักที่เลือก '
            'ถูกบันทึกไว้ในหน่วยความจำของอุปกรณ์นี้เท่านั้น เพื่อให้แอปทำงานได้ต่อเนื่อง'),
        _Heading('3. อินเทอร์เน็ตและการแชร์ข้อมูล'),
        _Para('แอปไม่ใช้การเชื่อมต่ออินเทอร์เน็ต ไม่มีโฆษณา ไม่มีระบบติดตาม/วิเคราะห์ '
            'และไม่แชร์ข้อมูลกับบุคคลที่สาม'),
        _Heading('4. สิทธิ์ที่แอปใช้'),
        _Para('ไม่ขอสิทธิ์พิเศษใด ๆ การสั่นตอบสนองเมื่อกดปุ่มใช้ระบบของอุปกรณ์ '
            'และเปิด/ปิดได้ที่การตั้งค่าเครื่อง'),
        _Heading('5. การลบข้อมูล'),
        _Para('กด "ล้างข้อมูลทั้งหมด" ด้านล่าง หรือถอนการติดตั้งแอป '
            'ข้อมูลทั้งหมดจะถูกลบออกจากอุปกรณ์ทันที'),
        _Heading('6. เด็ก'),
        _Para('แอปไม่ได้เก็บข้อมูลจากผู้ใช้ทุกวัย รวมถึงเด็ก'),
        _Heading('7. การเปลี่ยนแปลงนโยบาย'),
        _Para('หากมีการเปลี่ยนแปลง จะแจ้งในหน้านี้พร้อมวันที่มีผลบังคับใช้ใหม่ '
            'สอบถามเพิ่มเติมได้ทางช่องทางติดต่อผู้พัฒนาในหน้า Google Play'),
        Divider(height: 24),
        Text(
          'Privacy summary (English): This app works fully offline. It collects no personal '
          'data, uses no internet connection, contains no ads, analytics or trackers, and shares '
          'nothing with third parties. Presets and the open bill are stored only on this device '
          'and can be erased with "ล้างข้อมูลทั้งหมด" (Erase all data) or by uninstalling the app.',
          style: TextStyle(fontSize: 13, color: AppColors.textMuted),
        ),
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12, bottom: 2),
        child: Text(
          text,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.text),
        ),
      );
}

class _Para extends StatelessWidget {
  const _Para(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
        text,
        style: const TextStyle(fontSize: 14, height: 1.4, color: AppColors.text),
      );
}
