import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:treebute/main.dart';
import 'package:treebute/services/history_store.dart';

Future<HistoryStore> _pumpApp(WidgetTester tester) async {
  // A tall phone-sized surface so the whole form is laid out without scrolling.
  tester.view.physicalSize = const Size(1080, 2600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final store = HistoryStore();
  await store.load();
  await tester.pumpWidget(TitheEasyApp(store: store));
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
}
