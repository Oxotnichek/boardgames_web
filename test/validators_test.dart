import 'package:boardgames_web/validation/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('requiredText', () {
    test('пустая строка отклоняется', () {
      expect(requiredText(''), isNotNull);
      expect(requiredText('   '), isNotNull);
      expect(requiredText(null), isNotNull);
    });

    test('непустая строка принимается', () {
      expect(requiredText('Катан'), isNull);
    });
  });

  group('yearInRange / intInRange', () {
    test('год вне диапазона отклоняется', () {
      expect(yearInRange('1800'), isNotNull);
      expect(yearInRange('abc'), isNotNull);
    });

    test('год в диапазоне принимается', () {
      expect(yearInRange('2020'), isNull);
    });
  });

  group('emailFormat', () {
    test('некорректный e-mail отклоняется', () {
      expect(emailFormat('not-mail'), isNotNull);
      expect(emailFormat(''), isNotNull);
    });

    test('корректный e-mail принимается', () {
      expect(emailFormat('user@example.com'), isNull);
    });
  });

  group('skuFormat', () {
    test('пустой SKU отклоняется', () {
      expect(skuFormat(''), isNotNull);
    });

    test('слишком длинный SKU отклоняется', () {
      expect(skuFormat('x' * 40), isNotNull);
    });
  });
}
