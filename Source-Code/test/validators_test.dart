import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/utils/validators.dart';

void main() {
  group('Validators.validateName', () {
    test('rejects empty, short, and invalid names', () {
      expect(Validators.validateName(''), isNotNull);
      expect(Validators.validateName('A'), isNotNull);
      expect(Validators.validateName('Asha123'), isNotNull);
      expect(Validators.validateName('A' * 81), isNotNull);
    });

    test('accepts standard and hyphenated/apostrophe names', () {
      expect(Validators.validateName('Asha Verma'), isNull);
      expect(Validators.validateName("Mary-Jane O'Connor"), isNull);
      expect(Validators.validateName('Dr. Rao'), isNull);
      expect(Validators.isValidName('Asha'), isTrue);
    });
  });

  group('Validators.validateEmail', () {
    test('rejects empty, spaced, or malformed emails', () {
      expect(Validators.validateEmail(''), isNotNull);
      expect(Validators.validateEmail('user @domain.com'), isNotNull);
      expect(Validators.validateEmail('user..name@domain.com'), isNotNull);
      expect(Validators.validateEmail('not-an-email'), isNotNull);
    });

    test('accepts valid emails', () {
      expect(Validators.validateEmail('asha@volentra.org'), isNull);
      expect(Validators.validateEmail('  first.last+tag@sub.example.co  '), isNull);
      expect(Validators.isValidEmail('asha@volentra.org'), isTrue);
    });
  });

  group('Validators.validatePassword', () {
    test('enforces length, case, and digit requirements', () {
      expect(Validators.validatePassword(''), isNotNull);
      expect(Validators.validatePassword('Short1'), isNotNull);
      expect(Validators.validatePassword('alllowercase1'), isNotNull);
      expect(Validators.validatePassword('ALLUPPERCASE1'), isNotNull);
      expect(Validators.validatePassword('NoDigitsHere'), isNotNull);
    });

    test('accepts compliant passwords and scores strength', () {
      expect(Validators.validatePassword('Volentra1'), isNull);
      expect(Validators.validatePassword('Volentra!1'), isNull);
      expect(Validators.passwordStrength(''), 0);
      expect(Validators.passwordStrength('abc'), 1);
      expect(Validators.passwordStrength('Volentra1'), 3);
      expect(Validators.passwordStrength('Volentra!1'), 4);
    });
  });

  group('Validators.validateLoginPassword', () {
    test('allows existing passwords of at least 6 characters', () {
      expect(Validators.validateLoginPassword(''), isNotNull);
      expect(Validators.validateLoginPassword('12345'), isNotNull);
      expect(Validators.validateLoginPassword('123456'), isNull);
    });
  });

  group('Validators.validateConfirmPassword', () {
    test('rejects empty or mismatched confirmation', () {
      expect(Validators.validateConfirmPassword('', 'Volentra1'), isNotNull);
      expect(
        Validators.validateConfirmPassword('Volentra2', 'Volentra1'),
        isNotNull,
      );
      expect(Validators.isValidConfirmPassword('Volentra2', 'Volentra1'), isFalse);
    });

    test('accepts exact match', () {
      expect(
        Validators.validateConfirmPassword('Volentra1', 'Volentra1'),
        isNull,
      );
      expect(Validators.isValidConfirmPassword('Volentra1', 'Volentra1'), isTrue);
    });
  });
}
