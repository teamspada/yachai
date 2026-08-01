import 'dart:async';

import 'package:flutter/material.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../core/audio/feedback_speaker.dart';
import '../../core/audio/recorder.dart';
import '../../core/networking/learning_api_client.dart';
import '../../shared/content_repository.dart';
import '../../shared/models/content_models.dart';
import '../../shared/progress_controller.dart';
import '../route/route_models.dart';
import 'learning_phase.dart';
import 'phase_screen.dart';

/// Adaptador entre la navegación/progreso de `develop` y la sesión real.
class LearningSessionRouteScreen extends StatefulWidget {
  const LearningSessionRouteScreen({
    required this.worldId,
    required this.levelId,
    required this.phaseId,
    required this.apiClient,
    required this.recorder,
    this.speaker = const NoopFeedbackSpeaker(),
    super.key,
  });

  final String worldId;
  final String levelId;
  final String phaseId;
  final LearningApiClient apiClient;
  final AnswerRecorder recorder;
  final FeedbackSpeaker speaker;

  @override
  State<LearningSessionRouteScreen> createState() =>
      _LearningSessionRouteScreenState();
}

class _LearningSessionRouteScreenState
    extends State<LearningSessionRouteScreen> {
  bool _finishing = false;

  @override
  Widget build(BuildContext context) {
    final content = ContentRepository.instance;
    final world = content.worldById(widget.worldId);
    final phase = content.phaseById(
      widget.worldId,
      widget.levelId,
      widget.phaseId,
    );

    return Theme(
      data: themeForWorld(Theme.of(context), world.theme),
      child: PhaseScreen(
        apiClient: widget.apiClient,
        recorder: widget.recorder,
        speaker: widget.speaker,
        phases: [_learningPhase(world, phase)],
        finishLabel: 'Continuar',
        onFinished: () {
          if (!_finishing) unawaited(_completeAndContinue());
        },
      ),
    );
  }

  LearningPhase _learningPhase(World world, Phase phase) {
    return LearningPhase(
      worldId: widget.worldId,
      levelId: widget.levelId,
      id: phase.id,
      order: phase.order,
      paragraph: phase.paragraph,
      question: phase.question,
      expectedAnswer: phase.expectedAnswer,
      evaluationCriteria: phase.evaluationCriteria,
      hint: phase.hint,
      ttsText: phase.ttsText,
      imageAsset: contentAsset(phase.image),
      grade: world.targetGrade,
    );
  }

  Future<void> _completeAndContinue() async {
    _finishing = true;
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
      return;
    }

    Navigator.popUntil(
      context,
      (route) => route.settings.name == AppRoutes.world,
    );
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
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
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
            child: FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('¡Genial!'),
            ),
          ),
        ],
      ),
    );
  }
}
