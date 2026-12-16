
   // laptop = 10 , 1000 cents
   //  PER HOUR PER LAPTOP
   // charger = 5 , 500 cents
   // bag = 8 , 800 cents

   // discount is only on laptop 
   // 10% more than 3 hours 
   // 15% more than 2 laptops 
    



typedef RentalRequest=({
    String name,
    int computers,
    int hours,
    bool bags,
    bool chargers
});

typedef ParseResult= ({
  RentalRequest? request,
  Map<String,String> errors
});

typedef RentalQuote=({
  RentalRequest request,
  int beforeDiscount,
  int accessories,
  int discount,
  int total
});

class RentalLogic {
  static const int kLaptopPerHour = 1000;
  static const int kChargerPerLaptop = 500;
  static const int kBagPerLaptop = 800;
  static const int kPersonalLimit = 23;/// both id's ends with 3
  

  int personalLimit(){
    return kPersonalLimit;
  }

  String money(int agorot){
    return(agorot/100).toStringAsFixed(2);
  }

  RentalQuote calculate(RentalRequest request){
    final beforeDiscount= kLaptopPerHour * request.computers * request.hours;

    int accessories = 0;

    if(request.chargers){
      accessories+= kChargerPerLaptop * request.computers;
    }
    if (request.bags){
      accessories+= kBagPerLaptop * request.computers;
    }

    final percent=discountPercent(request.computers, request.hours);

    final discount = beforeDiscount * percent ~/100; //חילוק שלמים
    final total= beforeDiscount -discount +accessories;
    
    return(request:request, beforeDiscount:beforeDiscount, accessories:accessories, discount:discount, total:total);
  }

//calc discount percentage
  int discountPercent(int computers, int hours ){
    
    if ( computers >= 3){ return 15;}
    if (hours >= 4 ){return 10;}
    return 0;
  }


  ParseResult parseRequest(String nameText, String computersText, String hoursText, bool chargers, bool bags){
    final errors = <String,String>{};

    final nameError = nameInputValidation(nameText);
    final computersError = computersInputValidation(computersText);
    final hoursError = hoursInputValidation(hoursText);

    if(nameError != null){
      errors['name']=nameError;
    }

    if(computersError != null){
      errors['computers']=computersError;
    }

    if ( hoursError != null){
      errors['hours']=hoursError;
    }

    if(errors.isNotEmpty){
      return(request: null, errors:errors);
    }

    final computers = parseWhole(computersText)!;
    final hours = parseWhole(hoursText)!;

    if(computers * hours > personalLimit()){
      errors['limit']='חריגה בשעות שימוש מצטברות';

      return(request: null, errors:errors);
    }

    final RentalRequest request =(
      name:nameText.trim(),
      computers:computers,
      hours: hours,
      chargers: chargers,
      bags: bags,
    );

  return( request: request, errors: errors);

  }
  
  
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

    // all good 
    return null;
  }
}
