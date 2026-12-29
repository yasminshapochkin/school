import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_rental/main.dart';
import 'package:material_ui/material_ui.dart';

const _toastChannel = MethodChannel('PonnamKarthik/fluttertoast');
const _feedback = Duration(milliseconds: 3600);

// all the toasts that were shown in the current test
final toasts = <String>[];

Future<void> openApp(WidgetTester tester) async {
  toasts.clear();
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    _toastChannel,
    (call) {
      if (call.method == 'showToast') {
        toasts.add((call.arguments as Map)['msg'] as String);
      }
      // never completes, so the plugin doesn't start its own timer
      return Completer<Object?>().future;
    },
  );

  await tester.binding.setSurfaceSize(const Size(500, 1600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const RentalPage());
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pump();
}

// 3 computers, 4 hours, charger only: 15% discount, 117.00 total
Future<void> confirmRental(WidgetTester tester) async {
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), 'Yossi');
  await tester.enterText(fields.at(1), '3');
  await tester.enterText(fields.at(2), '4');
  await tester.tap(find.byType(CheckboxListTile).first);
  await tester.pump();
  await tapText(tester, 'חשב עלות');
  await tapText(tester, 'אישור השכרה');
  await tester.pumpAndSettle();
}

Finder answer(String text) => find.widgetWithText(FilledButton, text);

Future<void> choose(WidgetTester tester, String text) async {
  await tester.tap(answer(text));
  await tester.pump();
}

void main() {
  testWidgets('all correct answers give 3 of 3 and the summary',
      (tester) async {
    await openApp(tester);
    await confirmRental(tester);

    expect(find.text('שאלה 1 מתוך 3'), findsOneWidget);
    await choose(tester, 'מטען נוסף');
    expect(toasts.last, 'תשובה נכונה!');
    await tester.pump(_feedback);

    expect(find.text('שאלה 2 מתוך 3'), findsOneWidget);
    await choose(tester, '15%');
    expect(toasts.last, contains('3 מחשבים או יותר'));
    await tester.pump(_feedback);

    expect(find.text('שאלה 3 מתוך 3'), findsOneWidget);
    await choose(tester, '117.00 ₪');
    await tester.pump(_feedback);

    expect(find.text('תשובות נכונות: 3 מתוך 3'), findsOneWidget);
    expect(find.textContaining('השכרה על שם Yossi'), findsOneWidget);
    expect(find.textContaining('שאלה'), findsNothing);
  });

  testWidgets('wrong answers show the correct one', (tester) async {
    await openApp(tester);
    await confirmRental(tester);

    await choose(tester, 'תיק נשיאה');
    expect(toasts.last, 'טעות. התשובה הנכונה: מטען נוסף');
    await tester.pump(_feedback);

    await choose(tester, '20%');
    expect(toasts.last, contains('התשובה הנכונה: 15%'));
    expect(toasts.last, contains('3 מחשבים או יותר'));
    await tester.pump(_feedback);

    await choose(tester, '102.00 ₪');
    expect(toasts.last, contains('117.00 ₪'));
    await tester.pump(_feedback);

    expect(find.text('תשובות נכונות: 0 מתוך 3'), findsOneWidget);
  });

  testWidgets('a second tap during the feedback is ignored', (tester) async {
    await openApp(tester);
    await confirmRental(tester);

    await choose(tester, 'תיק נשיאה');
    final shown = toasts.length;
    await choose(tester, 'מטען נוסף');

    expect(toasts.length, shown);
    await tester.pump(_feedback);
    expect(find.text('שאלה 2 מתוך 3'), findsOneWidget);
  });

  testWidgets('new rental during the feedback resets the quiz',
      (tester) async {
    await openApp(tester);
    await confirmRental(tester);
    await choose(tester, 'מטען נוסף');

    await tapText(tester, 'השכרה חדשה');
    expect(find.textContaining('שאלה'), findsNothing);

    await confirmRental(tester);
    await tester.pump(_feedback);
    // the old timer must not move the new quiz
    expect(find.text('שאלה 1 מתוך 3'), findsOneWidget);

    await choose(tester, 'תיק נשיאה');
    await tester.pump(_feedback);
    await choose(tester, '20%');
    await tester.pump(_feedback);
    await choose(tester, '102.00 ₪');
    await tester.pump(_feedback);
    // the point from the first rental is not counted
    expect(find.text('תשובות נכונות: 0 מתוך 3'), findsOneWidget);
  });

  testWidgets('invalid actions show a toast', (tester) async {
    await openApp(tester);

    await tapText(tester, 'אישור השכרה');
    expect(toasts.last, contains('יש לחשב עלות'));

    await tapText(tester, 'חשב עלות');
    expect(toasts.last, 'יש להזין שם');

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Yossi');
    await tester.enterText(fields.at(1), '3');
    await tester.enterText(fields.at(2), '8');
    await tapText(tester, 'חשב עלות');
    expect(toasts.last, 'חריגה בשעות שימוש מצטברות');
  });
}
