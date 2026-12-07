import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/config/app_config.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (AppConfig.enableLogging) {
    debugPrint('[AppConfig] Запуск у середовищі: ${AppConfig.appEnv}');
  }

  // Ініціалізація Firebase для поточної платформи (Web)
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Ініціалізація Supabase для роботи з хмарним файловим сховищем (Supabase Storage)
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabasePublishableKey,
  );

  // SentryFlutter.init автоматично налаштовує FlutterError.onError для помилок
  // фреймворку Flutter та PlatformDispatcher.instance.onError для помилок платформи/ізоляту
  await SentryFlutter.init(
    (options) {
      options.dsn = 'https://ad0c88f6721a3598eeca8a0864923a95@o4512316722315264.ingest.de.sentry.io/4512316728868944';
      options.environment = AppConfig.appEnv;
      options.tracesSampleRate = AppConfig.sentryTracesSampleRate;
    },
    appRunner: () => runApp(const App()),
  );
}
