import 'package:flutter/material.dart';

import 'router.dart';
import 'theme.dart';

class YachaiApp extends StatelessWidget {
  const YachaiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'YachAI',
      debugShowCheckedModeBanner: false,
      theme: buildYachaiTheme(),
      initialRoute: AppRoutes.route,
      onGenerateRoute: onGenerateRoute,
    );
  }
}
