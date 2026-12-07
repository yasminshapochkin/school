
   // laptop = 10 , 1000 cents
   //  NOT PER HOUR but per LAPTOP
   // charger = 5 , 500 cents
   // bag = 8 , 800 cents

   // discount is only on laptop 
   // 10% more than 3 hours 
   // 15% more than 2 laptops 
    

class RentalLogic {
  int kLaptopPerHour = 1000;
  int kChargerPerLaptop = 500;
  int kBagPerLaptop = 800;

  int calcPrice(){
    return 0;

  }

  int calcDiscount(){
    return 0;

  }

  int inputValidation(){
    return 0;
  }
  
  String? hoursInputValidation(String text){
    final number = int.tryParse(text);
    if(number == null ) return 'יש להזין מספר';
    if(number > 8 || number < 1) return 'ניתן להשכיר בין שעה 1 לבין 8 שעות';

    // all good 
    return null;


  }
  String? computersInputValidation(String text){
    final number = int.tryParse(text);
    if(number == null ) return 'יש להזין מספר';
    if(number > 5 || number < 1) return 'ניתן להשכיר 1 עד 5 מחשבים';

    // all good 
    return null;
  }

  String? nameInputValidation(String text){
    final name = text.trim();
     
    if(name.isEmpty){return 'יש להזין שם מלא';}
    //if(name.contains("+")){return 'יש להזין שם מלא';}

    

    // all good 
    return null;
  }
}