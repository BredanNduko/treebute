import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/contribution.dart';
import '../models/purpose.dart';

/// Keeps saved contributions on the device (SharedPreferences) and notifies
/// listeners when they change.
class HistoryStore extends ChangeNotifier {
  static const _key = 'contributions_v1';

  final List<Contribution> _items = [];
  bool _loaded = false;

  bool get isLoaded => _loaded;

  /// Newest first.
  List<Contribution> get items => List.unmodifiable(_items);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? const <String>[];
    _items
      ..clear()
      ..addAll(raw.map(_decode).whereType<Contribution>());
    _items.sort((a, b) => b.date.compareTo(a.date));
    _loaded = true;
    notifyListeners();
  }

  Future<void> add(Contribution item) async {
    _items.insert(0, item);
    notifyListeners();
    await _persist();
  }

  /// Puts a removed entry back (for "Undo").
  Future<void> restore(Contribution item) async {
    if (_items.any((c) => c.id == item.id)) return;
    _items
      ..add(item)
      ..sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
    await _persist();
  }

  Future<void> remove(String id) async {
    _items.removeWhere((c) => c.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> clear() async {
    _items.clear();
    notifyListeners();
    await _persist();
  }

  /// Total given (tithes + contributions) in the month of [now].
  double givenInMonth(DateTime now) => _items
      .where((c) => c.date.year == now.year && c.date.month == now.month)
      .fold(0.0, (sum, c) => sum + c.given);

  /// Total of tithes only, all time.
  double get totalTithe => _items
      .where((c) => c.purpose == Purpose.tithe)
      .fold(0.0, (sum, c) => sum + (c.tithe ?? 0));

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _items.map((c) => jsonEncode(c.toJson())).toList());
  }

  static Contribution? _decode(String raw) {
    try {
      return Contribution.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null; // skip a corrupt entry rather than losing the whole history
    }
  }
}
