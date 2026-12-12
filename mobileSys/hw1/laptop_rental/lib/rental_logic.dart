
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
  int maxHours = 30;

  



////!@11111 

  String calcPrice(String sComputers , String sHours, bool chargers , bool bags ){
    
    //check if inputs are valid
    String? compValid = computersInputValidation(sComputers);
    String? hourValid=hoursInputValidation(sHours);
    if (compValid != null) {
      return compValid;
    }
    if (hourValid != null) {
      return hourValid;
    }

    // send to be validated for the max hopusr
    int computers = int.parse(sComputers);
    int hours = int.parse(sHours);
    
    //if(ans == false){return 'חריגה בשעות שימוש מצטברות';}
    int totalHours = computers*hours ; 
    if (totalHours > maxHours){return 'חריגה בשעות שימוש מצטברות';}

    int discount  = calcDiscount(computers, hours);
    int additionalPrice = 0;
    if(chargers){additionalPrice += kChargerPerLaptop*computers; }
    if(bags){additionalPrice += kBagPerLaptop*computers; }

    int price =( kLaptopPerHour*hours*computers - hours*computers*discount) + additionalPrice ;

    return price.toString();

  }

  int calcDiscount(int computers, int hours ){
    int discount = 0; 
    if ( hours > 3){ discount = 100;}
    if (computers> 2 ){discount = 150;}
    return discount;
  }

  /*
  bool inputValidation(int computers, int hours ){
    return true;
  }
  */

  String? hoursInputValidation(String text){

    final number = int.tryParse(text);
    if(number == null ) return 'מספר השעות חייב להיות מספר שלם';
    if(number > 8 || number < 1) return 'מספר השעות חייב להיות בין 1 ל-8';

    // all good 
    return null;


  }
  String? computersInputValidation(String text){

    final number = int.tryParse(text);
    if(number == null ) return 'מספר המחשבים חייב להיות מספר שלם';
    if(number > 5 || number < 1) return 'מספר המחשבים חייב להיות בין 1 ל-5';

    // all good 
    return null;
  }

  String? nameInputValidation(String text){
    final name = text.trim();
     
    if(name.isEmpty){return 'יש להזין שם';}
    //if(name.contains("+")){return 'יש להזין שם מלא';}

/* didnt finish!!!!!!!!!!!!!!!!!!!*/

    // all good 
    return null;
  }
}
