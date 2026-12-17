import 'dart:io';

import '../lib/rental_logic.dart';

void main() {
  final logic = RentalLogic();

  const expectedLimit = 23;
  const customerName = 'Yossi';

  var checked = 0;
  var expectedAllowed = 0;
  var expectedRejected = 0;
  var mismatches = 0;

  for (var computers = 1; computers <= 5; computers++) {
    for (var hours = 1; hours <= 8; hours++) {
      for (final chargers in [false, true]) {
        for (final bags in [false, true]) {
          checked++;

          final description =
              '$computers מחשבים, '
              '$hours שעות, '
              'מטען=$chargers, '
              'תיק=$bags';

          final parseResult = logic.parseRequest(
            customerName,
            '$computers',
            '$hours',
            chargers,
            bags,
          );

          final usage = computers * hours;

          // מקרה שאמור להידחות בגלל המגבלה האישית
          if (usage > expectedLimit) {
            expectedRejected++;

            final correctError =
                parseResult.errors['limit'] ==
                    'חריגה בשעות שימוש מצטברות';

            if (parseResult.request != null ||
                !correctError) {
              mismatches++;

              print('אי־התאמה עבור $description');
              print(
                '  צפויה שגיאת מגבלה, '
                'התקבל: $parseResult',
              );
            }

            continue;
          }

          // מקרה שאמור להיות חוקי
          expectedAllowed++;

          if (parseResult.request == null) {
            mismatches++;

            print('אי־התאמה עבור $description');
            print(
              '  צפויה בקשה תקינה, '
              'התקבלו שגיאות: ${parseResult.errors}',
            );

            continue;
          }

          final actualQuote = logic.calculate(
            parseResult.request!,
          );

          // בניית התוצאה הצפויה באופן עצמאי
          final RentalRequest expectedRequest = (
            name: customerName,
            computers: computers,
            hours: hours,
            chargers: chargers,
            bags: bags,
          );

          final beforeDiscount =
              computers * hours * 1000;

          final accessoryPricePerComputer =
              (chargers ? 500 : 0) +
              (bags ? 800 : 0);

          final accessories =
              computers * accessoryPricePerComputer;

          final percent = computers >= 3
              ? 15
              : (hours >= 4 ? 10 : 0);

          final discount =
              beforeDiscount * percent ~/ 100;

          final RentalQuote expectedQuote = (
            request: expectedRequest,
            beforeDiscount: beforeDiscount,
            accessories: accessories,
            discount: discount,
            total:
                beforeDiscount +
                accessories -
                discount,
          );

          if (actualQuote != expectedQuote) {
            mismatches++;

            print('אי־התאמה עבור $description');
            print('  צפוי: $expectedQuote');
            print('  התקבל: $actualQuote');
          }
        }
      }
    }
  }

  print('מקרים שנבדקו: $checked');
  print(
    'מקרים שצריכים להתקבל: $expectedAllowed',
  );
  print(
    'מקרים שצריכים להידחות: $expectedRejected',
  );
  print('אי־התאמות: $mismatches');

  if (mismatches > 0) {
    exitCode = 1;
  }
}