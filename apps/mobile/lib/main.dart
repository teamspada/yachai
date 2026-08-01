import 'package:flutter/material.dart';

import 'src/app/app.dart';
import 'src/features/learning_session/learning_session_bootstrap.dart';
import 'src/shared/content_repository.dart';
import 'src/shared/progress_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LearningSessionBootstrap.loadSavedSettings();
  await ContentRepository.instance.load();
  ProgressController.instance.repository = LocalProgressRepository();
  await ProgressController.instance.load();
  runApp(const YachAiApp());
}
