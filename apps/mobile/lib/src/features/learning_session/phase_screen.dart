import 'package:flutter/material.dart';

import '../../core/audio/feedback_speaker.dart';
import '../../core/audio/recorder.dart';
import '../../core/networking/learning_api_client.dart';
import 'evaluation_model.dart';
import 'learning_phase.dart';
import 'session_controller.dart';

class PhaseScreen extends StatefulWidget {
  const PhaseScreen({
    required this.apiClient,
    required this.recorder,
    this.speaker = const NoopFeedbackSpeaker(),
    this.phases = demoLearningPhases,
    this.onFinished,
    this.finishLabel,
    super.key,
  });

  final LearningApiClient apiClient;
  final AnswerRecorder recorder;
  final FeedbackSpeaker speaker;
  final List<LearningPhase> phases;
  final VoidCallback? onFinished;
  final String? finishLabel;

  @override
  State<PhaseScreen> createState() => _PhaseScreenState();
}

class _PhaseScreenState extends State<PhaseScreen> {
  late final SessionController _controller;
  final _transcriptController = TextEditingController();
  final _transcriptFocus = FocusNode();
  final _sessionScrollController = ScrollController();
  final _transcriptKey = GlobalKey();
  final _feedbackKey = GlobalKey();
  LearningSessionStatus? _lastStatus;

  @override
  void initState() {
    super.initState();
    _controller = SessionController(
      phases: widget.phases,
      apiClient: widget.apiClient,
      recorder: widget.recorder,
      speaker: widget.speaker,
    )..addListener(_onSessionChanged);
    _controller.initialize();
  }

  void _onSessionChanged() {
    final previousStatus = _lastStatus;
    final currentStatus = _controller.status;
    final shouldRevealTranscript =
        previousStatus != null &&
        currentStatus == LearningSessionStatus.reviewing &&
        previousStatus != LearningSessionStatus.reviewing &&
        _controller.transcript.trim().isNotEmpty;
    final shouldRevealFeedback =
        previousStatus != null &&
        currentStatus == LearningSessionStatus.feedback &&
        previousStatus != LearningSessionStatus.feedback &&
        _controller.evaluation != null;
    _lastStatus = currentStatus;

    if (shouldRevealTranscript || shouldRevealFeedback) {
      _transcriptFocus.unfocus();
    }
    if (_transcriptController.text != _controller.transcript &&
        !_transcriptFocus.hasFocus) {
      _transcriptController.value = TextEditingValue(
        text: _controller.transcript,
        selection: TextSelection.collapsed(
          offset: _controller.transcript.length,
        ),
      );
    }
    if (!mounted) return;
    setState(() {});
    if (shouldRevealTranscript) {
      _revealResult(_transcriptKey);
    } else if (shouldRevealFeedback) {
      _revealResult(_feedbackKey);
    }
  }

  void _revealResult(GlobalKey targetKey) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final targetContext = targetKey.currentContext;
      if (targetContext == null) return;
      Scrollable.ensureVisible(
        targetContext,
        alignment: 0.08,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _startRecording() {
    _transcriptFocus.unfocus();
    _controller.startRecording();
  }

  void _evaluateAnswer() {
    _transcriptFocus.unfocus();
    _controller.evaluateAnswer();
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onSessionChanged)
      ..dispose();
    _transcriptController.dispose();
    _transcriptFocus.dispose();
    _sessionScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller.status == LearningSessionStatus.completed) {
      return _CompletionView(
        stars: _controller.totalStars,
        points: _controller.totalPoints,
        onFinish: widget.onFinished ?? _controller.restart,
        finishLabel:
            widget.finishLabel ??
            (widget.onFinished == null
                ? 'Practicar otra vez'
                : 'Volver a la Ruta'),
      );
    }

