import 'package:shared_preferences/shared_preferences.dart';

class EdgeServerSettingsStore {
  static const storageKey = 'yachai.edge_base_url.v1';
  static const defaultBaseUrl = String.fromEnvironment(
    'YACHAI_EDGE_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  Future<String> loadBaseUrl() async {
    final preferences = await _getPreferences();
    final saved = preferences.getString(storageKey);
    if (saved == null || saved.trim().isEmpty) return defaultBaseUrl;

    try {
      return normalizeBaseUrl(saved);
    } on FormatException {
      await preferences.remove(storageKey);
      return defaultBaseUrl;
    }
  }

  Future<void> saveBaseUrl(String value) async {
    final normalized = normalizeBaseUrl(value);
    final preferences = await _getPreferences();
    await preferences.setString(storageKey, normalized);
  }

  Future<void> reset() async {
    final preferences = await _getPreferences();
    await preferences.remove(storageKey);
  }

  static String normalizeBaseUrl(String value) {
    final normalized = value.trim().replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(normalized);
    if (uri == null ||
        !uri.hasScheme ||
        uri.host.isEmpty ||
        (uri.scheme != 'http' && uri.scheme != 'https') ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw const FormatException(
        'Escribe una URL válida, por ejemplo http://192.168.1.50:8000',
      );
    }
    return normalized;
  }

  Future<SharedPreferences> _getPreferences() async {
    return SharedPreferences.getInstance();
  }
}
