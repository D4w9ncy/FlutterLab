import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutterlab/app/app.dart';
import 'package:flutterlab/features/auth/login_screen.dart';
import 'package:flutterlab/features/auth/password_recovery_screen.dart';
import 'package:flutterlab/features/auth/register_screen.dart';

void main() {
  testWidgets('Auth screens and validation navigation test', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    // 1. Початковий запуск застосунку (екран Вхід)
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Вхід'), findsWidgets);
    expect(find.text('Увійти'), findsOneWidget);

    // 2. Валідація порожніх полів на екрані Входу
    final enterButton = find.text('Увійти');
    await tester.ensureVisible(enterButton);
    await tester.tap(enterButton);
    await tester.pumpAndSettle();

    // Залишаємось на екрані входу, з'явились помилки валідації
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Введіть адресу електронної пошти.'), findsOneWidget);
    expect(find.text('Введіть пароль.'), findsOneWidget);

    // 3. Перехід на екран Реєстрації
    final registerButton = find.text('Створити акаунт');
    expect(registerButton, findsOneWidget);
    await tester.ensureVisible(registerButton);
    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(find.text('Реєстрація'), findsWidgets);

    // 4. Валідація на екрані Реєстрації
    final submitRegister = find.text('Зареєструватися');
    await tester.ensureVisible(submitRegister);
    await tester.tap(submitRegister);
    await tester.pumpAndSettle();

    expect(find.text('Введіть ім\'я.'), findsOneWidget);
    expect(find.text('Введіть адресу електронної пошти.'), findsOneWidget);

    // 5. Повернення на екран Входу
    final loginLink = find.text('Увійти');
    expect(loginLink, findsOneWidget);
    await tester.ensureVisible(loginLink);
    await tester.tap(loginLink);
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);

    // 6. Перехід на екран відновлення пароля
    final forgotPassword = find.text('Забули пароль?');
    expect(forgotPassword, findsOneWidget);
    await tester.ensureVisible(forgotPassword);
    await tester.tap(forgotPassword);
    await tester.pumpAndSettle();

    expect(find.byType(PasswordRecoveryScreen), findsOneWidget);
    expect(find.text('Відновлення пароля'), findsWidgets);

    // 7. Повернення до входу
    final backToLogin = find.text('Назад до входу');
    expect(backToLogin, findsOneWidget);
    await tester.ensureVisible(backToLogin);
    await tester.tap(backToLogin);
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
  });
}