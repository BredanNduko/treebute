import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../logic/money.dart';

/// User preferences, saved on the device.
class SettingsStore extends ChangeNotifier {
  static const _percentKey = 'tithe_percent';
  static const _phoneKey = 'default_phone';

  static const double minPercent = 1;
  static const double maxPercent = 30;

  double _tithePercent = defaultTithePercent;
  String _defaultPhone = '';

  /// Percentage of income set aside as tithe (10 by default).
  double get tithePercent => _tithePercent;

  /// Pre-filled into the mobile number field (may be empty).
  String get defaultPhone => _defaultPhone;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _tithePercent = (prefs.getDouble(_percentKey) ?? defaultTithePercent).clamp(minPercent, maxPercent).toDouble();
    _defaultPhone = prefs.getString(_phoneKey) ?? '';
    notifyListeners();
  }

  Future<void> setTithePercent(double value) async {
    _tithePercent = value.clamp(minPercent, maxPercent).toDouble();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_percentKey, _tithePercent);
  }

  Future<void> setDefaultPhone(String value) async {
    _defaultPhone = value.trim();
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_phoneKey, _defaultPhone);
  }
}
