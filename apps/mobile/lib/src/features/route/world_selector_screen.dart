import 'package:flutter/material.dart';

import '../../app/router.dart';
import '../../shared/content_repository.dart';
import '../../shared/models/content_models.dart';
import '../../shared/progress_controller.dart';
import '../../shared/yachi/yachi_bubble.dart';
import 'route_models.dart';

/// Selector de mundo: la futura tab "Ruta" del shell.
class WorldSelectorScreen extends StatelessWidget {
  const WorldSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final content = ContentRepository.instance;
    final progress = ProgressController.instance;

    return Scaffold(
      appBar: AppBar(title: const Text('Tu Ruta')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: progress,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              const YachiBubble(
                message:
                    '¡Hola! Soy Yachi. ¿Listo para una nueva aventura de lectura?',
              ),
              const SizedBox(height: 20),
              for (final world in content.worlds) ...[
                _WorldCard(world: world),
                const SizedBox(height: 16),
              ],
              for (final preview in content.previews) ...[
                _PreviewCard(preview: preview),
                const SizedBox(height: 16),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _WorldCard extends StatelessWidget {
  const _WorldCard({required this.world});

  final World world;

  @override
  Widget build(BuildContext context) {
    final progress = ProgressController.instance;
    final completedLevels =
        world.levels.where((l) => progress.isLevelCompleted(l.id)).length;

    return Card(
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          AppRoutes.world,
          arguments: WorldMapArgs(worldId: world.id),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              contentAsset(world.coverImage),
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          world.title,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      Chip(
                        label: Text(
                          '$completedLevels/${world.levels.length} niveles',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        backgroundColor: world.theme.secondaryColor,
                        side: BorderSide.none,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    world.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewCard extends StatelessWidget {
  const _PreviewCard({required this.preview});

  final WorldPreview preview;

  /// Matriz que convierte a escala de grises (mundo aún no disponible).
  static const _grayscale = ColorFilter.matrix(<double>[
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              ColorFiltered(
                colorFilter: _grayscale,
                child: Image.asset(
                  contentAsset(preview.coverImage),
                  height: 110,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.lock_rounded,
                    color: Colors.white, size: 28),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  preview.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  preview.description,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.lock_outline_rounded,
                        size: 16, color: Colors.black45),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        preview.unlockRequirement,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.black45,
                        ),
                      ),
                    ),
                    Text(
                      '${preview.levelsCount} niveles',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black45,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
