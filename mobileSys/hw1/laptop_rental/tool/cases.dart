import 'dart:io';

import 'package:laptop_rental/rental_logic.dart';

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

          // מקרה שאמור להידחות בגלל המגבלה האישית.
          if (usage > expectedLimit) {
            expectedRejected++;

            final correctError =
                parseResult.errors['limit'] ==
                    'חריגה בשעות שימוש מצטברות';

            if (parseResult.request != null ||
                !correctError) {
              mismatches++;

              stdout.writeln(
                'אי־התאמה עבור $description',
              );

              stdout.writeln(
                '  צפויה שגיאת מגבלה, '
                'התקבל: $parseResult',
              );
            }

            stdout.writeln(
              '$checked. $description → נדחה',
            );

            continue;
          }

          // מקרה שאמור להיות חוקי.
          expectedAllowed++;

          if (parseResult.request == null) {
            mismatches++;

            stdout.writeln(
              'אי־התאמה עבור $description',
            );

            stdout.writeln(
              '  צפויה בקשה תקינה, '
              'התקבלו שגיאות: ${parseResult.errors}',
            );

            stdout.writeln(
              '$checked. $description → '
              'נכשל בפענוח',
            );

            continue;
          }

          final actualQuote = logic.calculate(
            parseResult.request!,
          );

          // בניית הבקשה הצפויה באופן עצמאי.
          final RentalRequest expectedRequest = (
            name: customerName,
            computers: computers,
            hours: hours,
            chargers: chargers,
            bags: bags,
          );

          // מחיר המחשבים לפני הנחה.
          final beforeDiscount =
              computers * hours * 1000;

          // מחיר הציוד הנלווה לכל מחשב.
          final accessoryPricePerComputer =
              (chargers ? 500 : 0) +
              (bags ? 800 : 0);

          final accessories =
              computers * accessoryPricePerComputer;

          // כאשר שתי ההנחות מתקיימות,
          // משתמשים רק בהנחה הגבוהה.
          final percent = computers >= 3
              ? 15
              : (hours >= 4 ? 10 : 0);

          // ההנחה חלה על המחשבים בלבד.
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

            stdout.writeln(
              'אי־התאמה עבור $description',
            );

            stdout.writeln(
              '  צפוי: $expectedQuote',
            );

            stdout.writeln(
              '  התקבל: $actualQuote',
            );
          }

          stdout.writeln(
            '$checked. $description → '
            '${logic.money(actualQuote.total)} ₪',
          );
        }
      }
    }
  }

  stdout.writeln();
  stdout.writeln('סיכום');
  stdout.writeln('------');

  stdout.writeln(
    'מקרים שנבדקו: $checked',
  );

  stdout.writeln(
    'מקרים שצריכים להתקבל: '
    '$expectedAllowed',
  );

  stdout.writeln(
    'מקרים שצריכים להידחות: '
    '$expectedRejected',
  );

  stdout.writeln(
    'אי־התאמות: $mismatches',
  );

  if (mismatches > 0) {
    exitCode = 1;
  }
}