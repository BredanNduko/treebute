import '../models/contribution.dart';
import 'money.dart';

/// History as CSV (one row per saved entry), ready to paste into a spreadsheet.
String contributionsToCsv(List<Contribution> items) {
  final rows = <String>['date,purpose,amount,tithe,given,note'];
  for (final c in items) {
    rows.add([
      c.date.toIso8601String(),
      c.purpose.label,
      c.amount.toStringAsFixed(2),
      c.tithe?.toStringAsFixed(2) ?? '',
      c.given.toStringAsFixed(2),
      c.note ?? '',
    ].map(csvField).join(','));
  }
  return rows.join('\n');
}
