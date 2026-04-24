import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'router.dart';

class TimbiPosApp extends StatelessWidget {
  const TimbiPosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Timbi POS',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      routerConfig: appRouter,
    );
  }
}