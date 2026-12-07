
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

  String? calcPrice(String sComputers , String sHours, bool chargers , bool bags ){
    // send to be validated for the max hopusr
    int computers = int.parse(sComputers);
    int hours = int.parse(sHours);
    //bool ans = inputValidation(computers, hours );
    //if(ans == false){return 'חריגה בשעות שימוש מצטברות';}
    int totalHours = computers*hours ; 
    if (totalHours > hours){return 'חריגה בשעות שימוש מצטברות';}

    int discount  = calcDiscount(computers, hours);
    int additionalPrice = 0;
    if(chargers){additionalPrice += kBagPerLaptop*computers; }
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

  bool inputValidation(int computers, int hours ){
    return true;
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

/* didnt finish!!!!!!!!!!!!!!!!!!!*/

    // all good 
    return null;
  }
}
