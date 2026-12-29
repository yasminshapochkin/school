# HW2 – Rental quiz: summary

HW2 adds a three-question quiz to the HW1 laptop rental screen. The quiz starts
after a rental is confirmed. The app still has one screen.

## Files

| File | What it does |
|---|---|
| `lib/rental_logic.dart` | HW1 logic: validation, prices, discount, personal limit. Not changed. |
| `lib/rental_quiz.dart` | Builds the questions and the summary sentence. No UI code. |
| `lib/main.dart` | The screen: form, toasts, quiz card, result card. |
| `pubspec.yaml` | Added the `fluttertoast` package. |
| `test/rental_quiz_test.dart` | Tests the questions for every combination of computers, hours and accessories. |
| `test/quiz_flow_test.dart` | Tests the quiz on the screen. |
| `test/flutter_test_config.dart` | Replaces the real toast with a fake one in tests. |

## How each requirement is met

### Rental and confirmation
- **Toast on invalid input:** `_showErrorToast()` shows the first error. The
  fields still show all the errors, as in HW1.
- **SnackBar:** the same "ההשכרה אושרה" message as in HW1.
- **Log:** `dev.log(summary, name: 'Rental')` writes the summary sentence from
  `buildRentalSummary`.
- **Quiz start:** `_confirmRental()` builds the questions from the confirmed quote
  and scrolls down to the quiz.

### Questions (`rental_quiz.dart`)
1. **Accessories:** none, charger, bag, or both.
2. **Discount:** 0%, 10%, 15%, 20%. 20% is never correct; it completes the four
   options.
3. **Final price:** `calculate` runs once for each accessory option, with the same
   computers and hours.

`_accessoryIndex` turns the two checkboxes into a number from 0 to 3. Questions 1
and 3 list their answers in that order, so it is the correct answer for both.

### Answer and feedback (`main.dart`)
- **`_answerQuestion(index)`** locks the buttons, updates the score, shows the toast
  and starts a 3.5 second timer.
- **The toast** says if the answer is correct. After a mistake it shows the correct
  answer. In the discount question it also has a short explanation.
- **`_nextQuestion()`** runs when the timer ends. It shows the next question, or
  the result after the last one.

### End of the quiz
`_buildResultCard()` shows the number of correct answers out of 3 and the summary
sentence.

## Cases handled
- **Double tap on an answer:** ignored, because `_answerLocked` is on.
- **New rental in the middle of the quiz:** `_newRental()` cancels the timer and
  resets the quiz and the score, so the old quiz can't affect the new one.
- **Closing the screen during feedback:** the timer is cancelled in `dispose()`.
- **Changing details after calculating:** a new calculation is needed before
  confirming, as in HW1.
- **Confirming twice:** shows an error, and the quiz continues.

## Good to know
- Flutter has no built-in Toast. `fluttertoast` supports Android, iOS and web, but
  **not** the Windows desktop app.
- The price card and the form stay visible during the quiz, so the user can see the
  answers there. The instructions don't say to hide them.
- Discount explanations are short because new Android versions cut a toast after
  two lines.

## Run and test
```
flutter pub get
flutter run
flutter test
```
