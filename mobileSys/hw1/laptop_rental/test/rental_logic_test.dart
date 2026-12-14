import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_rental/rental_logic.dart';

void main() {
  final logic = RentalLogic();

  group('parseWhole', () {
    test('accepts digits, leading zeros, and surrounding spaces', () {
      expect(logic.parseWhole('3'), 3);
      expect(logic.parseWhole('03'), 3);
      expect(logic.parseWhole(' 3 '), 3);
    });

    for (final input in ['', '  ', '2.5', '3.0', '-1', '+3', '09a', '1e2']) {
      test('rejects "$input"', () {
        expect(logic.parseWhole(input), isNull);
      });
    }
  });

  group('discount rules', () {
    test('two computers for three hours get no discount', () {
      expect(logic.calcDiscount(2, 3), 0);
    });

    test('four hours get 100 agorot off per computer per hour', () {
      expect(logic.calcDiscount(2, 4), 100);
    });

    test('three computers get 150 agorot off per computer per hour', () {
      expect(logic.calcDiscount(3, 1), 150);
    });

    test('when both rules apply, only the higher discount is used', () {
      expect(logic.calcDiscount(3, 4), 150);
    });
  });

  group('price calculation', () {
    test('two computers for three hours without accessories cost 6000', () {
      final result = logic.calcPrice('2', '3', false, false);

      expect(result.error, isNull);
      final rental = result.rental!;
      expect(rental.numComp, 2);
      expect(rental.laptopSum, 6000);
      expect(rental.acsPrice, 0);
      expect(rental.discount, 0);
      expect(rental.total, 6000);
    });

    test('discount applies only to computers when both accessories are selected',
        () {
      final result = logic.calcPrice('3', '4', true, true);

      expect(result.error, isNull);
      final rental = result.rental!;
      expect(rental.chargers, isTrue);
      expect(rental.bags, isTrue);
      expect(rental.laptopSum, 12000);
      expect(rental.acsPrice, 3900);
      expect(rental.discount, 1800);
      expect(rental.total, 14100);
    });

    test('accessory cost depends on computer count and stays fixed across hours',
        () {
      final shortRental = logic.calcPrice('2', '1', true, true);
      final longRental = logic.calcPrice('2', '4', true, true);

      expect(shortRental.error, isNull);
      expect(longRental.error, isNull);
      expect(shortRental.rental!.acsPrice, 2600);
      expect(longRental.rental!.acsPrice, 2600);
    });

    test('one computer for five hours with a charger costs 5000', () {
      final result = logic.calcPrice('1', '5', true, false);

      expect(result.error, isNull);
      final rental = result.rental!;
      expect(rental.laptopSum, 5000);
      expect(rental.acsPrice, 500);
      expect(rental.discount, 500);
      expect(rental.total, 5000);
    });
  });

  group('input validation', () {
    test('accepts a name with surrounding spaces', () {
      expect(logic.nameInputValidation(' Yossi '), isNull);
    });

    test('rejects a blank name', () {
      expect(logic.nameInputValidation('   '), 'יש להזין שם');
    });

    test('rejects a computer count outside the allowed range', () {
      for (final input in ['0', '6']) {
        final result = logic.calcPrice(input, '2', false, false);
        expect(result.rental, isNull);
        expect(result.error, 'מספר המחשבים חייב להיות בין 1 ל-5');
      }
    });

    test('rejects a non-integer computer count', () {
      final result = logic.calcPrice('2.5', '2', false, false);

      expect(result.rental, isNull);
      expect(result.error, 'מספר המחשבים חייב להיות מספר שלם');
    });

    test('rejects hours outside the allowed range', () {
      for (final input in ['0', '9']) {
        final result = logic.calcPrice('1', input, false, false);
        expect(result.rental, isNull);
        expect(result.error, 'מספר השעות חייב להיות בין 1 ל-8');
      }
    });

    test('rejects non-integer hours', () {
      final result = logic.calcPrice('1', 'abc', false, false);

      expect(result.rental, isNull);
      expect(result.error, 'מספר השעות חייב להיות מספר שלם');
    });
  });

  group('personal limit', () {
    test('the limit for this submission is 23', () {
      expect(RentalLogic.personalLimit, 23);
    });

    test('three computers for seven hours are allowed', () {
      final result = logic.calcPrice('3', '7', false, false);

      expect(result.error, isNull);
      expect(result.rental, isNotNull);
    });

    test('three computers for eight hours exceed the personal limit', () {
      final result = logic.calcPrice('3', '8', false, false);

      expect(result.rental, isNull);
      expect(result.error, 'חריגה בשעות שימוש מצטברות');
    });
  });
}