    final phase = _controller.currentPhase;
    return Scaffold(
      backgroundColor: const Color(0xFFFEF9F3),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text('Fase ${_controller.currentPhaseIndex + 1}'),
        centerTitle: true,
        leading: IconButton(
          tooltip: 'Cerrar fase',
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.close_rounded),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(child: _RewardPill(stars: _controller.totalStars)),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          controller: _sessionScrollController,
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            Semantics(
              label:
                  'Progreso: fase ${_controller.currentPhaseIndex + 1} de ${_controller.phaseCount}',
              child: ClipRRect(
                borderRadius: BorderRadius.circular(99),
                child: LinearProgressIndicator(
                  minHeight: 10,
                  value: _controller.progress,
                  backgroundColor: const Color(0xFFE5E7EB),
                  color: const Color(0xFF00A8CC),
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_controller.backendNotice != null)
              _BackendBanner(
                text: _controller.backendNotice!,
                usingMock: _controller.usingMock,
                onRetry:
                    _controller.usingMock && widget.apiClient.supportsEdgeRetry
                    ? _controller.retryEdge
                    : null,
              ),
            const SizedBox(height: 16),
            _PhaseImage(phase: phase),
            const SizedBox(height: 18),
            _ReadingCard(paragraph: phase.paragraph),
            const SizedBox(height: 18),
            _QuestionCard(
              question: _controller.currentQuestion,
              hint: phase.hint,
              isFollowUp: _controller.attempt > 1,
            ),
            const SizedBox(height: 18),
            _RecordingArea(
              controller: _controller,
              onStartRecording: _startRecording,
            ),
            if (_controller.errorMessage != null) ...[
              const SizedBox(height: 14),
              _ErrorCard(message: _controller.errorMessage!),
            ],
            const SizedBox(height: 20),
            KeyedSubtree(
              key: _transcriptKey,
              child: _TranscriptCard(
                controller: _transcriptController,
                focusNode: _transcriptFocus,
                enabled:
                    _controller.status != LearningSessionStatus.recording &&
                    _controller.status != LearningSessionStatus.transcribing &&
                    _controller.status != LearningSessionStatus.evaluating,
                onChanged: _controller.updateTranscript,
                onEvaluate: _evaluateAnswer,
                evaluating:
                    _controller.status == LearningSessionStatus.evaluating,
              ),
            ),
            if (_controller.evaluation != null) ...[
              const SizedBox(height: 20),
              KeyedSubtree(
                key: _feedbackKey,
                child: _FeedbackCard(evaluation: _controller.evaluation!),
              ),
              const SizedBox(height: 16),
              if (_controller.canAdvance)
                FilledButton.icon(
                  onPressed: _controller.advance,
                  icon: Icon(
                    _controller.isLastPhase
                        ? Icons.celebration_rounded
                        : Icons.arrow_forward_rounded,
                  ),
                  label: Text(
                    _controller.isLastPhase
                        ? 'Completar aventura'
                        : 'Siguiente fase',
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PhaseImage extends StatelessWidget {
  const _PhaseImage({required this.phase});

  final LearningPhase phase;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFDFF4C8), Color(0xFFBDE7E8)],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: 24,
            top: 18,
            child: Icon(
              Icons.wb_sunny_rounded,
              size: 54,
              color: Colors.amber.shade300,
            ),
          ),
          const Icon(Icons.forest_rounded, size: 118, color: Color(0xFF3F8B62)),
          const Positioned(
            bottom: 18,
            child: Text(
              'El bosque mágico',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xFF23543B),
              ),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      image: true,
      label: 'Ilustración de la lectura en el bosque mágico',
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: phase.imageAsset == null
              ? fallback
              : Image.asset(
                  phase.imageAsset!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => fallback,
                ),
        ),
      ),
    );
  }
}

class _ReadingCard extends StatelessWidget {
  const _ReadingCard({required this.paragraph});

  final String paragraph;

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.menu_book_rounded, color: Color(0xFF00A8CC)),
              SizedBox(width: 8),
              Text(
                'Lee con calma',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(paragraph, style: const TextStyle(fontSize: 19, height: 1.55)),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.question,
    required this.hint,
    required this.isFollowUp,
  });

  final String question;
  final String hint;
  final bool isFollowUp;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0E8),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFCAB5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isFollowUp ? 'Una pista para seguir' : 'Ahora cuéntame',
            style: const TextStyle(
              color: Color(0xFFB64727),
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            question,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Material(
            type: MaterialType.transparency,
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: EdgeInsets.zero,
              leading: const Icon(Icons.lightbulb_rounded, color: Colors.amber),
              title: const Text('Necesito una pista'),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8, left: 40),
                    child: Text(hint),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecordingArea extends StatelessWidget {
  const _RecordingArea({
    required this.controller,
    required this.onStartRecording,
  });

  final SessionController controller;
  final VoidCallback onStartRecording;

  @override
  Widget build(BuildContext context) {
    final status = controller.status;
    if (status == LearningSessionStatus.checkingBackend) {
      return const _BusyRow(label: 'Preparando la experiencia…');
    }
    if (status == LearningSessionStatus.transcribing) {
      return const _BusyRow(label: 'Escuchando tu respuesta…');
    }
    if (status == LearningSessionStatus.evaluating) {
      return const SizedBox.shrink();
    }
    if (status == LearningSessionStatus.recording) {
      final minutes = controller.recordedSeconds ~/ 60;
      final seconds = controller.recordedSeconds % 60;
      return Column(
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              'Grabando ${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
              style: const TextStyle(
                color: Color(0xFFB42318),
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFE5484D),
            ),
            onPressed: controller.stopRecordingAndTranscribe,
            icon: const Icon(Icons.stop_rounded),
            label: const Text('Terminar y transcribir'),
          ),
          TextButton(
            onPressed: controller.cancelRecording,
            child: const Text('Cancelar grabación'),
          ),
        ],
      );
    }
    if (controller.canAdvance) return const SizedBox.shrink();

    return Center(
      child: FilledButton.icon(
        onPressed: onStartRecording,
        icon: const Icon(Icons.mic_rounded, size: 28),
        label: Text(
          controller.attempt > 1 ? 'Responder la pista' : 'Grabar mi respuesta',
        ),
      ),
    );
  }
}

