import 'package:flutter_test/flutter_test.dart';
import 'package:laptop_rental/rental_logic.dart';
import 'package:laptop_rental/rental_quiz.dart';

void main() {
  final logic = RentalLogic();

  test('every rental gets 3 questions with 4 different answers', () {
    for (var computers = 1; computers <= 5; computers++) {
      for (var hours = 1; hours <= 8; hours++) {
        for (final chargers in [false, true]) {
          for (final bags in [false, true]) {
            final quote = logic.calculate((
              name: 'Yossi',
              computers: computers,
              hours: hours,
              chargers: chargers,
              bags: bags,
            ));
            final questions = buildQuizQuestions(quote);

            expect(questions.length, 3);
            for (final question in questions) {
              expect(question.answers.toSet().length, 4);
            }

            String correct(int i) =>
                questions[i].answers[questions[i].correctIndex];

            expect(correct(0).contains('מטען'), chargers);
            expect(correct(0).contains('תיק'), bags);
            expect(correct(1), '${logic.discountPercent(computers, hours)}%');
            expect(correct(2), '${logic.money(quote.total)} ₪');
          }
        }
      }
    }
  });

  test('summary contains all the rental details', () {
    final quote = logic.calculate((
      name: 'Yossi',
      computers: 3,
      hours: 4,
      chargers: true,
      bags: true,
    ));

    expect(
      buildRentalSummary(quote),
      'השכרה על שם Yossi: 3 מחשבים למשך 4 שעות, '
      'ציוד נלווה: מטען נוסף ותיק נשיאה, הנחה: 15%, מחיר סופי: 141.00 ₪',
    );
  });
}
