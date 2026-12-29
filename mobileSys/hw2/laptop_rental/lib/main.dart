import 'dart:async';
import 'dart:developer' as dev;

import 'package:fluttertoast/fluttertoast.dart';
import 'package:material_ui/material_ui.dart';

import 'rental_logic.dart';
import 'rental_quiz.dart';

void main() {
  runApp(const RentalPage());
}

class RentalPage extends StatefulWidget {
  const RentalPage({super.key});

  @override
  State<RentalPage> createState() => _RentalPageState();
}

class _RentalPageState extends State<RentalPage> {
  // state veriables :
  bool _isBagChecked = false;
  bool _isChargerChecked = false;

  final _nameController = TextEditingController();
  final _computersController = TextEditingController();
  final _hoursController = TextEditingController();

  final int _limit = RentalLogic.personalLimit();

  final _logic = RentalLogic();
  RentalQuote? _quote;

  bool _confirmed = false;
  bool _stale = false;

  Map<String, String> _errors = {};

  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  // hw 2
  // how long the feedback stays before the next question
  static const _feedbackTime = Duration(milliseconds: 3500);

  List<Question> _questions = [];
  int _currentQuestion = 0;
  int _correctAnswers = 0;

  bool _quizStarted = false;
  bool _quizFinished = false;
  bool _answerLocked = false;
  String _rentalSummary = '';

  Timer? _nextQuestionTimer;
  final _scrollController = ScrollController();

  // functions
  @override
  void dispose() {
    _nextQuestionTimer?.cancel();
    _scrollController.dispose();
    _nameController.dispose();
    _computersController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  void _showToast(String message) {
    // remove the previous toast so messages don't wait in a queue
    Fluttertoast.cancel();
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      timeInSecForIosWeb: 3,
    );
  }

  // the fields show all the errors, the toast shows the first one
  void _showErrorToast() {
    if (_errors.isNotEmpty) {
      _showToast(_errors.values.first);
    }
  }

  void _calculate() {
    if (_confirmed) {
      setState(() {
        _errors['general'] = 'ההשכרה כבר אושרה. יש להתחיל השכרה חדשה.';
      });
      _showErrorToast();
      return;
    }

    final result = _logic.parseRequest(
      _nameController.text,
      _computersController.text,
      _hoursController.text,
      _isChargerChecked,
      _isBagChecked,
    );

    if (result.request == null) {
      setState(() {
        _errors = Map<String, String>.from(result.errors);

        _quote = null;
        _stale = false;
      });
      _showErrorToast();

      return;
    }

    final quote = _logic.calculate(result.request!);

    setState(() {
      _quote = quote;
      _errors = {};
      _stale = false;
    });
  }

  void _updateErrorField(String field, String? error) {
    if (error == null) {
      _errors.remove(field);
    } else {
      _errors[field] = error;
    }
  }

  void _clearCalculation() {
    if (_quote != null) {
      _stale = true;
    }
    _quote = null;
    _errors.remove('general');
    _errors.remove('limit');
  }

  void _newRental() {
    // without this, an old quiz could move the new one forward
    _nextQuestionTimer?.cancel();
    Fluttertoast.cancel();

    setState(() {
      _nameController.clear();
      _computersController.clear();
      _hoursController.clear();

      _isBagChecked = false;
      _isChargerChecked = false;

      _quote = null;
      _confirmed = false;
      _stale = false;
      _errors = {};

      _questions = [];
      _currentQuestion = 0;
      _correctAnswers = 0;
      _answerLocked = false;
      _quizStarted = false;
      _quizFinished = false;
      _rentalSummary = '';
    });
    _messengerKey.currentState?.clearSnackBars();
  }

