import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Small local persistence layer on top of [SharedPreferences].
///
/// Everything kept here is device-local: language, onboarding flag, the local
/// profile, favourites, saved addresses and orders placed from this device.
/// When the browser/test storage is unavailable the store falls back to an
/// in-memory map so the UI still works.
class LocalStore {
  LocalStore._();

  static final LocalStore instance = LocalStore._();

  SharedPreferences? _prefs;
  final Map<String, Object> _memory = <String, Object>{};

  Future<void> init() async {
    if (_prefs != null) {
      return;
    }
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      _prefs = null;
    }
  }

  String? getString(String key) =>
      _prefs?.getString(key) ?? _memory[key] as String?;

  bool? getBool(String key) {
    final Object? value = _prefs?.getBool(key) ?? _memory[key];
    return value is bool ? value : null;
  }

  /// Wipes every stored value. Used by tests and by a full reset.
  Future<void> clear() async {
    _memory.clear();
    await _prefs?.clear();
  }

  Future<void> setString(String key, String value) async {
    _memory[key] = value;
    await _prefs?.setString(key, value);
  }

  Future<void> setBool(String key, bool value) async {
    _memory[key] = value;
    await _prefs?.setBool(key, value);
  }

  Map<String, dynamic>? getJson(String key) {
    final String? raw = getString(key);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
    } on FormatException {
      // Corrupt value: treat as absent.
    }
    return null;
  }

  List<dynamic> getJsonList(String key) {
    final String? raw = getString(key);
    if (raw == null || raw.isEmpty) {
      return const <dynamic>[];
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded;
      }
    } on FormatException {
      // Corrupt value: treat as empty.
    }
    return const <dynamic>[];
  }

  Future<void> setJson(String key, Object value) =>
      setString(key, jsonEncode(value));
}

abstract final class StoreKeys {
  static const String locale = 'marketo.locale';
  static const String onboardingSeen = 'marketo.onboarding_seen';
  static const String profile = 'marketo.profile';
  static const String signedIn = 'marketo.signed_in';
  static const String favourites = 'marketo.favourites';
  static const String cart = 'marketo.cart';
  static const String theme = 'marketo.theme';
  static const String addresses = 'marketo.addresses';
  static const String orders = 'marketo.orders';
  static const String orderNotifications = 'marketo.notif.orders';
  static const String offerNotifications = 'marketo.notif.offers';
  static const String selectedAddress = 'marketo.selected_address';
}