class _TranscriptCard extends StatelessWidget {
  const _TranscriptCard({
    required this.controller,
    required this.focusNode,
    required this.enabled,
    required this.onChanged,
    required this.onEvaluate,
    required this.evaluating,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enabled;
  final ValueChanged<String> onChanged;
  final VoidCallback onEvaluate;
  final bool evaluating;

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Escribe o graba tu respuesta',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          const Text(
            'Puedes escribirla aquí o usar el micrófono. También puedes editarla antes de enviarla.',
          ),
          const SizedBox(height: 14),
          TextField(
            controller: controller,
            focusNode: focusNode,
            enabled: enabled,
            onChanged: onChanged,
            minLines: 2,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Mi respuesta',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: enabled && !evaluating ? onEvaluate : null,
              icon: evaluating
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.auto_awesome_rounded),
              label: Text(
                evaluating ? 'Yachi está pensando…' : 'Enviar respuesta',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({required this.evaluation});

  final EvaluationResponse evaluation;

  @override
  Widget build(BuildContext context) {
    final success = evaluation.progression.canAdvance;
    final color = success ? const Color(0xFF2F855A) : const Color(0xFF8A5A00);
    final background = success
        ? const Color(0xFFE6F6EC)
        : const Color(0xFFFFF4D6);
    return Semantics(
      liveRegion: true,
      label: 'Retroalimentación de Yachi: ${evaluation.feedback}',
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  child: Icon(
                    success ? Icons.check_rounded : Icons.pets_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  success ? '¡Lo lograste!' : 'Yachi te acompaña',
                  style: TextStyle(
                    color: color,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(evaluation.feedback, style: const TextStyle(fontSize: 18)),
            if (evaluation.evidence.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                evaluation.evidence,
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
            ],
            if (evaluation.reward.starsAwarded > 0) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  ...List.generate(
                    evaluation.reward.starsAwarded,
                    (_) => const Icon(Icons.star_rounded, color: Colors.amber),
                  ),
                  const SizedBox(width: 8),
                  Text('+${evaluation.reward.pointsAwarded} puntos'),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BackendBanner extends StatelessWidget {
  const _BackendBanner({
    required this.text,
    required this.usingMock,
    this.onRetry,
  });

  final String text;
  final bool usingMock;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: usingMock ? const Color(0xFFE8F3FF) : const Color(0xFFE6F6EC),
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Icon(
              usingMock ? Icons.cloud_off_rounded : Icons.lan_rounded,
              color: const Color(0xFF176B87),
            ),
            const SizedBox(width: 10),
            Expanded(child: Text(text)),
            if (onRetry != null)
              TextButton(onPressed: onRetry, child: const Text('Reconectar')),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFE8E6),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: Color(0xFFB42318)),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}

class _RewardPill extends StatelessWidget {
  const _RewardPill({required this.stars});

  final int stars;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        children: [
          const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
          const SizedBox(width: 4),
          Text('$stars', style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _BusyRow extends StatelessWidget {
  const _BusyRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0x11000000)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CompletionView extends StatelessWidget {
  const _CompletionView({
    required this.stars,
    required this.points,
    required this.onFinish,
    required this.finishLabel,
  });

  final int stars;
  final int points;
  final VoidCallback onFinish;
  final String finishLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFEF9F3),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 112,
                  color: Colors.amber,
                ),
                const SizedBox(height: 20),
                const Text(
                  '¡Aventura completada!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),
                Text(
                  'Conseguiste $stars estrellas y $points puntos.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 19),
                ),
                const SizedBox(height: 28),
                FilledButton.icon(
                  onPressed: onFinish,
                  icon: const Icon(Icons.map_rounded),
                  label: Text(finishLabel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
