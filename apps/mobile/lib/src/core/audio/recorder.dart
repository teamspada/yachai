import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

class AnswerRecorderException implements Exception {
  const AnswerRecorderException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class AnswerRecorder {
  Future<void> start();
  Future<String?> stop();
  Future<void> cancel();
  Future<void> dispose();
}

class DeviceAnswerRecorder implements AnswerRecorder {
  DeviceAnswerRecorder({AudioRecorder? recorder})
    : _recorder = recorder ?? AudioRecorder();

  final AudioRecorder _recorder;

  @override
  Future<void> start() async {
    if (!await _recorder.hasPermission()) {
      throw const AnswerRecorderException(
        'Necesitamos permiso para usar el micrófono. Actívalo en Configuración.',
      );
    }

    final directory = await getTemporaryDirectory();
    final path =
        '${directory.path}/yachai_answer_${DateTime.now().millisecondsSinceEpoch}.m4a';
    try {
      await _recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 128000,
          sampleRate: 44100,
          numChannels: 1,
        ),
        path: path,
      );
    } catch (_) {
      throw const AnswerRecorderException(
        'No pudimos iniciar la grabación. Revisa el micrófono e inténtalo otra vez.',
      );
    }
  }

  @override
  Future<String?> stop() async {
    try {
      return await _recorder.stop();
    } catch (_) {
      throw const AnswerRecorderException(
        'No pudimos guardar la grabación. Inténtalo otra vez.',
      );
    }
  }

  @override
  Future<void> cancel() => _recorder.cancel();

  @override
  Future<void> dispose() => _recorder.dispose();
}
