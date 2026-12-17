import 'package:flutter/material.dart';
import 'dart:developer' as dev;
import 'rental_logic.dart';
//import 'package:material_ui/material_ui.dart';

void main() {
  runApp(RentalPage());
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

  final int _limit=RentalLogic.personalLimit();

  final logics = RentalLogic();
  RentalQuote? _quote;
  bool _confirmed=false;
  bool _isStale= false;

  Map<String,String> _errors={};

  final messengerKey=GlobalKey<ScaffoldMessengerState>();

  // functions
  @override
  void dispose() {
    _nameController.dispose();
    _computersController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  void calculate(){
    final name = logics.nameInputValidation(_nameController.text);
    final computers = logics.computersInputValidation(_computersController.text);
    final hours = logics.hoursInputValidation(_hoursController.text);

    final firstError= name ?? computers ?? hours;
    RentalRequest? rental;

    String? error = firstError;

    if (firstError==null){
      final res= logics.calculate(rental!);

      rental=res.request;
      error= _errors;
    }
    setState(() {
      nameError=name;
      computersError = computers;
      hoursError = hours;
      calculationError = error;
      currentRental=rental;
    });
  }

  void clearCalc(){
    _quote=null;
    _errors={};
  }

void newRental(){
  setState(() {
    _nameController.clear();
    _computersController.clear();
    _hoursController.clear();

    _isBagChecked=false;
    _isChargerChecked=false;
    
    _confirmed=false;
    _errors = {};
    messengerKey.currentState?.clearSnackBars();
    clearCalc();
  });
}
void confirmRental() {
  if (_confirmed) {
    setState(() {
      calculationError = 'ההשכרה כבר אושרה. יש להתחיל השכרה חדשה.';
    });
    return;
  }

  final rental = _quote;
  if (rental == null) {
    setState(() {
      calculationError = 'יש לחשב עלות לפני אישור ההשכרה.';
    });
    return;
  }

  setState(() {
    _confirmed = true;
    calculationError = null;
  });

  messengerKey.currentState?.showSnackBar(
    const SnackBar(content: Text('ההשכרה אושרה')),
  );

  String money(int agorot) => (agorot / 100).toStringAsFixed(2);

  final hours = int.parse(_hoursController.text.trim());
  final percent = logics.discountPercent(rental.request.computers, hours) * 100 ~/
      RentalLogic.kLaptopPerHour;

  dev.log(
    'confirmed: name=${_nameController.text.trim()}, '
    'computers=${rental.request.computers}, hours=$hours, '
    'charger=${rental.request.chargers}, bag=${rental.request.bags}, '
    'before=${money(rental.beforeDiscount)}, '
    'accessories=${money(rental.accessories)}, '
    'discount=${money(rental.discount)} ($percent%), '
    'total=${money(rental.total)}',
    name: 'Rental',
  );
}

Widget buildPriceCard(RentalRequest rental){
  Widget priceRow(String label,int agorot){
    final amount=(agorot/100).toStringAsFixed(2);
    return ListTile(
      title: Text(label),
      trailing: Text('$amount ₪',textDirection: TextDirection.ltr,),
    );
  }

  return Card(
    child: Column(
      children: [
        priceRow('השכרת מחשבים לפני הנחה',rental.beforeDiscount),
        priceRow('ציוד נלווה', rental.accessories),
        priceRow('סכום ההנחה', rental.discount),
        const Divider(height:1),
        priceRow('מחיר סופי לתשלום', rental.total)
      ],
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      scaffoldMessengerKey: messengerKey,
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
                  onChanged: (value){
                    setState(() {
                      clearCalc();
                      _errors['name'] = logics.nameInputValidation(value);
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'שם מלא',
                    border: OutlineInputBorder(),
                    errorText: _errors['name'] , 
                  ),
                  
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start, 
                  children: [
                    Expanded( // computers 
                      child: TextField(
                        controller: _computersController,
                        keyboardType: TextInputType.number,
                        onChanged: (value){
                          setState(() {
                            clearCalc();
                            _errors['computers'] = logics.computersInputValidation(value);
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
                    Expanded( // hours
                      child: TextField(
                        controller: _hoursController,
                        keyboardType: TextInputType.number,
                                                onChanged: (value){
                          setState(() {
                            clearCalc();
                            _errors['hours'] = logics.hoursInputValidation(value);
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
                      clearCalc();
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
                      clearCalc();
                    });
                  },
                ),
                Text(
                  'מגבלה אישית: עד ${RentalLogic.personalLimit()} שעות שימוש מצטברות (מחשבים × שעות)',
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
                        onPressed: calculate,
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
                        onPressed:confirmRental,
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
                        onPressed:newRental,
                        child: Text('השכרה חדשה'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (_errors case final message?)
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
                /*Visibility(
                  visible: showOrderCard,
                  child: ListView.builder(
                    shrinkWrap: true, // גובה לפי התוכן
                    physics: const NeverScrollableScrollPhysics(), // הגלילה של המסך החיצוני
                    itemCount: 4,
                    itemBuilder: (_, index) {
                      return Card(
                        color: Colors.amberAccent,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: if(currentRental case final rental?)
                                    buildPricecard(rental),
                        ),
                      );
                    },
                  ),
                ),*/
                if (_quote case final rental?)
                    buildPriceCard(rental.request),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
