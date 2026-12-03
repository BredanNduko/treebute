import 'package:flutter_test/flutter_test.dart';
import 'package:treebute/logic/export.dart';
import 'package:treebute/logic/money.dart';
import 'package:treebute/models/contribution.dart';
import 'package:treebute/models/purpose.dart';

void main() {
  test('formatPercent', () {
    expect(formatPercent(10), '10');
    expect(formatPercent(12.5), '12.5');
  });

  group('monthlyTotals', () {
    test('returns the last six months oldest first, across a year boundary', () {
      final months = monthlyTotals(<(DateTime, double)>[], DateTime(2026, 2, 15));
      expect(
        months.map((m) => '${m.label} ${m.year}').toList(),
        ['Sep 2025', 'Oct 2025', 'Nov 2025', 'Dec 2025', 'Jan 2026', 'Feb 2026'],
      );
      expect(months.every((m) => m.total == 0), isTrue);
    });

    test('adds up entries per month and ignores older ones', () {
      final months = monthlyTotals([
        (DateTime(2026, 12, 1), 100.0),
        (DateTime(2026, 12, 20), 50.5),
        (DateTime(2026, 11, 3), 30.0),
        (DateTime(2025, 1, 1), 999.0),
      ], DateTime(2026, 12, 25));
      expect(months.last.total, 150.5);
      expect(months[4].total, 30);
      expect(months.fold(0.0, (s, m) => s + m.total), 180.5);
    });
  });

  group('CSV export', () {
    test('quotes fields that need it', () {
      expect(csvField('plain'), 'plain');
      expect(csvField('a, b'), '"a, b"');
      expect(csvField('say "hi"'), '"say ""hi"""');
    });

    test('one header row plus one row per entry', () {
      final csv = contributionsToCsv([
        Contribution(
          id: '1',
          purpose: Purpose.tithe,
          amount: 25000,
          tithe: 2500,
          tithePercent: 10,
          date: DateTime(2026, 12, 2, 9, 5),
          note: 'Salary, December',
        ),
        Contribution(id: '2', purpose: Purpose.other, amount: 500, date: DateTime(2026, 12, 3)),
      ]);
      final lines = csv.split('\n');
      expect(lines, hasLength(3));
      expect(lines[0], 'date,purpose,amount,tithe,given,note');
      expect(lines[1], '2026-12-02T09:05:00.000,Tithe,25000.00,2500.00,2500.00,"Salary, December"');
      expect(lines[2], '2026-12-03T00:00:00.000,Other,500.00,,500.00,');
    });
  });

  test('a saved tithe percentage round-trips through JSON', () {
    final c = Contribution(
      id: 'x',
      purpose: Purpose.budget,
      amount: 1000,
      tithe: 120,
      tithePercent: 12,
      date: DateTime(2026, 1, 1),
    );
    final back = Contribution.fromJson(c.toJson());
    expect(back.tithePercent, 12);
    expect(back.given, 120);
  });
}
