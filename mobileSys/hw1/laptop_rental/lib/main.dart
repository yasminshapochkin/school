import 'package:flutter/material.dart';

import 'dart:developer' as dev;

import 'rental_logic.dart';

void main() {
  runApp(const RentalPage());
}

class RentalPage extends StatefulWidget {
  const RentalPage({super.key});

  @override
  State<RentalPage> createState() => _RentalPageState();
}

class _RentalPageState extends State<RentalPage> {
  // class veriables :
  bool _isBagChecked = false;
  bool _isChargerChecked = false;

  final _nameController = TextEditingController();
  final _computersController = TextEditingController();
  final _hoursController = TextEditingController();

  final int _limit = RentalLogic.personalLimit();

  final _logics = RentalLogic();
  RentalQuote? _quote;

  bool _confirmed = false;
  bool _stale = false;

  Map<String, String> _errors = {};

  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  // functions
  @override
  void dispose() {
    _nameController.dispose();
    _computersController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  void _calculate() {
    final result = _logics.parseRequest(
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

      return;
    }

    final quote = _logics.calculate(result.request!);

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
    });
    _messengerKey.currentState?.clearSnackBars();
  }

  void _confirmRental() {
    if (_confirmed) {
      setState(() {
        _errors['general'] = 'ההשכרה כבר אושרה. יש להתחיל השכרה חדשה.';
      });
      return;
    }

    final quote = _quote;

    if (quote == null) {
      setState(() {
        _errors['general'] = _stale
            ? 'פרטי ההשכרה השתנו. יש לחשב מחדש.'
            : 'יש לחשב עלות לפני אישור ההשכרה.';
      });
      return;
    }

    final currentResult = _logics.parseRequest(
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
      return;
    }

    if (currentResult.request != quote.request) {
      setState(() {
        _quote = null;
        _stale = true;
        _errors['general'] = 'פרטי ההשכרה השתנו. יש לחשב מחדש.';
      });
      return;
    }

    setState(() {
      _confirmed = true;
      _errors.remove('general');
    });

    _messengerKey.currentState?.showSnackBar(
      const SnackBar(content: Text('ההשכרה אושרה')),
    );

    final percent = _logics.discountPercent(
      quote.request.computers,
      quote.request.hours,
    );
    final hours = int.parse(_hoursController.text.trim());

    dev.log(
      'confirmed: '
      'name=${_nameController.text.trim()}, '
      'computers=${quote.request.computers}, '
      'hours=$hours, '
      'charger=${quote.request.chargers}, bag=${quote.request.bags}, '
      'before=${money(quote.beforeDiscount)}, '
      'accessories=${money(quote.accessories)}, '
      'discount=${money(quote.discount)} ($percent%), '
      'total=${money(quote.total)}',
      name: 'Rental',
    );
  }

  String money(int agorot) => (agorot / 100).toStringAsFixed(2);

  Widget buildPriceCard(RentalQuote quote) {
    Widget priceRow(String label, int agorot) {
      final amount = (agorot / 100).toStringAsFixed(2);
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
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                TextField(
                  controller: _nameController,
                  onChanged: (value) {
                    setState(() {
                      _clearCalculation();
                      _updateErrorField(
                        'name',
                        _logics.nameInputValidation(value),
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
                        keyboardType: TextInputType.number,
                        onChanged: (value) {
                          setState(() {
                            _clearCalculation();
                            _updateErrorField(
                              'computers',
                              _logics.computersInputValidation(value),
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
                        keyboardType: TextInputType.number,
                        onChanged: (value) {
                          setState(() {
                            _clearCalculation();
                            _updateErrorField(
                              'hours',
                              _logics.hoursInputValidation(value),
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
                  onChanged: (bool? value) {
                    setState(() {
                      _isChargerChecked = value!;
                      _clearCalculation();
                    });
                  },
                ),
                CheckboxListTile(
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('תיק נשיאה (8 ש"ח למחשב)'),
                  value: _isBagChecked,
                  onChanged: (bool? value) {
                    setState(() {
                      _isBagChecked = value!;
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
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigoAccent,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _calculate,
                        child: Text('חשב עלות'),
                      ),
                    ),
                    const SizedBox(width: 30),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigoAccent,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _confirmRental,
                        child: Text('אישור השכרה'),
                      ),
                    ),
                    const SizedBox(width: 30),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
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
                
                if (_quote case final quote?) buildPriceCard(quote),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
