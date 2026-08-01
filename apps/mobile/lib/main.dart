import 'package:flutter/material.dart';

import 'src/core/audio/recorder.dart';
import 'src/core/networking/edge_api_client.dart';
import 'src/core/networking/learning_api_client.dart';
import 'src/core/networking/mock_learning_api_client.dart';
import 'src/features/learning_session/phase_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  const apiMode = String.fromEnvironment(
    'YACHAI_API_MODE',
    defaultValue: 'mock',
  );
  const edgeBaseUrl = String.fromEnvironment(
    'YACHAI_EDGE_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000',
  );

  final LearningApiClient apiClient = apiMode == 'edge'
      ? FallbackLearningApiClient(
          EdgeApiClient(baseUrl: edgeBaseUrl),
          const MockLearningApiClient(),
        )
      : const MockLearningApiClient();

  runApp(MainApp(apiClient: apiClient));
}

class MainApp extends StatelessWidget {
  const MainApp({required this.apiClient, super.key});

  final LearningApiClient apiClient;

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF00A8CC);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'YachAI',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          primary: primary,
          secondary: const Color(0xFFFF7F50),
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFFEF9F3),
        textTheme: const TextTheme(
          headlineSmall: TextStyle(fontWeight: FontWeight.w800),
          titleLarge: TextStyle(fontWeight: FontWeight.w800),
          bodyLarge: TextStyle(fontSize: 18, height: 1.5),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 54),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            textStyle: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
            shape: const StadiumBorder(),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      home: PhaseScreen(apiClient: apiClient, recorder: DeviceAnswerRecorder()),
    );
  }
}
