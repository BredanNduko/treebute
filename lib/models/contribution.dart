import 'purpose.dart';

/// One saved transaction.
class Contribution {
  const Contribution({
    required this.id,
    required this.purpose,
    required this.amount,
    required this.date,
    this.tithe,
    this.tithePercent,
    this.phone,
    this.note,
  });

  final String id;
  final Purpose purpose;

  /// What the user entered: income for a tithe, the budget, or the contribution.
  final double amount;

  /// The tithe portion (tithe and budget only).
  final double? tithe;

  /// The tithe percentage used when this was saved (10 if not recorded).
  final double? tithePercent;
  final DateTime date;

  /// Normalised phone number (2547XXXXXXXX), if one was given.
  final String? phone;
  final String? note;

  /// The amount that actually goes to church / the cause.
  double get given => purpose == Purpose.other ? amount : (tithe ?? 0);

  Map<String, dynamic> toJson() => {
        'id': id,
        'purpose': purpose.name,
        'amount': amount,
        'tithe': tithe,
        'tithePercent': tithePercent,
        'date': date.toIso8601String(),
        'phone': phone,
        'note': note,
      };

  factory Contribution.fromJson(Map<String, dynamic> json) => Contribution(
        id: json['id'] as String,
        purpose: Purpose.fromName(json['purpose'] as String?),
        amount: (json['amount'] as num).toDouble(),
        tithe: (json['tithe'] as num?)?.toDouble(),
        tithePercent: (json['tithePercent'] as num?)?.toDouble(),
        date: DateTime.parse(json['date'] as String),
        phone: json['phone'] as String?,
        note: json['note'] as String?,
      );
}
