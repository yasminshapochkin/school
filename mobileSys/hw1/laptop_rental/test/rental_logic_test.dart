import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_rental/rental_logic.dart';

void main() {
  final logic = RentalLogic();

  group('parseWhole', () {
    test(
      'accepts digits, leading zeros, and surrounding spaces',
      () {
        expect(logic.parseWhole('3'), 3);
        expect(logic.parseWhole('03'), 3);
        expect(logic.parseWhole(' 3 '), 3);
      },
    );

    for (final input in [
      '',
      '  ',
      '2.5',
      '3.0',
      '-1',
      '+3',
      '09a',
      '1e2',
    ]) {
      test('rejects "$input"', () {
        expect(logic.parseWhole(input), isNull);
      });
    }
  });

  group('RentalRequest equality', () {
    test('equal requests have equal values and hash codes', () {
      final RentalRequest first = (
        name: 'Yossi',
        computers: 2,
        hours: 3,
        chargers: false,
        bags: false,
      );

      final RentalRequest second = (
        name: 'Yossi',
        computers: 2,
        hours: 3,
        chargers: false,
        bags: false,
      );

      expect(first, second);
      expect(first.hashCode, second.hashCode);
    });

    test('different requests are not equal', () {
      final RentalRequest first = (
        name: 'Yossi',
        computers: 2,
        hours: 3,
        chargers: false,
        bags: false,
      );

      final RentalRequest second = (
        name: 'Yossi',
        computers: 3,
        hours: 3,
        chargers: false,
        bags: false,
      );

      expect(first, isNot(second));
    });
  });

  group('discountPercent', () {
    test('two computers for three hours get no discount', () {
      expect(logic.discountPercent(2, 3), 0);
    });

    test('four hours get 10 percent discount', () {
      expect(logic.discountPercent(2, 4), 10);
    });

    test('three computers get 15 percent discount', () {
      expect(logic.discountPercent(3, 1), 15);
    });

    test(
      'when both rules apply only the higher discount is used',
      () {
        expect(logic.discountPercent(3, 4), 15);
      },
    );
  });

  group('money', () {
    test('formats agorot with exactly two decimal places', () {
      expect(logic.money(0), '0.00');
      expect(logic.money(50), '0.50');
      expect(logic.money(12345), '123.45');
    });
  });

  group('parseRequest', () {
    test('creates a valid request', () {
      final result = logic.parseRequest(
        ' Yossi ',
        '2',
        '3',
        false,
        false,
      );

      expect(result.errors, isEmpty);
      expect(result.request, isNotNull);

      final request = result.request!;

      expect(request.name, 'Yossi');
      expect(request.computers, 2);
      expect(request.hours, 3);
      expect(request.chargers, isFalse);
      expect(request.bags, isFalse);
    });

    test('returns a name error', () {
      final result = logic.parseRequest(
        '   ',
        '2',
        '3',
        false,
        false,
      );

      expect(result.request, isNull);
      expect(result.errors['name'], 'יש להזין שם');
    });

    test('returns a computer range error', () {
      for (final input in ['0', '6']) {
        final result = logic.parseRequest(
          'Yossi',
          input,
          '2',
          false,
          false,
        );

        expect(result.request, isNull);
        expect(
          result.errors['computers'],
          'מספר המחשבים חייב להיות בין 1 ל-5',
        );
      }
    });

    test('returns a non-integer computer error', () {
      final result = logic.parseRequest(
        'Yossi',
        '2.5',
        '2',
        false,
        false,
      );

      expect(result.request, isNull);
      expect(
        result.errors['computers'],
        'מספר המחשבים חייב להיות מספר שלם',
      );
    });

    test('returns an hours range error', () {
      for (final input in ['0', '9']) {
        final result = logic.parseRequest(
          'Yossi',
          '1',
          input,
          false,
          false,
        );

        expect(result.request, isNull);
        expect(
          result.errors['hours'],
          'מספר השעות חייב להיות בין 1 ל-8',
        );
      }
    });

    test('returns a non-integer hours error', () {
      final result = logic.parseRequest(
        'Yossi',
        '1',
        'abc',
        false,
        false,
      );

      expect(result.request, isNull);
      expect(
        result.errors['hours'],
        'מספר השעות חייב להיות מספר שלם',
      );
    });

    test('returns multiple field errors together', () {
      final result = logic.parseRequest(
        '',
        '2.5',
        'abc',
        false,
        false,
      );

      expect(result.request, isNull);
      expect(result.errors['name'], isNotNull);
      expect(result.errors['computers'], isNotNull);
      expect(result.errors['hours'], isNotNull);
    });
  });

  group('calculate', () {
    test(
      'two computers for three hours without accessories cost 6000',
      () {
        final RentalRequest request = (
          name: 'Yossi',
          computers: 2,
          hours: 3,
          chargers: false,
          bags: false,
        );

        final quote = logic.calculate(request);

        expect(quote.request, request);
        expect(quote.beforeDiscount, 6000);
        expect(quote.accessories, 0);
        expect(quote.discount, 0);
        expect(quote.total, 6000);
      },
    );

    test(
      'discount applies only to computers when both accessories are selected',
      () {
        final RentalRequest request = (
          name: 'Yossi',
          computers: 3,
          hours: 4,
          chargers: true,
          bags: true,
        );

        final quote = logic.calculate(request);

        expect(quote.request.chargers, isTrue);
        expect(quote.request.bags, isTrue);
        expect(quote.beforeDiscount, 12000);
        expect(quote.accessories, 3900);
        expect(quote.discount, 1800);
        expect(quote.total, 14100);
      },
    );

    test(
      'accessory cost depends on computer count and not hours',
      () {
        final RentalRequest shortRequest = (
          name: 'Yossi',
          computers: 2,
          hours: 1,
          chargers: true,
          bags: true,
        );

        final RentalRequest longRequest = (
          name: 'Yossi',
          computers: 2,
          hours: 4,
          chargers: true,
          bags: true,
        );

        final shortQuote = logic.calculate(shortRequest);
        final longQuote = logic.calculate(longRequest);

        expect(shortQuote.accessories, 2600);
        expect(longQuote.accessories, 2600);
      },
    );

    test(
      'one computer for five hours with charger costs 5000',
      () {
        final RentalRequest request = (
          name: 'Yossi',
          computers: 1,
          hours: 5,
          chargers: true,
          bags: false,
        );

        final quote = logic.calculate(request);

        expect(quote.beforeDiscount, 5000);
        expect(quote.accessories, 500);
        expect(quote.discount, 500);
        expect(quote.total, 5000);
      },
    );
  });

  group('personalLimit', () {
    test('the limit for this submission is 23', () {
      expect(RentalLogic.personalLimit(), 23);
    });

    test('three computers for seven hours are allowed', () {
      final result = logic.parseRequest(
        'Yossi',
        '3',
        '7',
        false,
        false,
      );

      expect(result.errors, isEmpty);
      expect(result.request, isNotNull);
    });

    test(
      'three computers for eight hours exceed the personal limit',
      () {
        final result = logic.parseRequest(
          'Yossi',
          '3',
          '8',
          false,
          false,
        );

        expect(result.request, isNull);
        expect(
          result.errors['limit'],
          'חריגה בשעות שימוש מצטברות',
        );
      },
    );

    test('exactly at the personal limit is allowed', () {
      final result = logic.parseRequest(
        'Yossi',
        '1',
        '8',
        false,
        false,
      );

      expect(result.errors, isEmpty);
      expect(result.request, isNotNull);
    });
  });
}