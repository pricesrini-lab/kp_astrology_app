import 'package:sweph/sweph.dart';

// இது அப்ளிகேஷனின் இதயம் (Astrology Math Engine).
class KpAstronomyCore {
  
  static Future<void> initEngine() async {
    await Sweph.init(epheAssets: [
      "assets/ephe/sepl_18.se1",
      "assets/ephe/semo_18.se1",
    ]);
    Sweph.swe_set_sid_mode(SiderealMode.SE_SIDM_KRISHNAMURTI, SiderealModeFlag.SE_SIDBIT_NONE, 0.0, 0.0);
  }

  static double getPlanetDegree(double julianDay, HeavenlyBody planet) {
    var flags = SwephFlag.SEFLG_SWIEPH | SwephFlag.SEFLG_SIDEREAL;
    final pos = Sweph.swe_calc_ut(julianDay, planet, flags);
    return double.parse(pos.longitude.toStringAsFixed(6)); 
  }

  static List<double> getPlacidusCusps(double julianDay, double lat, double lon) {
    var flags = SwephFlag.SEFLG_SWIEPH | SwephFlag.SEFLG_SIDEREAL;
    final houses = Sweph.swe_houses_ex(julianDay, flags, lat, lon, Hsys.P);
    return houses.cusps.map((c) => double.parse(c.toStringAsFixed(6))).toList(); 
  }
  
  static double getKpAyanamsa(double julianDay) {
    final ayanamsa = Sweph.swe_get_ayanamsa_ut(julianDay);
    return double.parse(ayanamsa.toStringAsFixed(6));
  }

  // வக்ரத்தைக் கண்டுபிடிக்கும் கணிதம் (இப்போது சரியாக Class-க்குள் உள்ளது)
  static bool isPlanetRetrograde(double julianDay, HeavenlyBody planet) {
    if (planet == HeavenlyBody.SE_SUN || planet == HeavenlyBody.SE_MOON) return false;
    if (planet == HeavenlyBody.SE_MEAN_NODE || planet == HeavenlyBody.SE_TRUE_NODE) return true;
    
    double posToday = getPlanetDegree(julianDay, planet);
    double posTomorrow = getPlanetDegree(julianDay + 0.01, planet); 
    
    if (posToday > 350 && posTomorrow < 10) return false; 
    if (posToday < 10 && posTomorrow > 350) return true; 
    return posTomorrow < posToday; 
  }
}