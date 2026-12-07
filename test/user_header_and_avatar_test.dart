import 'package:flutter_test/flutter_test.dart';
import 'package:flutterlab/repositories/auth_repository.dart';

void main() {
  test('AuthRepository userNotifier value change test', () {
    expect(AuthRepository.instance.userNotifier, isNotNull);
    final initial = AuthRepository.instance.userNotifier.value;
    AuthRepository.instance.userNotifier.value = null;
    expect(AuthRepository.instance.userNotifier.value, isNull);
    AuthRepository.instance.userNotifier.value = initial;
  });
}