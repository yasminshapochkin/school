import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_rental/main.dart';

Future<void> openApp(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(
    const Size(500, 1000),
  );

  addTearDown(
    () => tester.binding.setSurfaceSize(null),
  );

  await tester.pumpWidget(
    const RentalPage(),
  );
}

Future<void> enterRental(
  WidgetTester tester, {
  String name = 'Yossi',
  String computers = '3',
  String hours = '4',
}) async {
  final fields = find.byType(TextField);

  await tester.enterText(
    fields.at(0),
    name,
  );

  await tester.enterText(
    fields.at(1),
    computers,
  );

  await tester.enterText(
    fields.at(2),
    hours,
  );

  await tester.pump();
}

Future<void> tapButton(
  WidgetTester tester,
  String label,
) async {
  final buttonText = find.text(label);

  expect(buttonText, findsOneWidget);

  await tester.tap(buttonText);
  await tester.pumpAndSettle();
}

void expectPriceRow(
  String label,
  String amount,
) {
  final row = find.widgetWithText(
    ListTile,
    label,
  );

  expect(row, findsOneWidget);

  expect(
    find.descendant(
      of: row,
      matching: find.text(amount),
    ),
    findsOneWidget,
  );
}

void main() {
  const totalLabel = 'מחיר סופי לתשלום';
  const calculateButton = 'חשב עלות';
  const confirmButton = 'אישור השכרה';
  const newRentalButton = 'השכרה חדשה';

  testWidgets(
    'calculation displays all four amounts with two decimals',
    (tester) async {
      await openApp(tester);
      await enterRental(tester);

      final accessories =
          find.byType(CheckboxListTile);

      await tester.tap(accessories.at(0));
      await tester.pump();

      await tester.tap(accessories.at(1));
      await tester.pump();

      await tapButton(
        tester,
        calculateButton,
      );

      expectPriceRow(
        'השכרת מחשבים לפני הנחה',
        '120.00 ₪',
      );

      expectPriceRow(
        'ציוד נלווה',
        '39.00 ₪',
      );

      expectPriceRow(
        'סכום ההנחה',
        '18.00 ₪',
      );

      expectPriceRow(
        totalLabel,
        '141.00 ₪',
      );
    },
  );

  testWidgets(
    'confirmation before calculation shows an error',
    (tester) async {
      await openApp(tester);
      await enterRental(tester);

      await tapButton(
        tester,
        confirmButton,
      );

      expect(
        find.textContaining('יש לחשב עלות'),
        findsOneWidget,
      );

      expect(
        find.text(totalLabel),
        findsNothing,
      );

      expect(
        find.byType(SnackBar),
        findsNothing,
      );
    },
  );

  testWidgets(
    'invalid hours show an error and no price',
    (tester) async {
      await openApp(tester);

      await enterRental(
        tester,
        hours: 'abc',
      );

      await tapButton(
        tester,
        calculateButton,
      );

      final hoursField =
          tester.widget<TextField>(
        find.byType(TextField).at(2),
      );

      expect(
        hoursField.decoration?.errorText,
        'מספר השעות חייב להיות מספר שלם',
      );

      expect(
        find.text(totalLabel),
        findsNothing,
      );
    },
  );

  testWidgets(
    'changing an accessory hides price and requires recalculation',
    (tester) async {
      await openApp(tester);

      await enterRental(
        tester,
        computers: '2',
        hours: '3',
      );

      await tapButton(
        tester,
        calculateButton,
      );

      expectPriceRow(
        totalLabel,
        '60.00 ₪',
      );

      await tester.tap(
        find.byType(CheckboxListTile).first,
      );

      await tester.pumpAndSettle();

      expect(
        find.text(totalLabel),
        findsNothing,
      );

      expect(
        find.textContaining(
          'הפרטים השתנו',
        ),
        findsOneWidget,
      );

      await tapButton(
        tester,
        confirmButton,
      );

      expect(
        find.textContaining(
          'יש לחשב מחדש',
        ),
        findsWidgets,
      );

      expect(
        find.byType(SnackBar),
        findsNothing,
      );

      await tapButton(
        tester,
        calculateButton,
      );

      expectPriceRow(
        totalLabel,
        '70.00 ₪',
      );

      expect(
        find.textContaining(
          'הפרטים השתנו',
        ),
        findsNothing,
      );
    },
  );

  testWidgets(
    'confirmation locks form and works only once',
    (tester) async {
      await openApp(tester);
      await enterRental(tester);

      await tester.tap(
        find.byType(CheckboxListTile).first,
      );

      await tester.pump();

      await tapButton(
        tester,
        calculateButton,
      );

      await tapButton(
        tester,
        confirmButton,
      );

      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text(
            'ההשכרה אושרה',
          ),
        ),
        findsOneWidget,
      );

      for (final field
          in tester.widgetList<TextField>(
        find.byType(TextField),
      )) {
        expect(
          field.enabled,
          isFalse,
        );
      }

      for (final checkbox
          in tester.widgetList<CheckboxListTile>(
        find.byType(CheckboxListTile),
      )) {
        expect(
          checkbox.onChanged,
          isNull,
        );
      }

      await tapButton(
        tester,
        confirmButton,
      );

      expect(
        find.textContaining(
          'כבר אושרה',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'new rental resets the complete form',
    (tester) async {
      await openApp(tester);
      await enterRental(tester);

      await tester.tap(
        find.byType(CheckboxListTile).first,
      );

      await tester.pump();

      await tapButton(
        tester,
        calculateButton,
      );

      await tapButton(
        tester,
        confirmButton,
      );

      await tapButton(
        tester,
        newRentalButton,
      );

      expect(
        find.text(totalLabel),
        findsNothing,
      );

      expect(
        find.textContaining(
          'כבר אושרה',
        ),
        findsNothing,
      );

      for (final field
          in tester.widgetList<TextField>(
        find.byType(TextField),
      )) {
        expect(
          field.controller!.text,
          isEmpty,
        );

        expect(
          field.enabled,
          isTrue,
        );
      }

      for (final checkbox
          in tester.widgetList<CheckboxListTile>(
        find.byType(CheckboxListTile),
      )) {
        expect(
          checkbox.value,
          isFalse,
        );

        expect(
          checkbox.onChanged,
          isNotNull,
        );
      }

      await enterRental(tester);

      await tapButton(
        tester,
        calculateButton,
      );

      await tapButton(
        tester,
        confirmButton,
      );

      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text(
            'ההשכרה אושרה',
          ),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'personal limit rejects 24 accumulated hours',
    (tester) async {
      await openApp(tester);

      await enterRental(
        tester,
        computers: '3',
        hours: '8',
      );

      await tapButton(
        tester,
        calculateButton,
      );

      expect(
        find.text(
          'חריגה בשעות שימוש מצטברות',
        ),
        findsOneWidget,
      );

      expect(
        find.text(totalLabel),
        findsNothing,
      );

      await tapButton(
        tester,
        confirmButton,
      );

      expect(
        find.text(
          'חריגה בשעות שימוש מצטברות',
        ),
        findsOneWidget,
      );

      expect(
        find.byType(SnackBar),
        findsNothing,
      );
    },
  );
}