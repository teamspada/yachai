import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Stores the single local progress profile used by the MVP as JSON.
class ProgressLocalStorage {
  static const _progressKey = 'yachai.progress.v1';

  Future<Map<String, dynamic>?> readProgress() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_progressKey);
    if (raw == null || raw.isEmpty) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> writeProgress(Map<String, dynamic> json) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_progressKey, jsonEncode(json));
  }
}
