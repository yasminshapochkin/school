import 'package:flutter/material.dart';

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

  @override
  void dispose() {
    nameController.dispose();
    computersController.dispose();
    hoursController.dispose();
    super.dispose();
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
                  decoration: const InputDecoration(
                    labelText: 'שם מלא',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          labelText: 'מספר מחשבים (1-5)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        decoration: const InputDecoration(
                          labelText: 'מספר שעות (1-8)',
                          border: OutlineInputBorder(),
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
                    });
                  },
                ),
                Text(
                  'מגבלה אישית: עד $hours שעות שימוש מצטברות (מחשבים × שעות)',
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
                        onPressed: () {
                          setState(() {
                            showOrderCard = true;
                          });
                        },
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
                        onPressed: () {},
                        child: Text('אישור'),
                      ),
                    ),
                    const SizedBox(width: 30),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.indigoAccent,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          setState(() {
                            showOrderCard = false;
                          });
                        },
                        child: Text('השכרה חדשה'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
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
