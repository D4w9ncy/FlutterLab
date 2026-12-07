import 'package:flutter_test/flutter_test.dart';
import 'package:flutterlab/core/config/app_config.dart';

void main() {
  group('Lab 7: AppConfig Tests', () {
    test('AppConfig provides valid default values when dart-define is omitted', () {
      expect(AppConfig.appEnv, isNotEmpty);
      expect(AppConfig.appTitle, isNotEmpty);
      expect(AppConfig.sentryTracesSampleRate, greaterThan(0.0));
      expect(AppConfig.supabaseUrl, startsWith('https://'));
      expect(AppConfig.supabasePublishableKey, isNotEmpty);
    });
  });
}