  void _confirmRental() {
    if (_confirmed) {
      setState(() {
        _errors['general'] = 'ההשכרה כבר אושרה. יש להתחיל השכרה חדשה.';
      });
      _showErrorToast();
      return;
    }

    if (_errors.containsKey('limit')) {
      _showErrorToast();
      return;
    }

    final quote = _quote;

    if (quote == null) {
      setState(() {
        _errors['general'] = _stale
            ? 'פרטי ההשכרה השתנו. יש לחשב מחדש.'
            : 'יש לחשב עלות לפני אישור ההשכרה.';
      });
      _showToast(_errors['general']!);
      return;
    }

    final currentResult = _logic.parseRequest(
      _nameController.text,
      _computersController.text,
      _hoursController.text,
      _isChargerChecked,
      _isBagChecked,
    );

    if (currentResult.request == null) {
      setState(() {
        _errors = Map<String, String>.from(currentResult.errors);
      });
      _showErrorToast();
      return;
    }

    if (currentResult.request != quote.request) {
      setState(() {
        _quote = null;
        _stale = true;
        _errors['general'] = 'פרטי ההשכרה השתנו. יש לחשב מחדש.';
      });
      _showToast(_errors['general']!);
      return;
    }

    final questions = buildQuizQuestions(quote);
    final summary = buildRentalSummary(quote);

    setState(() {
      _confirmed = true;
      _errors.remove('general');

      _questions = questions;
      _currentQuestion = 0;
      _correctAnswers = 0;
      _answerLocked = false;
      _quizStarted = true;
      _quizFinished = false;
      _rentalSummary = summary;
    });

    _messengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text('ההשכרה אושרה')),
    );

    dev.log(summary, name: 'Rental');
    _scrollToQuiz();
  }

  // the quiz is at the bottom of the page, so bring it into view
  void _scrollToQuiz() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void _answerQuestion(int index) {
    if (_answerLocked) return;

    final question = _questions[_currentQuestion];
    final isCorrect = index == question.correctIndex;

    setState(() {
      _answerLocked = true;
      if (isCorrect) _correctAnswers++;
    });

    var message = isCorrect
        ? 'תשובה נכונה!'
        : 'טעות. התשובה הנכונה: ${question.answers[question.correctIndex]}';
    if (question.explanation.isNotEmpty) {
      message += '\n${question.explanation}';
    }

    _messengerKey.currentState?.hideCurrentSnackBar();
    _showToast(message);
    _nextQuestionTimer = Timer(_feedbackTime, _nextQuestion);
  }

  void _nextQuestion() {
    setState(() {
      if (_currentQuestion == _questions.length - 1) {
        _quizFinished = true;
      } else {
        _currentQuestion++;
        _answerLocked = false;
      }
    });
  }

  Widget _buildPriceCard(RentalQuote quote) {
    Widget priceRow(String label, int agorot) {
      final amount = _logic.money(agorot);
      return ListTile(
        title: Text(label),
        trailing: Text('$amount ₪', textDirection: TextDirection.ltr),
      );
    }

    return Card(
      child: Column(
        children: [
          priceRow('השכרת מחשבים לפני הנחה', quote.beforeDiscount),
          priceRow('ציוד נלווה', quote.accessories),
          priceRow('סכום ההנחה', quote.discount),
          const Divider(height: 1),
          priceRow('מחיר סופי לתשלום', quote.total),
        ],
      ),
    );
  }

  Widget _buildQuizCard() {
    final question = _questions[_currentQuestion];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('שאלה ${_currentQuestion + 1} מתוך ${_questions.length}'),
            const SizedBox(height: 8),
            Text(question.text),
            const SizedBox(height: 12),
            for (final (index, answer) in question.answers.indexed)
              FilledButton(
                onPressed: _answerLocked ? null : () => _answerQuestion(index),
                child: Text(answer),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('תשובות נכונות: $_correctAnswers מתוך ${_questions.length}'),
            const SizedBox(height: 8),
            Text(_rentalSummary),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: _messengerKey,
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.lightBlueAccent,
            title: const Text('השכרת מחשבים ניידים'),
            titleTextStyle: const TextStyle(color: Colors.black),
          ),
          body: ListView(
            controller: _scrollController,
            padding: const EdgeInsets.all(20),
            children: [
              TextField(
                controller: _nameController,
                enabled: !_confirmed,
                onChanged: (value) {
                  setState(() {
                    _clearCalculation();
                    _updateErrorField(
                      'name',
                      _logic.nameInputValidation(value),
                    );
                  });
                },
                decoration: InputDecoration(
                  labelText: 'שם מלא',
                  border: OutlineInputBorder(),
                  errorText: _errors['name'],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    // computers
                    child: TextField(
                      controller: _computersController,
                      enabled: !_confirmed,
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        setState(() {
                          _clearCalculation();
                          _updateErrorField(
                            'computers',
                            _logic.computersInputValidation(value),
                          );
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'מספר מחשבים (1-5)',
                        border: OutlineInputBorder(),
                        errorText: _errors['computers'],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    // hours
                    child: TextField(
                      controller: _hoursController,
                      enabled: !_confirmed,
                      keyboardType: TextInputType.number,
                      onChanged: (value) {
                        setState(() {
                          _clearCalculation();
                          _updateErrorField(
                            'hours',
                            _logic.hoursInputValidation(value),
                          );
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'מספר שעות (1-8)',
                        border: OutlineInputBorder(),
                        errorText: _errors['hours'],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              CheckboxListTile(
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: const Text('מטען נוסף (5 ש"ח למחשב)'),
                value: _isChargerChecked,
                onChanged: _confirmed
                    ? null
                    : (value) {
                        setState(() {
                          _isChargerChecked = value ?? false;
                          _clearCalculation();
                        });
                      },
              ),
              CheckboxListTile(
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                title: const Text('תיק נשיאה (8 ש"ח למחשב)'),
                value: _isBagChecked,
                onChanged: _confirmed
                    ? null
                    : (value) {
                        setState(() {
                          _isBagChecked = value ?? false;
                          _clearCalculation();
                        });
                      },
              ),
              Text(
                'מגבלה אישית: עד $_limit שעות שימוש מצטברות (מחשבים × שעות)',
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.indigoAccent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _calculate,
                      child: Text('חשב עלות'),
                    ),
                  ),
                  const SizedBox(width: 30),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.indigoAccent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _confirmRental,
                      child: Text('אישור השכרה'),
                    ),
                  ),
                  const SizedBox(width: 30),
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.indigoAccent,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _newRental,
                      child: Text('השכרה חדשה'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if ((_errors['general'] ?? _errors['limit']) case final message?)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    message,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),

              if (_stale)
                const Padding(
                  padding: EdgeInsets.only(top: 12, bottom: 12),
                  child: Text(
                    'הפרטים השתנו – יש לחשב מחדש',
                    style: TextStyle(
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              if (_quote case final quote?) _buildPriceCard(quote),
              if (_quizStarted && !_quizFinished) _buildQuizCard(),
              if (_quizFinished) _buildResultCard(),
            ],
          ),
        ),
      ),
    );
  }
}
