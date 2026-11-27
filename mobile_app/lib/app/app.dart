import 'package:flutter/material.dart';

import 'router/app_router.dart';
import 'theme/app_theme.dart';

class VesselDraftSurveyApp extends StatelessWidget {
  const VesselDraftSurveyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Vessel Draft Survey',
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
