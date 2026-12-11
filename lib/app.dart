import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/constants/app_info.dart';
import 'core/theme/app_theme.dart';
import 'state/calculator_controller.dart';
import 'ui/screens/calculator_screen.dart';

class MarketScaleApp extends StatelessWidget {
  const MarketScaleApp({super.key, required this.controller});

  final CalculatorController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppInfo.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: const Locale('th', 'TH'),
      supportedLocales: const [Locale('th', 'TH'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // Respect the user's font-size setting, but cap it so the numpad and
      // the result display never overflow.
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.3,
        child: child ?? const SizedBox.shrink(),
      ),
      home: CalculatorScreen(controller: controller),
    );
  }
}
