import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logger/logger.dart';

import 'app/app.dart';
import 'app/config/app_config.dart';
import 'app/config/firebase_options.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (AppConfig.firebaseEnabled) {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (error, stackTrace) {
      Logger().e(
        'Firebase initialization failed',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  runApp(const ProviderScope(child: VesselDraftSurveyApp()));
}
