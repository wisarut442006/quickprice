import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quickprice/app.dart';
import 'package:quickprice/data/local_store.dart';
import 'package:quickprice/state/calculator_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pumpApp(WidgetTester tester) async {
  // Typical 360×800 dp phone.
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues({});
  final store = await LocalStore.open();
  final controller = CalculatorController(store)..load();
  await tester.pumpWidget(MarketScaleApp(controller: controller));
}

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pump();
}

String resultText(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const ValueKey('result_value'))).data!;

void main() {
  testWidgets('numpad updates the total without an equals button', (tester) async {
    await pumpApp(tester);

    await tapKey(tester, 'numpad_3');
    await tapKey(tester, 'numpad_5');
    await tapKey(tester, 'field_weight');
    await tapKey(tester, 'numpad_2');

    expect(resultText(tester), '70.00');
    expect(find.byType(EditableText), findsNothing, reason: 'no system keyboard field on main screen');
  });

  testWidgets('add to bill and compute change', (tester) async {
    await pumpApp(tester);

    await tapKey(tester, 'numpad_3');
    await tapKey(tester, 'numpad_5');
    await tapKey(tester, 'field_weight');
    await tapKey(tester, 'numpad_inc_0.5'); // 0.5 kg -> 17.50
    expect(resultText(tester), '17.50');

    await tapKey(tester, 'action_add_to_cart');
    await tapKey(tester, 'action_checkout');
    await tester.pumpAndSettle();

    await tapKey(tester, 'cash_20');
    final change = tester.widget<Text>(find.byKey(const ValueKey('change_value'))).data;
    expect(change, '2.50 บาท');

    await tester.tap(find.byKey(const ValueKey('payment_done')));
    await tester.pumpAndSettle();
    expect(resultText(tester), '0.00');

    // Let the "added to bill" toast time out so no timer is left pending.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });

  testWidgets('preset pill + bill sheet show the grand total', (tester) async {
    await pumpApp(tester);

    await tapKey(tester, 'preset_default-1'); // แตงโม 35.-
    await tapKey(tester, 'numpad_1');
    await tapKey(tester, 'action_add_to_cart');
    await tapKey(tester, 'numpad_2');
    await tapKey(tester, 'action_add_to_cart');

    await tester.tap(find.byKey(const ValueKey('cart_button')));
    await tester.pumpAndSettle();
    final total = tester.widget<Text>(find.byKey(const ValueKey('cart_total'))).data;
    expect(total, '105.00 บาท'); // 1 kg + 2 kg at 35

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
