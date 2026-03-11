// kp_models.dart
// இது டேட்டாவைச் சுமக்கும் பெட்டிகள் மட்டுமே.

// 1. கிரகங்களுக்கான பெட்டி (Planets)
class KpPlanet {
  final String name; 
  final double degree; 
  final String signLord; 
  final String starLord; 
  final String subLord; 
  final String subSubLord;       // புதிதாகச் சேர்க்கப்பட்டது (உ.உ)
  final String subSubSubLord;    // புதிதாகச் சேர்க்கப்பட்டது (உ.உ.உ)
  final int occupantHouse; 
  final bool isRetrograde;

  KpPlanet({
    required this.name, 
    required this.degree, 
    required this.signLord,
    required this.starLord, 
    required this.subLord, 
    required this.subSubLord,       // கன்ஸ்ட்ரக்டரில் சேர்க்கப்பட்டது
    required this.subSubSubLord,    // கன்ஸ்ட்ரக்டரில் சேர்க்கப்பட்டது
    required this.occupantHouse, 
    this.isRetrograde = false, 
  });
}

// 2. பாவ முனைகளுக்கான பெட்டி (Cusps)
class KpCusp {
  final int cuspNumber; 
  final double degree; 
  final String signLord;
  final String starLord;
  final String subLord;
  final String subSubLord;       // புதிதாகச் சேர்க்கப்பட்டது (உ.உ)
  final String subSubSubLord;    // புதிதாகச் சேர்க்கப்பட்டது (உ.உ.உ)

  KpCusp({
    required this.cuspNumber,
    required this.degree,
    required this.signLord,
    required this.starLord,
    required this.subLord,
    required this.subSubLord,       // கன்ஸ்ட்ரக்டரில் சேர்க்கப்பட்டது
    required this.subSubSubLord,    // கன்ஸ்ட்ரக்டரில் சேர்க்கப்பட்டது
  });
}

// 3. தொடர்புகளுக்கான பெட்டி (Significators A, B, C, D)
class KpSignificator {
  final String planetName;
  final List<int> typeA; 
  final List<int> typeB; 
  final List<int> typeC; 
  final List<int> typeD; 

  KpSignificator({
    required this.planetName,
    required this.typeA,
    required this.typeB,
    required this.typeC,
    required this.typeD,
  });
}

// --- தசா, புக்தி, அந்தரம் (DBA) டேட்டா மாடல்கள் ---
class KpAntara {
  final String lord;
  final DateTime endDate;
  KpAntara({required this.lord, required this.endDate});
}

class KpBhukti {
  final String lord;
  final DateTime endDate;
  final List<KpAntara> antaras;
  KpBhukti({required this.lord, required this.endDate, required this.antaras});
}

class KpDasa {
  final String lord;
  final DateTime startDate;
  final DateTime endDate;
  final List<KpBhukti> bhuktis;
  KpDasa({required this.lord, required this.startDate, required this.endDate, required this.bhuktis});
}