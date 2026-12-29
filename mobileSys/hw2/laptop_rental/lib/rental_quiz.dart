import 'rental_logic.dart';

typedef Question = ({
  String text,
  List<String> answers,
  int correctIndex,
  String explanation,
});

final _logic = RentalLogic();

// the order matters: 0 = none, 1 = charger, 2 = bag, 3 = both
const _accessoryOptions = [
  'ללא ציוד נלווה',
  'מטען נוסף',
  'תיק נשיאה',
  'מטען נוסף ותיק נשיאה',
];

// the real discount rates (0, 10, 15) and one wrong option (20)
const _discountOptions = [0, 10, 15, 20];

// the place of the chosen accessories in _accessoryOptions
int _accessoryIndex(RentalRequest request) {
  return (request.chargers ? 1 : 0) + (request.bags ? 2 : 0);
}

String _price(int agorot) => '${_logic.money(agorot)} ₪';

List<Question> buildQuizQuestions(RentalQuote quote) {
  return [
    _accessoriesQuestion(quote.request),
    _discountQuestion(quote.request),
    _priceQuestion(quote.request),
  ];
}

Question _accessoriesQuestion(RentalRequest request) {
  return (
    text: 'איזה ציוד נלווה נבחר בהשכרה?',
    answers: _accessoryOptions,
    correctIndex: _accessoryIndex(request),
    explanation: '',
  );
}

Question _discountQuestion(RentalRequest request) {
  final percent = _logic.discountPercent(request.computers, request.hours);

  return (
    text: 'מה שיעור ההנחה שניתן על השכרת המחשבים?',
    answers: [for (final option in _discountOptions) '$option%'],
    correctIndex: _discountOptions.indexOf(percent),
    explanation: _discountExplanation(percent),
  );
}

// short, because android cuts a toast after two lines
String _discountExplanation(int percent) {
  return switch (percent) {
    15 => '3 מחשבים או יותר מזכים ב-15% הנחה',
    10 => '4 שעות או יותר מזכות ב-10% הנחה',
    _ => 'אין הנחה מתחת ל-3 מחשבים ול-4 שעות',
  };
}

Question _priceQuestion(RentalRequest request) {
  final answers = <String>[];

  // same computers and hours, with each one of the accessory options
  for (var i = 0; i < _accessoryOptions.length; i++) {
    final option = _logic.calculate((
      name: request.name,
      computers: request.computers,
      hours: request.hours,
      chargers: i == 1 || i == 3,
      bags: i == 2 || i == 3,
    ));
    answers.add(_price(option.total));
  }

  return (
    text: 'מה המחיר הסופי לתשלום?',
    answers: answers,
    correctIndex: _accessoryIndex(request),
    explanation: '',
  );
}

String buildRentalSummary(RentalQuote quote) {
  final request = quote.request;
  final computers =
      request.computers == 1 ? 'מחשב אחד' : '${request.computers} מחשבים';
  final hours = request.hours == 1 ? 'שעה אחת' : '${request.hours} שעות';
  final accessories = _accessoryOptions[_accessoryIndex(request)];
  final percent = _logic.discountPercent(request.computers, request.hours);

  return 'השכרה על שם ${request.name}: $computers למשך $hours, '
      'ציוד נלווה: $accessories, '
      'הנחה: $percent%, '
      'מחיר סופי: ${_price(quote.total)}';
}
