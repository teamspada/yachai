import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/src/shared/models/content_models.dart';

void main() {
  test('worlds.json parsea a modelos World completos', () {
    final raw = File('assets/content/worlds.json').readAsStringSync();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final worlds = (json['worlds'] as List<dynamic>)
        .map((w) => World.fromJson(w as Map<String, dynamic>))
        .toList();

    expect(worlds, hasLength(1));
    final bosque = worlds.first;
    expect(bosque.id, 'bosque_magico');
    expect(bosque.levels, hasLength(2));
    expect(bosque.levels.first.phases, hasLength(2));
    expect(bosque.completionReward.medalId, 'medalla_bosque_magico');

    for (final level in bosque.levels) {
      for (final phase in level.phases) {
        expect(phase.expectedAnswer, isNotEmpty);
        expect(phase.evaluationCriteria, isNotEmpty);
        expect(phase.hint, isNotEmpty);
        expect(phase.ttsText, isNotEmpty);
      }
    }
  });

  test('world_previews.json parsea a WorldPreview', () {
    final raw = File('assets/content/world_previews.json').readAsStringSync();
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final previews = (json['worlds'] as List<dynamic>)
        .map((w) => WorldPreview.fromJson(w as Map<String, dynamic>))
        .toList();

    expect(previews, hasLength(2));
    expect(previews.every((p) => !p.available), isTrue);
  });

  test('todas las imagenes del contenido existen como assets', () {
    final raws = [
      File('assets/content/worlds.json').readAsStringSync(),
      File('assets/content/world_previews.json').readAsStringSync(),
    ];
    final imagePaths = RegExp(r'"images/[^"]+"')
        .allMatches(raws.join())
        .map((m) => m.group(0)!.replaceAll('"', ''))
        .toSet();

    expect(imagePaths, isNotEmpty);
    for (final rel in imagePaths) {
      expect(
        File(contentAsset(rel)).existsSync(),
        isTrue,
        reason: 'Falta el asset: ${contentAsset(rel)}',
      );
    }
  });
}
