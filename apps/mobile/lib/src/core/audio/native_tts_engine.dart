import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

abstract interface class NativeTtsEngine {
  Future<void> speak(String text);

  Future<void> dispose();
}

class NativeTtsUnavailableException implements Exception {
  const NativeTtsUnavailableException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class TtsPlatformAdapter {
  Future<List<Map<String, dynamic>>> getVoices();

  Future<void> configure({required TargetPlatform platform});

  Future<void> setLanguage(String language);

  Future<void> setVoice(Map<String, String> voice);

  Future<void> setSpeechRate(double rate);

  Future<void> setVolume(double volume);

  Future<void> setPitch(double pitch);

  Future<Object?> speak(String text, {required bool focus});

  Future<void> stop();
}

class FlutterTtsPlatformAdapter implements TtsPlatformAdapter {
  FlutterTtsPlatformAdapter({FlutterTts? flutterTts})
    : _flutterTts = flutterTts ?? FlutterTts();

  final FlutterTts _flutterTts;

  @override
  Future<List<Map<String, dynamic>>> getVoices() async {
    final voices = await _flutterTts.getVoices;
    if (voices is! List) return const [];
    return voices
        .whereType<Map>()
        .map((voice) => Map<String, dynamic>.from(voice))
        .toList(growable: false);
  }

  @override
  Future<void> configure({required TargetPlatform platform}) async {
    await _flutterTts.awaitSpeakCompletion(true);
    if (platform != TargetPlatform.iOS) return;

    await _flutterTts.setSharedInstance(true);
    await _flutterTts
        .setIosAudioCategory(IosTextToSpeechAudioCategory.playback, const [
          IosTextToSpeechAudioCategoryOptions.allowBluetooth,
          IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
        ], IosTextToSpeechAudioMode.voicePrompt);
  }

  @override
  Future<void> setLanguage(String language) async {
    await _flutterTts.setLanguage(language);
  }

  @override
  Future<void> setVoice(Map<String, String> voice) async {
    await _flutterTts.setVoice(voice);
  }

  @override
  Future<void> setSpeechRate(double rate) async {
    await _flutterTts.setSpeechRate(rate);
  }

  @override
  Future<void> setVolume(double volume) async {
    await _flutterTts.setVolume(volume);
  }

  @override
  Future<void> setPitch(double pitch) async {
    await _flutterTts.setPitch(pitch);
  }

  @override
  Future<Object?> speak(String text, {required bool focus}) =>
      _flutterTts.speak(text, focus: focus);

  @override
  Future<void> stop() async {
    await _flutterTts.stop();
  }
}

class FlutterNativeTtsEngine implements NativeTtsEngine {
  FlutterNativeTtsEngine({
    TtsPlatformAdapter? adapter,
    TargetPlatform? platform,
    bool? isWeb,
    this.speechRate = 0.45,
  }) : _adapter = adapter ?? FlutterTtsPlatformAdapter(),
       _platform = platform ?? defaultTargetPlatform,
       _isWeb = isWeb ?? kIsWeb;

  final TtsPlatformAdapter _adapter;
  final TargetPlatform _platform;
  final bool _isWeb;
  final double speechRate;
  bool _initialized = false;
  bool _disposed = false;

  @override
  Future<void> speak(String text) async {
    if (_disposed) {
      throw const NativeTtsUnavailableException(
        'El sintetizador de voz ya fue cerrado.',
      );
    }
    if (text.trim().isEmpty) return;

    await _initialize();
    await _adapter.stop();
    final result = await _adapter.speak(
      text,
      focus: _platform == TargetPlatform.android,
    );
    if (result != 1) {
      throw const NativeTtsUnavailableException(
        'El dispositivo no pudo iniciar la reproducción de voz.',
      );
    }
  }

  Future<void> _initialize() async {
    if (_initialized) return;
    if (_isWeb ||
        (_platform != TargetPlatform.android &&
            _platform != TargetPlatform.iOS)) {
      throw const NativeTtsUnavailableException(
        'El TTS nativo solo está disponible en Android e iOS.',
      );
    }

    await _adapter.configure(platform: _platform);
    final voice = _selectVoice(await _adapter.getVoices());
    if (voice == null) {
      throw const NativeTtsUnavailableException(
        'No hay una voz local en español instalada.',
      );
    }

    final locale = voice['locale']?.toString();
    if (locale == null || locale.isEmpty) {
      throw const NativeTtsUnavailableException(
        'La voz instalada no informa un idioma válido.',
      );
    }

    await _adapter.setLanguage(locale);
    await _adapter.setVoice(_voiceIdentifier(voice, locale));
    await _adapter.setSpeechRate(speechRate);
    await _adapter.setVolume(1);
    await _adapter.setPitch(1);
    _initialized = true;
  }

  Map<String, dynamic>? _selectVoice(List<Map<String, dynamic>> voices) {
    final candidates = voices.where((voice) {
      final locale = _normalizedLocale(voice['locale']);
      if (!locale.startsWith('es')) return false;
      return _platform != TargetPlatform.android ||
          !_asBool(voice['network_required']);
    }).toList();

    candidates.sort((left, right) {
      final localeComparison = _localeScore(
        _normalizedLocale(left['locale']),
      ).compareTo(_localeScore(_normalizedLocale(right['locale'])));
      if (localeComparison != 0) return localeComparison;
      return left['name'].toString().compareTo(right['name'].toString());
    });
    return candidates.firstOrNull;
  }

  Map<String, String> _voiceIdentifier(
    Map<String, dynamic> voice,
    String locale,
  ) {
    final identifier = voice['identifier']?.toString();
    if (_platform == TargetPlatform.iOS &&
        identifier != null &&
        identifier.isNotEmpty) {
      return {'identifier': identifier};
    }

    final name = voice['name']?.toString();
    if (name == null || name.isEmpty) {
      throw const NativeTtsUnavailableException(
        'La voz instalada no tiene un identificador válido.',
      );
    }
    return {'name': name, 'locale': locale};
  }

  static String _normalizedLocale(Object? value) =>
      value?.toString().toLowerCase().replaceAll('_', '-') ?? '';

  static int _localeScore(String locale) => switch (locale) {
    'es-pe' => 0,
    'es-mx' => 1,
    'es-es' => 2,
    _ => 3,
  };

  static bool _asBool(Object? value) => switch (value) {
    true || 1 => true,
    String text => text.toLowerCase() == 'true' || text == '1',
    _ => false,
  };

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _adapter.stop();
  }
}
