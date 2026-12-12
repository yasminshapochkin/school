import 'package:flutter/material.dart';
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
  int hours = 30;
  bool showOrderCard = false;
// defenitly will need to be changed!!!!!!!!!!!!!!!!
  final List<String> orders = []; 

  final nameController = TextEditingController();
  final computersController = TextEditingController();
  final hoursController = TextEditingController();

  String? calculationError;
  int? totalAgorot;
  String? nameError;
  String? computersError;
  String? hoursError;

  final logics = RentalLogic();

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


    String? error = firstError;
    int? price;

    if (firstError==null){
      final res= logics.calcPrice(computersController.text, hoursController.text, isChargerChecked, isBagChecked);

      price = int.tryParse(res ?? '');
      if(price == null){
        error= res ?? 'לא ניתן לחשב את עלות ההשכרה';

      }
    }
    setState(() {
      nameError=name;
      computersError = computers;
      hoursError = hours;
      calculationError = error;
      totalAgorot = price;
      showOrderCard = price != null;
    });
  }

  void clearCalc(){
    showOrderCard = false;
    totalAgorot=null;
    calculationError=null;
  }

void newRental(){
  setState(() {
    nameController.clear();
    computersController.clear();
    hoursController.clear();

    isBagChecked=false;
    isChargerChecked=false;

    nameError=null;
    computersError=null;
    hoursError=null;
    clearCalc();
  });
}

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.indigoAccent,
            title: const Text('השכרת מחשבים ניידים'),
            titleTextStyle: const TextStyle(color: Colors.white),
            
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
                  'מגבלה אישית: עד ${logics.maxHours} שעות שימוש מצטברות (מחשבים × שעות)',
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
                        onPressed:(){},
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
                Visibility(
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
                          child: Text('mew $index'),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
