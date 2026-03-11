import 'package:sweph/sweph.dart';
import 'kp_math_utils.dart';

class KpRulingPlanetsLogic {
  // parameter-ல் timeZone சேர்க்கப்பட்டுள்ளது
  static Map<String, String> calculateRP(
      int year, int month, int day, double hourLocal, double lat, double lon, double timeZone, double lagnaDegree, double moonDegree) {

    String lagnaLord = KpMathUtils.getSignLord(lagnaDegree);
    String lagnaStarLord = KpMathUtils.getStarLord(lagnaDegree);
    String moonSignLord = KpMathUtils.getSignLord(moonDegree);
    String moonStarLord = KpMathUtils.getStarLord(moonDegree);

    // 5.5 க்கு பதிலாக timeZone பயன்படுத்தப்பட்டுள்ளது
    double hourUTC = hourLocal - timeZone; 
    double jd = Sweph.swe_julday(year, month, day, hourUTC, CalendarType.SE_GREG_CAL);
    
    final geoPos = GeoPosition(lon, lat, 0.0);
    double startSearchJD = Sweph.swe_julday(year, month, day, 0.0, CalendarType.SE_GREG_CAL);

    final dynamic riseResult = Sweph.swe_rise_trans(
        startSearchJD, HeavenlyBody.SE_SUN, SwephFlag.SEFLG_SWIEPH, 
        RiseSetTransitFlag.SE_CALC_RISE | RiseSetTransitFlag.SE_BIT_DISC_CENTER, 
        geoPos, 0.0, 0.0);
    double sunriseJD = (riseResult is double) ? riseResult : riseResult.rise;

    int weekday = DateTime(year, month, day).weekday; 

    if (jd < sunriseJD) {
      weekday -= 1;
      if (weekday == 0) weekday = 7;
    }

    Map<int, String> dayLords = {
      7: 'Sun', 1: 'Moon', 2: 'Mars', 3: 'Mercury', 4: 'Jupiter', 5: 'Venus', 6: 'Saturn'
    };

    String dayLord = dayLords[weekday]!;

    return {
      'Lagna Lord': lagnaLord, 'Lagna Star Lord': lagnaStarLord,
      'Moon Sign Lord': moonSignLord, 'Moon Star Lord': moonStarLord, 'Day Lord': dayLord,
    };
  }
}