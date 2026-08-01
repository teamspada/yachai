import 'package:flutter/material.dart';

import '../../app/router.dart';
import '../../core/widgets/pill_button.dart';
import '../../core/widgets/yachai_logo.dart';
import '../../shared/yachi/yachi_poses.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              const YachaiLogo(size: 104),
              // El logo ya trae el nombre "YachAI", así que aquí no se repite.
              const SizedBox(height: 8),
              const YachiImage(
                pose: YachiPose.welcome,
                height: 180,
                semanticLabel: 'Yachi te saluda con la patita',
              ),
              const SizedBox(height: 8),
              Text(
                '¡Hola! Soy Yachi. Te voy a acompañar a leer cuentos y '
                'responder preguntas para practicar juntos.',
                style: theme.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const Spacer(),
              PillButton(
                label: 'Comenzar',
                onPressed: () => Navigator.of(context).pushNamed(AppRoutes.profileSetup),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
