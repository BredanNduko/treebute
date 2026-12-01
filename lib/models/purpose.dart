import 'package:flutter/material.dart';

/// What a transaction is for.
enum Purpose {
  tithe('Tithe', Icons.volunteer_activism),
  budget('Budget', Icons.account_balance_wallet),
  other('Other', Icons.monetization_on);

  const Purpose(this.label, this.icon);

  final String label;
  final IconData icon;

  static Purpose fromName(String? name) =>
      Purpose.values.firstWhere((p) => p.name == name, orElse: () => Purpose.other);
}
