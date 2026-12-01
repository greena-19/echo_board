import 'package:flutter_test/flutter_test.dart';
import 'package:echo_board/utils/validators.dart';

void main() {
  group('Registration validation', () {
    test('Valid name is accepted', () {
      expect(Validators.name('Alex'), isNull);
    });

    test('Empty name is rejected', () {
      expect(Validators.name(''), isNotNull);
    });

    test('Valid email is accepted', () {
      expect(Validators.email('alex@example.com'), isNull);
    });

    test('Invalid email is rejected', () {
      expect(Validators.email('invalid-email'), isNotNull);
    });

    test('Short password is rejected', () {
      expect(Validators.password('123'), isNotNull);
    });

    test('Valid password is accepted', () {
      expect(Validators.password('Test1234'), isNull);
    });
  });
}
