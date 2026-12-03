/// Pure helpers: no Flutter imports, so they are easy to unit test.
library;

const double defaultTithePercent = 10;

/// 10% (or [percent]%) of [income].
double titheOf(double income, {double percent = defaultTithePercent}) =>
    _round2(income * percent / 100);

/// How a budget is shared out: the tithe first, then the rest split
/// 50 / 30 / 20 into needs, wants and savings.
class BudgetSplit {
  const BudgetSplit({
    required this.total,
    required this.tithe,
    required this.needs,
    required this.wants,
    required this.savings,
  });

  final double total;
  final double tithe;
  final double needs;
  final double wants;
  final double savings;

  double get afterTithe => _round2(total - tithe);
}

BudgetSplit splitBudget(double amount, {double tithePercent = defaultTithePercent}) {
  final tithe = titheOf(amount, percent: tithePercent);
  final rest = amount - tithe;
  final needs = _round2(rest * 0.5);
  final wants = _round2(rest * 0.3);
  // Savings takes the remainder so the parts always add up to the total.
  final savings = _round2(rest - needs - wants);
  return BudgetSplit(total: amount, tithe: tithe, needs: needs, wants: wants, savings: savings);
}

/// Parses user input such as "12,500" or " 1 000.50 ". Returns null unless it is a
/// finite number greater than zero.
double? parseAmount(String? input) {
  if (input == null) return null;
  final cleaned = input.replaceAll(RegExp(r'[,\s]'), '');
  if (cleaned.isEmpty) return null;
  final value = double.tryParse(cleaned);
  if (value == null || !value.isFinite || value <= 0) return null;
  return value;
}

/// Normalises a Kenyan mobile number to 2547XXXXXXXX / 2541XXXXXXXX.
/// Accepts 07.., 01.., 7.., 1.., 2547.., +2547.. with spaces or dashes.
/// Returns null if it is not a valid Kenyan mobile number.
String? normalizeKenyanPhone(String? input) {
  if (input == null) return null;
  var digits = input.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('254') && digits.length == 12) {
    // already international
  } else if (digits.startsWith('0') && digits.length == 10) {
    digits = '254${digits.substring(1)}';
  } else if (digits.length == 9) {
    digits = '254$digits';
  } else {
    return null;
  }
  final local = digits.substring(3);
  if (!(local.startsWith('7') || local.startsWith('1'))) return null;
  return digits;
}

/// "KSH 12,345.50"
String formatKsh(double value) {
  final negative = value < 0;
  final fixed = value.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final whole = parts[0];
  final buffer = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    final fromEnd = whole.length - i;
    buffer.write(whole[i]);
    if (fromEnd > 1 && fromEnd % 3 == 1) buffer.write(',');
  }
  return '${negative ? '-' : ''}KSH $buffer.${parts[1]}';
}

/// "2 Dec 2026, 09:05"
String formatDate(DateTime date) {
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  String two(int n) => n.toString().padLeft(2, '0');
  return '${date.day} ${months[date.month - 1]} ${date.year}, ${two(date.hour)}:${two(date.minute)}';
}

double _round2(double v) => (v * 100).roundToDouble() / 100;

/// "10" for 10.0, "12.5" for 12.5.
String formatPercent(double percent) =>
    percent == percent.roundToDouble() ? percent.toStringAsFixed(0) : percent.toStringAsFixed(1);

const monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// A total for one calendar month.
class MonthTotal {
  const MonthTotal(this.year, this.month, this.total);

  final int year;
  final int month;
  final double total;

  String get label => monthNames[month - 1];
}

/// Totals for the [count] months ending with the month of [now], oldest first.
/// [entries] are (date, amount) pairs; months with nothing in them are 0.
List<MonthTotal> monthlyTotals(Iterable<(DateTime, double)> entries, DateTime now, {int count = 6}) {
  final months = <MonthTotal>[];
  for (var i = count - 1; i >= 0; i--) {
    final first = DateTime(now.year, now.month - i);
    var total = 0.0;
    for (final (date, amount) in entries) {
      if (date.year == first.year && date.month == first.month) total += amount;
    }
    months.add(MonthTotal(first.year, first.month, _round2(total)));
  }
  return months;
}

/// Quotes a CSV field when it contains a comma, quote or newline.
String csvField(String value) {
  if (value.contains(RegExp(r'[",\n\r]'))) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}
