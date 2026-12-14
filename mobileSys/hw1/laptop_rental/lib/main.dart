import 'package:flutter/material.dart';
import 'dart:developer' as dev;
import 'rental_logic.dart';
//import 'package:material_ui/material_ui.dart';

void main() {
  runApp(MyWidget());
}

class MyWidget extends StatefulWidget {
  const MyWidget({super.key});

  @override
  State<MyWidget> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<MyWidget> {
  // class veriables :
  bool isBagChecked = false;
  bool isChargerChecked = false;
// defenitly will need to be changed!!!!!!!!!!!!!!!!
  final List<String> orders = []; 

  final nameController = TextEditingController();
  final computersController = TextEditingController();
  final hoursController = TextEditingController();

  String? calculationError;
  String? nameError;
  String? computersError;
  String? hoursError;

  final logics = RentalLogic();
  Rental? currentRental;
  bool isConfirmed=false;

  final messengerKey=GlobalKey<ScaffoldMessengerState>();
  @override
  void dispose() {
    nameController.dispose();
    computersController.dispose();
    hoursController.dispose();
    super.dispose();
  }

  void calculate(){
    final name = logics.nameInputValidation(nameController.text);
    final computers = logics.computersInputValidation(computersController.text);
    final hours = logics.hoursInputValidation(hoursController.text);

    final firstError= name ?? computers ?? hours;
    Rental? rental;

    String? error = firstError;

    if (firstError==null){
      final res= logics.calcPrice(computersController.text, hoursController.text, isChargerChecked, isBagChecked);

      rental=res.rental;
      error= res.error;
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
    currentRental=null;
    calculationError=null;
  }

void newRental(){
  setState(() {
    nameController.clear();
    computersController.clear();
    hoursController.clear();

    isBagChecked=false;
    isChargerChecked=false;
    
    isConfirmed=false;
    nameError=null;
    computersError=null;
    hoursError=null;
    messengerKey.currentState?.clearSnackBars();
    clearCalc();
  });
}
void confirmRental() {
  if (isConfirmed) {
    setState(() {
      calculationError = 'ההשכרה כבר אושרה. יש להתחיל השכרה חדשה.';
    });
    return;
  }

  final rental = currentRental;
  if (rental == null) {
    setState(() {
      calculationError = 'יש לחשב עלות לפני אישור ההשכרה.';
    });
    return;
  }

  setState(() {
    isConfirmed = true;
    calculationError = null;
  });

  messengerKey.currentState?.showSnackBar(
    const SnackBar(content: Text('ההשכרה אושרה')),
  );

  String money(int agorot) => (agorot / 100).toStringAsFixed(2);

  final hours = int.parse(hoursController.text.trim());
  final percent = logics.calcDiscount(rental.numComp, hours) * 100 ~/
      RentalLogic.kLaptopPerHour;

  dev.log(
    'confirmed: name=${nameController.text.trim()}, '
    'computers=${rental.numComp}, hours=$hours, '
    'charger=${rental.chargers}, bag=${rental.bags}, '
    'before=${money(rental.laptopSum)}, '
    'accessories=${money(rental.acsPrice)}, '
    'discount=${money(rental.discount)} ($percent%), '
    'total=${money(rental.total)}',
    name: 'Rental',
  );
}

Widget buildPriceCard(Rental rental){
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
        priceRow('השכרת מחשבים לפני הנחה',rental.laptopSum),
        priceRow('ציוד נלווה', rental.acsPrice),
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
                  controller: nameController,
                  onChanged: (value){
                    setState(() {
                      clearCalc();
                      nameError = logics.nameInputValidation(value);
                    });
                  },
                  decoration: InputDecoration(
                    labelText: 'שם מלא',
                    border: OutlineInputBorder(),
                    errorText: nameError , 
                  ),
                  
                ),
                const SizedBox(height: 20),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start, 
                  children: [
                    Expanded( // computers 
                      child: TextField(
                        controller: computersController,
                        keyboardType: TextInputType.number,
                        onChanged: (value){
                          setState(() {
                            clearCalc();
                            computersError = logics.computersInputValidation(value);
                          });
                        },
                        decoration: InputDecoration(
                          labelText: 'מספר מחשבים (1-5)',
                          border: OutlineInputBorder(),
                          errorText: computersError,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded( // hours
                      child: TextField(
                        controller: hoursController,
                        keyboardType: TextInputType.number,
                                                onChanged: (value){
                          setState(() {
                            clearCalc();
                            hoursError = logics.hoursInputValidation(value);
                          });
                        },
                        decoration: InputDecoration(
                          labelText: 'מספר שעות (1-8)',
                          border: OutlineInputBorder(),
                          errorText: hoursError,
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
                  value: isChargerChecked,
                  onChanged: (bool? value) {
                    setState(() {
                      isChargerChecked = value!;
                      clearCalc();
                    });
                  },
                ),
                CheckboxListTile(
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                  title: const Text('תיק נשיאה (8 ש"ח למחשב)'),
                  value: isBagChecked,
                  onChanged: (bool? value) {
                    setState(() {
                      isBagChecked = value!;
                      clearCalc();
                    });
                  },
                ),
                Text(
                  'מגבלה אישית: עד ${RentalLogic.personalLimit} שעות שימוש מצטברות (מחשבים × שעות)',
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
                if (calculationError case final message?)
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
                if (currentRental case final rental?)
                    buildPriceCard(rental),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
