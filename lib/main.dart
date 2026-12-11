import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'data/local_store.dart';
import 'state/calculator_controller.dart';

/// Entry point. Loads local data before the first frame so the UI never
/// flashes empty presets / bill.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // One-handed portrait use. (Android 16+ ignores this on tablets/foldables;
  // the layout also adapts to those.)
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final store = await LocalStore.open();
  final controller = CalculatorController(store)..load();

  runApp(MarketScaleApp(controller: controller));
}
