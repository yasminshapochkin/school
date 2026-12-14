import 'dart:io';

import '../lib/rental_logic.dart';

void main() {
  final logic = RentalLogic();

  var checked = 0;
  var expectedAllowed = 0;
  var expectedRejected = 0;
  var mismatches = 0;

  for (var computers = 1; computers <= 5; computers++) {
    for (var hours = 1; hours <= 8; hours++) {
      for (final chargers in [false, true]) {
        for (final bags in [false, true]) {
          checked++;

          final result = logic.calcPrice(
            '$computers',
            '$hours',
            chargers,
            bags,
          );

          final description =
              '$computers מחשבים, $hours שעות, מטען=$chargers, תיק=$bags';

          final usage = computers * hours;
          if (usage > 23) {
            expectedRejected++;

            if (result.rental != null ||
                result.error != 'חריגה בשעות שימוש מצטברות') {
              mismatches++;
              print('אי־התאמה עבור $description');
              print('  צפויה שגיאת מגבלה, התקבל: $result');
            }
            continue;
          }

          expectedAllowed++;

          // Expected prices are calculated independently, in agorot.
          final laptopSum = computers * hours * 1000;
          final accessoryPricePerComputer =
              (chargers ? 500 : 0) + (bags ? 800 : 0);
          final acsPrice = computers * accessoryPricePerComputer;
          final percent = computers >= 3 ? 15 : (hours >= 4 ? 10 : 0);
          final discount = laptopSum * percent ~/ 100;

          final Rental expected = (
            numComp: computers,
            chargers: chargers,
            bags: bags,
            laptopSum: laptopSum,
            acsPrice: acsPrice,
            discount: discount,
            total: laptopSum + acsPrice - discount,
          );

          if (result.error != null || result.rental != expected) {
            mismatches++;
            print('אי־התאמה עבור $description');
            print('  צפוי: $expected');
            print('  התקבל: $result');
          }
        }
      }
    }
  }

  print('מקרים שנבדקו: $checked');
  print('מקרים שצריכים להתקבל: $expectedAllowed');
  print('מקרים שצריכים להידחות: $expectedRejected');
  print('אי־התאמות: $mismatches');

  if (mismatches > 0) {
    exitCode = 1;
  }
}