import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class GrainRepository {
  static const _storageKey = 'grain_stock_state_v1';

  Future<Map<String, dynamic>?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = preferences.getString(_storageKey);
    if (encoded == null) return null;
    final decoded = jsonDecode(encoded);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Saved GrainStock data is not an object.');
    }
    return decoded;
  }

  Future<void> save(Map<String, dynamic> state) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(_storageKey, jsonEncode(state));
    if (!saved) {
      throw StateError('Could not save GrainStock progress on this device.');
    }
  }
}
