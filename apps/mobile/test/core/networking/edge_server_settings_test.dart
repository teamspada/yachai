import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/core/networking/edge_server_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('uses the compiled APK URL when no custom URL exists', () async {
    final store = EdgeServerSettingsStore();

    expect(await store.loadBaseUrl(), EdgeServerSettingsStore.defaultBaseUrl);
  });

  test('persists a normalized custom URL and can reset it', () async {
    final store = EdgeServerSettingsStore();

    await store.saveBaseUrl(' http://192.168.1.50:8000/ ');
    expect(await store.loadBaseUrl(), 'http://192.168.1.50:8000');

    await store.reset();
    expect(await store.loadBaseUrl(), EdgeServerSettingsStore.defaultBaseUrl);
  });

  test('rejects QR or manual values that are not server URLs', () {
    expect(
      () => EdgeServerSettingsStore.normalizeBaseUrl('192.168.1.50:8000'),
      throwsA(isA<FormatException>()),
    );
    expect(
      () => EdgeServerSettingsStore.normalizeBaseUrl(
        'http://192.168.1.50:8000?token=secret',
      ),
      throwsA(isA<FormatException>()),
    );
  });
}
