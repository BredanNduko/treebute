import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:treebute/main.dart';
import 'package:treebute/services/history_store.dart';
import 'package:treebute/services/settings_store.dart';

Future<HistoryStore> _pumpApp(WidgetTester tester, {SettingsStore? settings}) async {
  // A tall phone-sized surface so the whole form is laid out without scrolling.
  tester.view.physicalSize = const Size(1080, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final store = HistoryStore();
  await store.load();
  final prefs = settings ?? SettingsStore();
  if (settings == null) await prefs.load();
  await tester.pumpWidget(TitheEasyApp(store: store, settings: prefs));
  await tester.pumpAndSettle();
  return store;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows the tithe as you type', (tester) async {
    await _pumpApp(tester);

    await tester.enterText(find.byKey(const Key('amountField')), '25,000');
    await tester.pump();

    expect(find.text('Tithe (10%)'), findsOneWidget);
    expect(find.text('KSH 2,500.00'), findsOneWidget);
    expect(find.text('KSH 22,500.00'), findsOneWidget);
  });

  testWidgets('budget mode shows the 50/30/20 split', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Budget'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('amountField')), '10000');
    await tester.pump();

    expect(find.text('KSH 4,500.00'), findsOneWidget); // needs
    expect(find.text('KSH 2,700.00'), findsOneWidget); // wants
    expect(find.text('KSH 1,800.00'), findsOneWidget); // savings
  });

  testWidgets('validates the amount and phone number', (tester) async {
    final store = await _pumpApp(tester);

    await tester.enterText(find.byKey(const Key('phoneField')), '12345');
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();

    expect(find.text('Enter an amount greater than 0'), findsOneWidget);
    expect(find.textContaining('Enter a Kenyan mobile number'), findsOneWidget);
    expect(store.items, isEmpty);
  });

  testWidgets('saving records the transaction and opens History', (tester) async {
    final store = await _pumpApp(tester);

    await tester.enterText(find.byKey(const Key('amountField')), '1000');
    await tester.enterText(find.byKey(const Key('phoneField')), '0712 345 678');
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();

    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Send on WhatsApp'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(store.items, hasLength(1));
    expect(store.items.single.tithe, 100);
    expect(store.items.single.phone, '254712345678');
    expect(find.text('1 saved'), findsOneWidget);

    // Persisted, so a fresh store reads it back.
    final reloaded = HistoryStore();
    await reloaded.load();
    expect(reloaded.items, hasLength(1));
  });

  testWidgets('a custom tithe percentage is used everywhere', (tester) async {
    final settings = SettingsStore();
    await settings.load();
    await settings.setTithePercent(12.5);
    await _pumpApp(tester, settings: settings);

    await tester.enterText(find.byKey(const Key('amountField')), '1000');
    await tester.pump();

    expect(find.text('Tithe (12.5%)'), findsOneWidget);
    expect(find.text('KSH 125.00'), findsOneWidget);
  });

  testWidgets('settings tab changes the percentage and saves a default number', (tester) async {
    await _pumpApp(tester);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('percentLabel')), findsOneWidget);
    expect(find.text('10%'), findsWidgets);

    await tester.enterText(find.byKey(const Key('defaultPhoneField')), '0712 345 678');
    await tester.tap(find.byKey(const Key('savePhoneButton')));
    await tester.pumpAndSettle();
    expect(find.text('Default number saved'), findsOneWidget);

    final reloaded = SettingsStore();
    await reloaded.load();
    expect(reloaded.defaultPhone, '254712345678');
  });

  testWidgets('deleting from history can be undone', (tester) async {
    final store = await _pumpApp(tester);

    await tester.enterText(find.byKey(const Key('amountField')), '2000');
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    expect(find.text('Given per month'), findsOneWidget);
    await tester.drag(find.text('Tithe').last, const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(store.items, isEmpty);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(store.items, hasLength(1));
  });
}
