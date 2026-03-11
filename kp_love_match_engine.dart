// kp_love_match_engine.dart
import 'kp_models.dart';
import 'kp_math_utils.dart';
import 'kp_significators.dart';
import 'kp_state_manager.dart';

class KpLoveMatchResult {
  final int totalScore;
  final int attractionScore;
  final int commitmentScore;
  final int longevityScore;
  final String scoreInterpretation;
  final List<String> attractionDetails;
  final List<String> commitmentDetails;
  final List<String> longevityDetails;
  final List<String> timingWindows;
  final List<String> obstacleWarnings;

  KpLoveMatchResult({
    required this.totalScore, required this.attractionScore,
    required this.commitmentScore, required this.longevityScore,
    required this.scoreInterpretation, required this.attractionDetails,
    required this.commitmentDetails, required this.longevityDetails,
    required this.timingWindows, required this.obstacleWarnings,
  });
}

class KpLoveMatchEngine {
  
  static Future<KpLoveMatchResult> calculateMatch(KpHoroscopeData dataA, KpHoroscopeData dataB) async {
    final chartA = await KpMathUtils.calculateChart(dataA);
    final chartB = await KpMathUtils.calculateChart(dataB);

    int attractionScore = 0;
    int commitmentScore = 0;
    int longevityScore = 0;

    List<String> attractionDetails = [];
    List<String> commitmentDetails = [];
    List<String> longevityDetails = [];
    
    List<String> getSigPlanets(int house, List<KpPlanet> planets, List<KpCusp> cusps) {
      var sigMap = KpSignificatorsLogic.getPlanetsForHouse(house, planets, cusps);
      List<String> all = [];
      all.addAll(sigMap['A'] ?? []); all.addAll(sigMap['B'] ?? []);
      all.addAll(sigMap['C'] ?? []); all.addAll(sigMap['D'] ?? []);
      return all.toSet().toList(); 
    }

    String getTName(String p) => KpMathUtils.tLord[p] ?? p;

    // --- இந்த புதிய Function தான் 0% எரரை சரி செய்கிறது ---
    String getFullName(String shortName) {
      const map = {
        'Sun': 'Sun', 'Mon': 'Moon', 'Mar': 'Mars', 'Mer': 'Mercury',
        'Jup': 'Jupiter', 'Ven': 'Venus', 'Sat': 'Saturn', 'Rah': 'Rahu', 'Ket': 'Ketu'
      };
      return map[shortName] ?? shortName;
    }

    // Layer 1: Attraction (ஈர்ப்பு)
    String a5thSBL = getFullName(chartA.cusps[4].subLord); 
    String b5thSBL = getFullName(chartB.cusps[4].subLord);
    
    List<String> b5thSigs = getSigPlanets(5, chartB.planets, chartB.cusps);
    List<String> a5thSigs = getSigPlanets(5, chartA.planets, chartA.cusps);
    
    bool aToB_attr = b5thSigs.contains(a5thSBL); 
    bool bToA_attr = a5thSigs.contains(b5thSBL);

    if (aToB_attr) { attractionScore += 15; attractionDetails.add("✅ ${dataA.name}-ன் 5ம் உப அதிபதி (${getTName(a5thSBL)}), ${dataB.name}-ஐ வலுவாக ஈர்க்கிறார்.");
    } else { attractionDetails.add("❌ ${dataA.name}-ன் 5ம் உப அதிபதி (${getTName(a5thSBL)}), ${dataB.name}-ஐ ஈர்ப்பது குறைவு."); }
    if (bToA_attr) { attractionScore += 15; attractionDetails.add("✅ ${dataB.name}-ன் 5ம் உப அதிபதி (${getTName(b5thSBL)}), ${dataA.name}-ஐ வலுவாக ஈர்க்கிறார்.");
    } else { attractionDetails.add("❌ ${dataB.name}-ன் 5ம் உப அதிபதி (${getTName(b5thSBL)}), ${dataA.name}-ஐ ஈர்ப்பது குறைவு."); }

    // Layer 2: Commitment (நிரந்தரம்)
    String a7thSBL = getFullName(chartA.cusps[6].subLord); 
    String b7thSBL = getFullName(chartB.cusps[6].subLord);
    
    List<String> b1stSigs = getSigPlanets(1, chartB.planets, chartB.cusps);
    List<String> b7thSigs = getSigPlanets(7, chartB.planets, chartB.cusps);
    List<String> a1stSigs = getSigPlanets(1, chartA.planets, chartA.cusps);
    List<String> a7thSigs = getSigPlanets(7, chartA.planets, chartA.cusps);
    
    bool aToB_comm = b1stSigs.contains(a7thSBL) || b7thSigs.contains(a7thSBL);
    bool bToA_comm = a1stSigs.contains(b7thSBL) || a7thSigs.contains(b7thSBL);

    if (aToB_comm) { commitmentScore += 20; commitmentDetails.add("✅ ${dataA.name}-ன் 7ம் உப அதிபதி (${getTName(a7thSBL)}), திருமண உறவை உறுதி செய்கிறார்.");
    } else { commitmentDetails.add("⚠️ ${dataA.name} தரப்பில் திருமண உறுதிப்பாடு மற்றும் பிணைப்பு குறைவு."); }
    if (bToA_comm) { commitmentScore += 20; commitmentDetails.add("✅ ${dataB.name}-ன் 7ம் உப அதிபதி (${getTName(b7thSBL)}), திருமண உறவை உறுதி செய்கிறார்.");
    } else { commitmentDetails.add("⚠️ ${dataB.name} தரப்பில் திருமண உறுதிப்பாடு மற்றும் பிணைப்பு குறைவு."); }

    // Layer 3: Longevity (நீடிப்பு)
    String a11thSBL = getFullName(chartA.cusps[10].subLord); 
    String b11thSBL = getFullName(chartB.cusps[10].subLord);
    
    List<String> bLongSigs = [...getSigPlanets(2, chartB.planets, chartB.cusps), ...b7thSigs, ...getSigPlanets(11, chartB.planets, chartB.cusps)];
    List<String> aLongSigs = [...getSigPlanets(2, chartA.planets, chartA.cusps), ...a7thSigs, ...getSigPlanets(11, chartA.planets, chartA.cusps)];
    
    bool aToB_long = bLongSigs.contains(a11thSBL); 
    bool bToA_long = aLongSigs.contains(b11thSBL);

    if (aToB_long) { longevityScore += 15; longevityDetails.add("✅ ${dataA.name}-ன் 11ம் உப அதிபதி (${getTName(a11thSBL)}), நிறைவான குடும்ப வாழ்க்கையைத் தருவார்.");
    } else { longevityDetails.add("⚠️ ${dataA.name} வழியில் உறவு நீடிப்பதில் சற்று போராட்டம் / திருப்தியின்மை இருக்கலாம்."); }
    if (bToA_long) { longevityScore += 15; longevityDetails.add("✅ ${dataB.name}-ன் 11ம் உப அதிபதி (${getTName(b11thSBL)}), நிறைவான குடும்ப வாழ்க்கையைத் தருவார்.");
    } else { longevityDetails.add("⚠️ ${dataB.name} வழியில் உறவு நீடிப்பதில் சற்று போராட்டம் / திருப்தியின்மை இருக்கலாம்."); }

    // Total Score & Interpretation
    int total = attractionScore + commitmentScore + longevityScore;
    String interpretation = '';
    if (total >= 85) interpretation = 'Exceptional Match (மிகச் சிறந்த பொருத்தம்)';
    else if (total >= 70) interpretation = 'Strong Match (பொருத்தம் நன்று)';
    else if (total >= 55) interpretation = 'Good Match (சுமாரான பொருத்தம்)';
    else if (total >= 40) interpretation = 'Average Match (சராசரி பொருத்தம்)';
    else interpretation = 'Challenging (பொருத்தம் மிகவும் குறைவு)';

    // Timing Window
    List<String> timingWindows = [];
    DateTime now = DateTime.now();
    String activeA = _getActiveDBA(chartA.dbaTimeline, now);
    String activeB = _getActiveDBA(chartB.dbaTimeline, now);
    timingWindows.add("${dataA.name} நடப்பு: $activeA"); timingWindows.add("${dataB.name} நடப்பு: $activeB");
    timingWindows.add("💡 குறிப்பு: இருவருக்கும் 5, 7, 11-ம் பாவங்கள் நடப்பு தசா/புக்தியில் ஒன்றாகச் செயல்படும் காலம் சிறந்த திருமண Window ஆகும்.");

    // Obstacles - சவால்கள்
    List<String> obstacleWarnings = [];
    List<String> aBadSigs = [...getSigPlanets(6, chartA.planets, chartA.cusps), ...getSigPlanets(8, chartA.planets, chartA.cusps), ...getSigPlanets(12, chartA.planets, chartA.cusps)];
    List<String> bBadSigs = [...getSigPlanets(6, chartB.planets, chartB.cusps), ...getSigPlanets(8, chartB.planets, chartB.cusps), ...getSigPlanets(12, chartB.planets, chartB.cusps)];

    String aBadTxt = aBadSigs.map((e) => getTName(e)).toSet().take(4).join(', ');
    String bBadTxt = bBadSigs.map((e) => getTName(e)).toSet().take(4).join(', ');

    if (aBadTxt.isEmpty) aBadTxt = "எதுவுமில்லை (மிகச் சிறப்பு)";
    if (bBadTxt.isEmpty) bBadTxt = "எதுவுமில்லை (மிகச் சிறப்பு)";

    obstacleWarnings.add("⚠️ ${dataA.name} ஜாதகத்தில் பிரிவை/சண்டையைத் தரும் கிரகங்கள்: $aBadTxt");
    obstacleWarnings.add("⚠️ ${dataB.name} ஜாதகத்தில் பிரிவை/சண்டையைத் தரும் கிரகங்கள்: $bBadTxt");
    obstacleWarnings.add("💡 இந்தக் கிரகங்களின் தசா/புக்தி காலங்களில் உறவில் விட்டுக் கொடுத்துச் செல்வது மிக அவசியம்.");

    return KpLoveMatchResult(
      totalScore: total, attractionScore: attractionScore, commitmentScore: commitmentScore, longevityScore: longevityScore,
      scoreInterpretation: interpretation, attractionDetails: attractionDetails, commitmentDetails: commitmentDetails,
      longevityDetails: longevityDetails, timingWindows: timingWindows, obstacleWarnings: obstacleWarnings
    );
  }

  static String _getActiveDBA(List<KpDasa> timeline, DateTime now) {
    for (var d in timeline) {
      if (now.isAfter(d.startDate) && now.isBefore(d.endDate)) {
        for (var b in d.bhuktis) {
          if (now.isBefore(b.endDate)) return "${KpMathUtils.tLord[d.lord] ?? d.lord} திசை, ${KpMathUtils.tLord[b.lord] ?? b.lord} புக்தி";
        }
      }
    }
    return "தகவல் இல்லை";
  }
}