// kp_significators.dart
import 'kp_models.dart';

class KpSignificatorsLogic {
  
  // 1. கிரகங்களுக்கான A, B, C, D தொடர்புகளைப் பிரித்தெடுக்கும் அல்காரிதம்
  static KpSignificator getSignificatorsForPlanet(
      KpPlanet targetPlanet, 
      List<KpPlanet> allPlanets, 
      List<KpCusp> allCusps) {

    // கிரகத்தின் நட்சத்திர அதிபதியை (Star Lord) தேடி எடுக்கிறோம்
    KpPlanet starLordPlanet = allPlanets.firstWhere(
      (p) => p.name == targetPlanet.starLord,
      orElse: () => targetPlanet // ஒருவேளை எரர் வந்தால் அதையே எடுத்துக்கொள்ளும்
    );

    // A - நின்ற நட்சத்திர அதிபதி நின்ற வீடு (Occupant)
    List<int> typeA = [starLordPlanet.occupantHouse];

    // B - கிரகம் நின்ற வீடு (Occupant)
    List<int> typeB = [targetPlanet.occupantHouse];

    // C - நட்சத்திர அதிபதியின் சொந்த பாவங்கள் (Cusp-ன் ராசி அதிபதி அடிப்படையில்)
    List<int> typeC = allCusps
        .where((cusp) => cusp.signLord == starLordPlanet.name)
        .map((c) => c.cuspNumber)
        .toList();

    // D - கிரகத்தின் சொந்த பாவங்கள் (Cusp-ன் ராசி அதிபதி அடிப்படையில்)
    List<int> typeD = allCusps
        .where((cusp) => cusp.signLord == targetPlanet.name)
        .map((c) => c.cuspNumber)
        .toList();

    // எண்களை ஏறுவரிசையில் (1,2,3..) அடுக்கி அனுப்புகிறோம்
    return KpSignificator(
      planetName: targetPlanet.name,
      typeA: typeA.toSet().toList()..sort(),
      typeB: typeB.toSet().toList()..sort(),
      typeC: typeC.toSet().toList()..sort(),
      typeD: typeD.toSet().toList()..sort(),
    );
  }

  // 2. பாவங்களுக்கு எந்தெந்த கிரகங்கள் தொடர்பு (Houses to Planets)
  static Map<String, List<String>> getPlanetsForHouse(
      int houseNumber, 
      List<KpPlanet> allPlanets, 
      List<KpCusp> allCusps) {

    List<String> gradeA = [];
    List<String> gradeB = [];
    List<String> gradeC = [];
    List<String> gradeD = [];

    // ஒவ்வொரு கிரகமாகச் செக் செய்து, அது எந்த வகையில் (A,B,C,D) இந்த பாவத்தைத் தொடர்பு கொள்கிறது எனப் பிரிக்கிறோம்
    for (var p in allPlanets) {
      // மாந்தியைத் தொடர்புகளில் காட்டத் தேவையில்லை என்றால் கீழ்க்கண்ட வரியைப் பயன்படுத்தலாம். 
      // (மாந்தியும் வேண்டும் என்றால் `if (p.name == 'Mandi') continue;` வரியை நீக்கிவிடலாம்).
      if (p.name == 'Mandi') continue; 

      var sig = getSignificatorsForPlanet(p, allPlanets, allCusps);
      
      if (sig.typeA.contains(houseNumber)) gradeA.add(p.name);
      if (sig.typeB.contains(houseNumber)) gradeB.add(p.name);
      if (sig.typeC.contains(houseNumber)) gradeC.add(p.name);
      if (sig.typeD.contains(houseNumber)) gradeD.add(p.name);
    }

    return {
      'A': gradeA,
      'B': gradeB,
      'C': gradeC,
      'D': gradeD,
    };
  }
}