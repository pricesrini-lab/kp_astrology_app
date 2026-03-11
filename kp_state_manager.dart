// kp_state_manager.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'kp_models.dart';
import 'kp_math_utils.dart'; 


class KpHoroscopeData {
  final String name;
  final String gender;
  final String dob; 
  final String time; 
  final String place;
  final double lat; 
  final double lon; 
  final double timeZone; 
  // பிரசன்னத்திற்கான புதிய டேட்டாக்கள்
  final int? horaryNumber; 
  final String? horaryQuestion; 

  KpHoroscopeData({
    required this.name, required this.gender, required this.dob, 
    required this.time, required this.place, required this.lat, 
    required this.lon, required this.timeZone,
    this.horaryNumber, this.horaryQuestion
  });
}

class KpDataNotifier extends Notifier<KpHoroscopeData?> {
  @override
  KpHoroscopeData? build() => null;
  void saveData(KpHoroscopeData newData) => state = newData;
}

final kpDataProvider = NotifierProvider<KpDataNotifier, KpHoroscopeData?>(() => KpDataNotifier());

class KpChartResult {
  final List<KpPlanet> planets;
  final List<KpCusp> cusps;
  final List<KpDasa> dbaTimeline;
  final Map<String, String> rulingPlanets; 
  KpChartResult(this.planets, this.cusps, this.dbaTimeline, this.rulingPlanets);
}

final chartProvider = FutureProvider<KpChartResult?>((ref) async {
  final data = ref.watch(kpDataProvider);
  if (data == null) return null;
  return await KpMathUtils.calculateChart(data); 
});

// ---------------------------------------------------------------------------
// KP LOVE MATCHING - STATE MANAGEMENT (தனித்துவமானது)
// ---------------------------------------------------------------------------

// இருவரின் டேட்டாவையும் ஒரே பெட்டியில் வைக்க ஒரு புதிய Class
class KpLoveMatchData {
  final KpHoroscopeData personA;
  final KpHoroscopeData personB;

  KpLoveMatchData({required this.personA, required this.personB});
}

// Riverpod 2.0 புதிய முறை (Notifier)
class KpLoveMatchNotifier extends Notifier<KpLoveMatchData?> {
  @override
  KpLoveMatchData? build() {
    return null; // ஆரம்ப நிலை (Initial State)
  }

  void saveData(KpHoroscopeData a, KpHoroscopeData b) {
    state = KpLoveMatchData(personA: a, personB: b);
  }
}

// ஆப்ஸ் முழுவதும் டேட்டாவைக் கொண்டு செல்ல Provider
final kpLoveMatchProvider = NotifierProvider<KpLoveMatchNotifier, KpLoveMatchData?>(() {
  return KpLoveMatchNotifier();
});
