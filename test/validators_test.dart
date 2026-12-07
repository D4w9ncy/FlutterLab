import 'package:flutter_test/flutter_test.dart';
import 'package:flutterlab/utils/validators.dart';

void main() {
  group('Validators Test Suite', () {
    test('validateName checks', () {
      expect(Validators.validateName(null), isNotNull);
      expect(Validators.validateName(''), isNotNull);
      expect(Validators.validateName('A'), isNotNull);
      expect(Validators.validateName('Артем'), isNull);
    });

    test('validateEmail checks', () {
      expect(Validators.validateEmail(null), isNotNull);
      expect(Validators.validateEmail(''), isNotNull);
      expect(Validators.validateEmail('invalid-email'), isNotNull);
      expect(Validators.validateEmail('user@test.com'), isNull);
      expect(Validators.validateEmail('user@пошта.укр'), isNull);
    });

    test('validatePassword checks', () {
      expect(Validators.validatePassword(null), isNotNull);
      expect(Validators.validatePassword('1234567'), isNotNull);
      expect(Validators.validatePassword('12345678'), isNull);
    });

    test('validateConfirmPassword checks', () {
      expect(Validators.validateConfirmPassword(null, 'secret123'), isNotNull);
      expect(Validators.validateConfirmPassword('wrong', 'secret123'), isNotNull);
      expect(Validators.validateConfirmPassword('secret123', 'secret123'), isNull);
    });

    test('validateNewPassword checks', () {
      expect(Validators.validateNewPassword(null, 'oldPass123'), isNotNull);
      expect(Validators.validateNewPassword('12345', 'oldPass123'), isNotNull);
      expect(Validators.validateNewPassword('oldPass123', 'oldPass123'), isNotNull);
      expect(Validators.validateNewPassword('newSecret123', 'oldPass123'), isNull);
    });

    test('validatePhotoUrl checks', () {
      expect(Validators.validatePhotoUrl(null), isNotNull);
      expect(Validators.validatePhotoUrl(''), isNotNull);
      expect(Validators.validatePhotoUrl('http://example.com/pic.png'), isNotNull);
      expect(Validators.validatePhotoUrl('https://example.com/pic.png'), isNull);
    });
  });
}
