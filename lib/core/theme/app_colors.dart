import 'package:flutter/material.dart';

/// "Fresh Market / Modern Cashier" palette.
///
/// Emerald and amber fills always carry deep-slate text: white on #10B981
/// is only ~2.5:1 contrast, while slate on emerald is ~7:1 and stays readable
/// in direct sunlight at a market stall.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF10B981); // Emerald Green
  static const Color primaryDark = Color(0xFF047857); // text on light emerald
  static const Color primarySoft = Color(0xFFD1FAE5);
  static const Color accent = Color(0xFFF59E0B); // Amber Gold
  static const Color accentSoft = Color(0xFFFEF3C7);

  // Surfaces
  static const Color background = Color(0xFFF8FAFC); // crisp off-white
  static const Color surface = Color(0xFFFFFFFF);
  static const Color keyFunction = Color(0xFFE2E8F0);
  static const Color border = Color(0xFFCBD5E1);

  // Text
  static const Color text = Color(0xFF0F172A); // deep slate
  static const Color textMuted = Color(0xFF475569);
  static const Color textHint = Color(0xFF94A3B8);

  // Status
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0xFFFEE2E2);

  // Thai banknote tints for the quick-cash buttons.
  static const Color note20 = Color(0xFFDCFCE7);
  static const Color note50 = Color(0xFFDBEAFE);
  static const Color note100 = Color(0xFFFEE2E2);
  static const Color note500 = Color(0xFFF3E8FF);
  static const Color note1000 = Color(0xFFE7E5E4);
}
