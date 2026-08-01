import 'package:flutter/material.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../core/widgets/pill_button.dart';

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
              Container(
                width: 140,
                height: 140,
                decoration: const BoxDecoration(
                  color: YachaiColors.primary,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Text('🐹', style: TextStyle(fontSize: 72)),
              ),
              const SizedBox(height: 24),
              Text(
                'YachAI',
                style: theme.textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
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
