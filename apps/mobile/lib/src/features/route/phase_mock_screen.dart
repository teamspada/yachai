import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../shared/content_repository.dart';
import '../../shared/models/content_models.dart';
import '../../shared/progress_controller.dart';
import '../../shared/yachi/yachi_bubble.dart';
import 'route_models.dart';

enum _PhaseStep { reading, recording, feedback }

/// Mock de la sesión de aprendizaje: lectura → grabación simulada → feedback.
///
/// Cuando exista la pantalla real (learning_session, con Gemma y STT), se
/// reemplaza en el router sin tocar esta navegación: los args son solo IDs.
class PhaseMockScreen extends StatefulWidget {
  const PhaseMockScreen({
    super.key,
    required this.worldId,
    required this.levelId,
    required this.phaseId,
  });

  final String worldId;
  final String levelId;
  final String phaseId;

  @override
  State<PhaseMockScreen> createState() => _PhaseMockScreenState();
}

class _PhaseMockScreenState extends State<PhaseMockScreen> {
  _PhaseStep _step = _PhaseStep.reading;
  Timer? _recordingTimer;

  @override
  void dispose() {
    _recordingTimer?.cancel();
    super.dispose();
  }

  void _startRecording() {
    setState(() => _step = _PhaseStep.recording);
    _recordingTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _step = _PhaseStep.feedback);
    });
  }

  Future<void> _continue(Phase phase) async {
    final progress = ProgressController.instance;
    final content = ContentRepository.instance;
    final level = content.levelById(widget.worldId, widget.levelId);

    final result = await progress.completePhase(
      worldId: widget.worldId,
      levelId: widget.levelId,
      phaseId: widget.phaseId,
    );
    if (!mounted) return;

    if (result.worldCompleted && result.medal != null) {
      await _showMedalDialog(result.medal!);
      if (!mounted) return;
    }

    final nextPhase = progress.firstPendingPhase(level);
    if (nextPhase != null) {
      Navigator.pushReplacementNamed(
        context,
        AppRoutes.phase,
        arguments: PhaseArgs(
          worldId: widget.worldId,
          levelId: widget.levelId,
          phaseId: nextPhase.id,
        ),
      );
    } else {
      Navigator.popUntil(
        context,
        (route) => route.settings.name == AppRoutes.world,
      );
    }
  }

  Future<void> _showMedalDialog(CompletionReward medal) {
    return showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          '¡Mundo completado!',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.emoji_events_rounded,
              size: 72,
              color: YachaiColors.tertiary,
            ),
            const SizedBox(height: 12),
            Text(
              medal.medalTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '+${medal.points} puntos',
              style: const TextStyle(color: Colors.black54),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('¡Genial!'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final content = ContentRepository.instance;
    final world = content.worldById(widget.worldId);
    final level = content.levelById(widget.worldId, widget.levelId);
    final phase =
        content.phaseById(widget.worldId, widget.levelId, widget.phaseId);
    final theme = themeForWorld(Theme.of(context), world.theme);

    return Theme(
      data: theme,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Fase ${phase.order} de ${level.phases.length}'),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.asset(
                        contentAsset(phase.image),
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          phase.paragraph,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontSize: 18,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      phase.question,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ..._stepContent(phase),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: _actionButton(phase),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _stepContent(Phase phase) {
    switch (_step) {
      case _PhaseStep.reading:
        return [
          YachiBubble(message: 'Lee con calma y cuando estés listo, ¡cuéntame!'),
        ];
      case _PhaseStep.recording:
        return [
          const Center(
            child: Column(
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: CircularProgressIndicator(strokeWidth: 5),
                ),
                SizedBox(height: 12),
                Text(
                  'Escuchando...',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ];
      case _PhaseStep.feedback:
        return [
          Card(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tu respuesta (simulada):',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    phase.expectedAnswer,
                    style: const TextStyle(
                      fontSize: 16,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const YachiBubble(
            message: '¡Muy bien! Tu respuesta está respaldada por la historia.',
          ),
        ];
    }
  }

  Widget _actionButton(Phase phase) {
    switch (_step) {
      case _PhaseStep.reading:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: _startRecording,
            icon: const Icon(Icons.mic_rounded),
            label: const Text('Responder'),
          ),
        );
      case _PhaseStep.recording:
        return const SizedBox(height: 56);
      case _PhaseStep.feedback:
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () => _continue(phase),
            child: const Text('Continuar'),
          ),
        );
    }
  }
}
