import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Short floating message shown above the numpad, so it never covers the
/// "เพิ่มลงบิล" / "รับเงิน" buttons during a fast sale.
void showQuickToast(BuildContext context, String message, {bool isError = false}) {
  final height = MediaQuery.sizeOf(context).height;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? AppColors.danger : AppColors.text,
        margin: EdgeInsets.fromLTRB(16, 0, 16, height * 0.5),
        duration: const Duration(milliseconds: 1600),
      ),
    );
}
