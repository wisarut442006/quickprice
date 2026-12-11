import 'dart:async';

import 'package:flutter/services.dart';

/// Thin wrapper over [HapticFeedback] so every widget uses the same
/// vibration vocabulary. Needs no Android permission; respects the
/// device's "touch feedback" system setting.
abstract final class Haptics {
  /// Numpad key press.
  static void tap() => unawaited(HapticFeedback.lightImpact());

  /// Toggles, tabs, preset selection.
  static void select() => unawaited(HapticFeedback.selectionClick());

  /// Confirmed action (item added to bill, sale completed).
  static void success() => unawaited(HapticFeedback.mediumImpact());

  /// Rejected action (e.g. adding an empty line).
  static void error() => unawaited(HapticFeedback.heavyImpact());
}
