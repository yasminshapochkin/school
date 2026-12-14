
   // laptop = 10 , 1000 cents
   //  NOT PER HOUR but per LAPTOP
   // charger = 5 , 500 cents
   // bag = 8 , 800 cents

   // discount is only on laptop 
   // 10% more than 3 hours 
   // 15% more than 2 laptops 
    



typedef Rental=({
    int numComp,
    bool bags,
    bool chargers,
    int laptopSum,
    int acsPrice,
    int discount,
    int total,
  });

class RentalLogic {
  static const int kLaptopPerHour = 1000;
  static const int kChargerPerLaptop = 500;
  static const int kBagPerLaptop = 800;
  static const int personalLimit = 23; /// both id's ends with 3

  

////!@11111 

  ({Rental? rental, String? error}) calcPrice(String sComputers , String sHours, bool chargers , bool bags ){
    
    //check if inputs are valid
    String? compValid = computersInputValidation(sComputers);
    String? hourValid=hoursInputValidation(sHours);
    if (compValid != null) {
      return (rental:null,error:compValid);
    }
    if (hourValid != null) {
      return (rental:null,error: hourValid);
    }

    // send to be validated for the max hopusr
    int computers = int.parse(sComputers.trim());
    int hours = int.parse(sHours.trim());
    
    //if(ans == false){return 'חריגה בשעות שימוש מצטברות';}
    int totalHours = computers*hours ; 
    if (totalHours > personalLimit){return (rental:null ,error: 'חריגה בשעות שימוש מצטברות');}

    int discount  = calcDiscount(computers, hours);
    int additionalPrice = 0;
    if(chargers){additionalPrice += kChargerPerLaptop*computers; }
    if(bags){additionalPrice += kBagPerLaptop*computers; }

    int price =( kLaptopPerHour*hours*computers - hours*computers*discount) + additionalPrice ;

    final Rental rental=(numComp: computers, bags: bags, chargers: chargers,laptopSum:kLaptopPerHour*hours*computers,acsPrice:additionalPrice  , discount: discount * totalHours, total: price);

    return (rental:rental,error: null);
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
  
  
  int? parseWhole(String text){
    final trimmed = text.trim();
    final digitsOnly= RegExp(r'^[0-9]+$');
    if(! digitsOnly.hasMatch(trimmed)) return null;
    return int.tryParse(trimmed);
  }

  String? hoursInputValidation(String text){

    final number = parseWhole(text);
    if(number == null ) return 'מספר השעות חייב להיות מספר שלם';
    if(number > 8 || number < 1) return 'מספר השעות חייב להיות בין 1 ל-8';

    // all good 
    return null;


  }
  String? computersInputValidation(String text){

    final number = parseWhole(text);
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
