import 'package:flutter/material.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../shared/content_repository.dart';
import '../../shared/models/content_models.dart';
import '../../shared/progress_controller.dart';
import 'route_models.dart';
import 'widgets/level_node.dart';
import 'widgets/map_background.dart';
import 'widgets/route_path_painter.dart';

/// Mapa 2.5D de un mundo: camino serpenteante con un nodo por nivel.
/// El scroll es invertido: el nivel 1 queda abajo y se avanza hacia arriba.
class WorldMapScreen extends StatelessWidget {
  const WorldMapScreen({super.key, required this.worldId});

  final String worldId;

  // Geometría vertical del mapa.
  static const double _segment = 210; // separación entre nodos
  static const double _bottomMargin = 170;
  static const double _topMargin = 240;

  /// Centros de los nodos, del nivel 1 (abajo) al último (arriba).
  /// La x alterna 0.30/0.70 del ancho para el zigzag del camino.
  List<Offset> nodeAnchors(double width, double height, int count) {
    return [
      for (var i = 0; i < count; i++)
        Offset(
          width * (i.isEven ? 0.30 : 0.70),
          height - _bottomMargin - i * _segment,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final world = ContentRepository.instance.worldById(worldId);
    final theme = themeForWorld(Theme.of(context), world.theme);

    return Theme(
      data: theme,
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(title: Text(world.title)),
        body: ListenableBuilder(
          listenable: ProgressController.instance,
          builder: (context, _) => LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final mapHeight =
                  _topMargin +
                  _bottomMargin +
                  (world.levels.length - 1) * _segment;
              final height = mapHeight < constraints.maxHeight
                  ? constraints.maxHeight
                  : mapHeight;
              final anchors = nodeAnchors(width, height, world.levels.length);

              return SingleChildScrollView(
                reverse: true,
                child: SizedBox(
                  width: width,
                  height: height,
                  child: _MapStack(world: world, anchors: anchors),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _MapStack extends StatelessWidget {
  const _MapStack({required this.world, required this.anchors});

  final World world;
  final List<Offset> anchors;

  @override
  Widget build(BuildContext context) {
    final progress = ProgressController.instance;
    final pendingLevel = progress.firstPendingLevel(world);

    return Stack(
      children: [
        Positioned.fill(child: MapBackground(theme: Theme.of(context))),
        Positioned.fill(
          child: CustomPaint(painter: RoutePathPainter(anchors: anchors)),
        ),
        for (var i = 0; i < world.levels.length; i++)
          _positionedNode(context, world.levels[i], anchors[i]),
        if (pendingLevel != null)
          _positionedYachi(
            anchors[world.levels.indexWhere((l) => l.id == pendingLevel.id)],
          ),
      ],
    );
  }

  Widget _positionedNode(BuildContext context, Level level, Offset anchor) {
    final progress = ProgressController.instance;
    final unlocked = progress.isLevelUnlocked(world, level);
    final status = progress.isLevelCompleted(level.id)
        ? LevelNodeStatus.completed
        : unlocked
        ? LevelNodeStatus.unlocked
        : LevelNodeStatus.locked;

    // Ancho fijo generoso (mayor al nodo) para que la etiqueta centre debajo.
    const slotWidth = 180.0;
    return Positioned(
      left: anchor.dx - slotWidth / 2,
      top: anchor.dy - LevelNode.diameter / 2,
      width: slotWidth,
      child: Center(
        child: LevelNode(
          order: level.order,
          title: level.title,
          status: status,
          maxStars: level.reward.maxStars,
          starsEarned: progress.starsForLevel(level),
          onTap: () {
            if (status == LevelNodeStatus.locked) {
              ScaffoldMessenger.of(context)
                ..clearSnackBars()
                ..showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Completa el nivel anterior para desbloquearlo.',
                    ),
                  ),
                );
              return;
            }
            Navigator.pushNamed(
              context,
              AppRoutes.level,
              arguments: LevelArgs(worldId: world.id, levelId: level.id),
            );
          },
        ),
      ),
    );
  }

  /// Yachi espera junto al primer nivel pendiente, al lado contrario del
  /// zigzag para no tapar el camino.
  Widget _positionedYachi(Offset anchor) {
    final onLeftSide = anchor.dx <= anchors.first.dx;
    final dx = onLeftSide ? 70.0 : -130.0;
    return Positioned(
      left: anchor.dx + dx,
      top: anchor.dy - 40,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          // Sombra de contacto: ancla a Yachi al suelo.
          Container(
            width: 46,
            height: 11,
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.18),
              borderRadius: const BorderRadius.all(Radius.elliptical(23, 6)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Image.asset(
              'assets/mascot/yachi.png',
              width: 64,
              height: 64,
            ),
          ),
        ],
      ),
    );
  }
}
