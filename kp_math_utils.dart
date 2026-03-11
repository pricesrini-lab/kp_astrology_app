// kp_math_utils.dart
import 'package:sweph/sweph.dart';
import 'kp_models.dart';
import 'kp_astronomy_core.dart';
import 'kp_state_manager.dart';
import 'kp_ruling_planets.dart';

class KpMathUtils {
  static const Map<String, int> dasaYears = {'Ket': 7, 'Ven': 20, 'Sun': 6, 'Mon': 10, 'Mar': 7, 'Rah': 18, 'Jup': 16, 'Sat': 19, 'Mer': 17};
  static const List<String> planetOrder = ['Ket', 'Ven', 'Sun', 'Mon', 'Mar', 'Rah', 'Jup', 'Sat', 'Mer'];

  static const Map<String, String> tPlanet = {
    'Sun': 'சூரியன்', 'Moon': 'சந்திரன்', 'Mars': 'செவ்வாய்',
    'Mercury': 'புதன்', 'Jupiter': 'குரு', 'Venus': 'சுக்கிரன்',
    'Saturn': 'சனி', 'Rahu': 'ராகு', 'Ketu': 'கேது', 'Mandi': 'மாந்தி'
  };

  static const Map<String, String> tLord = {
    'Sun': 'சூரி', 'Mon': 'சந்', 'Mar': 'செவ்', 'Mer': 'புத',
    'Jup': 'குரு', 'Ven': 'சுக்', 'Sat': 'சனி', 'Rah': 'ராகு',
    'Ket': 'கேது', 'Mandi': 'மாந்', 'Unknown': '-',
    'Moon': 'சந்', 'Rahu': 'ராகு', 'Ketu': 'கேது', 'Mars': 'செவ்',
    'Mercury': 'புத', 'Jupiter': 'குரு', 'Venus': 'சுக்', 'Saturn': 'சனி',
    'சூரியன்': 'சூரி', 'சந்திரன்': 'சந்', 'செவ்வாய்': 'செவ்', 'புதன்': 'புத',
    'குரு': 'குரு', 'சுக்கிரன்': 'சுக்', 'சனி': 'சனி', 'ராகு': 'ராகு', 'கேது': 'கேது'
  };

  // Engine ஒரே ஒரு முறை மட்டுமே Load ஆக இந்த Future லாக் (Lock) உதவுகிறது.
  // இது மிக மிக பாதுகாப்பான முறை (Thread-Safe).
  static Future<void>? _engineInitFuture;

  static String formatDegree(double degree) {
    int d = degree.floor();
    int m = ((degree - d) * 60).floor();
    int s = ((((degree - d) * 60) - m) * 60).round();
    return "$d° $m' $s\"";
  }

  static String getSignLord(double degree) {
    int signIndex = (degree / 30).floor();
    List<String> signLords = ['Mar', 'Ven', 'Mer', 'Mon', 'Sun', 'Mer', 'Ven', 'Mar', 'Jup', 'Sat', 'Sat', 'Jup'];
    return signLords[signIndex];
  }

  static String getStarLord(double degree) {
    int starIndex = (degree / (13.0 + (20.0 / 60.0))).floor();
    return planetOrder[starIndex % 9];
  }

  static String getSubLord(double degree) {
    double nakshatraSpan = 13.0 + (20.0 / 60.0);
    int starIndex = (degree / nakshatraSpan).floor();
    double degreeInsideStar = degree % nakshatraSpan;
    int startingSubIndex = starIndex % 9;
    double accumulatedArc = 0.0;
    for (int i = 0; i < 9; i++) {
      int currentSubIndex = (startingSubIndex + i) % 9;
      String currentSubLord = planetOrder[currentSubIndex];
      double subLordArc = (dasaYears[currentSubLord]! / 120.0) * nakshatraSpan;
      accumulatedArc += subLordArc;
      if (degreeInsideStar <= accumulatedArc) return currentSubLord;
    }
    return 'Unknown';
  }

  static String getSubSubLord(double degree) {
    double nakshatraSpan = 13.0 + (20.0 / 60.0);
    int starIndex = (degree / nakshatraSpan).floor();
    double degreeInsideStar = degree % nakshatraSpan;
    int startingSubIndex = starIndex % 9;
    double accumulatedArc = 0.0;
    int subIndex = 0; double subSpan = 0.0; double subStartArc = 0.0;

    for (int i = 0; i < 9; i++) {
      int idx = (startingSubIndex + i) % 9;
      double arc = (dasaYears[planetOrder[idx]]! / 120.0) * nakshatraSpan;
      if (degreeInsideStar <= accumulatedArc + arc) {
        subIndex = idx; subSpan = arc; subStartArc = accumulatedArc; break;
      }
      accumulatedArc += arc;
    }

    double degreeInsideSub = degreeInsideStar - subStartArc;
    double accumulatedSSArc = 0.0;
    for (int i = 0; i < 9; i++) {
      int idx = (subIndex + i) % 9;
      double arc = (dasaYears[planetOrder[idx]]! / 120.0) * subSpan;
      if (degreeInsideSub <= accumulatedSSArc + arc + 1e-9) return planetOrder[idx];
      accumulatedSSArc += arc;
    }
    return 'Unknown';
  }

  static String getSubSubSubLord(double degree) {
    double nakshatraSpan = 13.0 + (20.0 / 60.0);
    int starIndex = (degree / nakshatraSpan).floor();
    double degreeInsideStar = degree % nakshatraSpan;
    int startingSubIndex = starIndex % 9;
    double accumulatedArc = 0.0;
    int subIndex = 0; double subSpan = 0.0; double subStartArc = 0.0;

    for (int i = 0; i < 9; i++) {
      int idx = (startingSubIndex + i) % 9;
      double arc = (dasaYears[planetOrder[idx]]! / 120.0) * nakshatraSpan;
      if (degreeInsideStar <= accumulatedArc + arc) {
        subIndex = idx; subSpan = arc; subStartArc = accumulatedArc; break;
      }
      accumulatedArc += arc;
    }

    double degreeInsideSub = degreeInsideStar - subStartArc;
    double accumulatedSSArc = 0.0;
    int ssIndex = 0; double ssSpan = 0.0; double ssStartArc = 0.0;

    for (int i = 0; i < 9; i++) {
      int idx = (subIndex + i) % 9;
      double arc = (dasaYears[planetOrder[idx]]! / 120.0) * subSpan;
      if (degreeInsideSub <= accumulatedSSArc + arc) {
        ssIndex = idx; ssSpan = arc; ssStartArc = accumulatedSSArc; break;
      }
      accumulatedSSArc += arc;
    }

    double degreeInsideSS = degreeInsideSub - ssStartArc;
    double accumulatedSSSArc = 0.0;
    for (int i = 0; i < 9; i++) {
      int idx = (ssIndex + i) % 9;
      double arc = (dasaYears[planetOrder[idx]]! / 120.0) * ssSpan;
      if (degreeInsideSS <= accumulatedSSSArc + arc + 1e-9) return planetOrder[idx];
      accumulatedSSSArc += arc;
    }
    return 'Unknown';
  }

  static int getOccupantHouse(double planetDeg, List<double> cusps) {
    for (int i = 1; i <= 11; i++) {
      double currentCusp = cusps[i];
      double nextCusp = cusps[i+1];
      if (currentCusp < nextCusp) {
        if (planetDeg >= currentCusp && planetDeg < nextCusp) return i;
      } else {
        if (planetDeg >= currentCusp || planetDeg < nextCusp) return i;
      }
    }
    return 12;
  }

  static DateTime addDbaPeriod(DateTime startDate, double totalYearsToAdd) {
    double totalDays = totalYearsToAdd * 365.24219;
    int days = totalDays.floor();
    double fractionalDay = totalDays - days;
    int hours = (fractionalDay * 24).floor();
    double fractionalHour = (fractionalDay * 24) - hours;
    int minutes = (fractionalHour * 60).floor();
    double fractionalMinute = (fractionalHour * 60) - minutes;
    int seconds = (fractionalMinute * 60).round();
    return startDate.add(Duration(days: days, hours: hours, minutes: minutes, seconds: seconds));
  }

  static List<KpDasa> calculateDBA(double moonDegree, DateTime birthDate) {
    double naksSpan = 13.3333333333;
    int naksIndex = (moonDegree / naksSpan).floor();
    double passedNaks = moonDegree % naksSpan;
    double passedFraction = passedNaks / naksSpan;

    int startLordIdx = naksIndex % 9;
    String firstLord = planetOrder[startLordIdx];

    double passedYears = passedFraction * dasaYears[firstLord]!;
    DateTime theoreticalStart = addDbaPeriod(birthDate, -passedYears);

    List<KpDasa> timeline = [];
    DateTime currentStart = theoreticalStart;

    for (int i = 0; i < 9; i++) {
      int dIdx = (startLordIdx + i) % 9;
      String dLord = planetOrder[dIdx];
      double dYears = dasaYears[dLord]!.toDouble();
      DateTime currentEnd = addDbaPeriod(currentStart, dYears);

      List<KpBhukti> bhuktis = [];
      DateTime bStart = currentStart;

      for (int j = 0; j < 9; j++) {
        int bIdx = (dIdx + j) % 9;
        String bLord = planetOrder[bIdx];
        double bYears = (dasaYears[bLord]! / 120.0) * dYears;
        DateTime bEnd = addDbaPeriod(bStart, bYears);

        List<KpAntara> antaras = [];
        DateTime aStart = bStart;

        for (int k = 0; k < 9; k++) {
          int aIdx = (bIdx + k) % 9;
          String aLord = planetOrder[aIdx];
          double aYears = (dasaYears[aLord]! / 120.0) * bYears;
          DateTime aEnd = addDbaPeriod(aStart, aYears);
          antaras.add(KpAntara(lord: aLord, endDate: aEnd));
          aStart = aEnd;
        }

        bhuktis.add(KpBhukti(lord: bLord, endDate: bEnd, antaras: antaras));
        bStart = bEnd;
      }

      timeline.add(KpDasa(lord: dLord, startDate: currentStart, endDate: currentEnd, bhuktis: bhuktis));
      currentStart = currentEnd;
    }
    return timeline;
  }

  static Future<KpChartResult> calculateChart(KpHoroscopeData data) async {
    // --- இங்குதான் பிழை நிரந்தரமாக சரி செய்யப்பட்டுள்ளது ---
    // Engine-ஐ ஸ்டார்ட் செய்யும் கட்டளையை ஒருமுறை மட்டுமே அனுப்புகிறோம்.
    _engineInitFuture ??= KpAstronomyCore.initEngine();
    await _engineInitFuture;

    var dParts = data.dob.split('-');
    int day = int.parse(dParts[0]);
    int month = int.parse(dParts[1]);
    int year = int.parse(dParts[2]);

    var timeParts = data.time.split(' ');
    var hm = timeParts[0].split(':');
    int h = int.parse(hm[0]);
    int m = int.parse(hm[1]);
    String ampm = timeParts[1];

    if (ampm == 'PM' && h != 12) h += 12;
    if (ampm == 'AM' && h == 12) h = 0;

    double hourIST = h + (m / 60.0);
    double hourUTC = hourIST - data.timeZone;

    final jd = Sweph.swe_julday(year, month, day, hourUTC, CalendarType.SE_GREG_CAL);

    double lat = data.lat;
    double lon = data.lon;

    List<double> rawCusps = KpAstronomyCore.getPlacidusCusps(jd, lat, lon);

    List<KpCusp> cuspsList = [];
    for(int i=1; i<=12; i++) {
      double deg = rawCusps[i];
      cuspsList.add(KpCusp(cuspNumber: i, degree: deg, signLord: getSignLord(deg), starLord: getStarLord(deg), subLord: getSubLord(deg), subSubLord: getSubSubLord(deg), subSubSubLord: getSubSubSubLord(deg)));
    }

    List<KpPlanet> planetsList = [];
    Map<String, HeavenlyBody> pMap = {
      'Sun': HeavenlyBody.SE_SUN, 'Moon': HeavenlyBody.SE_MOON, 'Mars': HeavenlyBody.SE_MARS,
      'Mercury': HeavenlyBody.SE_MERCURY, 'Jupiter': HeavenlyBody.SE_JUPITER,
      'Venus': HeavenlyBody.SE_VENUS, 'Saturn': HeavenlyBody.SE_SATURN,
    };

    pMap.forEach((name, body) {
      double deg = KpAstronomyCore.getPlanetDegree(jd, body);
      bool isRet = KpAstronomyCore.isPlanetRetrograde(jd, body);
      planetsList.add(KpPlanet(name: name, degree: deg, signLord: getSignLord(deg), starLord: getStarLord(deg), subLord: getSubLord(deg), subSubLord: getSubSubLord(deg), subSubSubLord: getSubSubSubLord(deg), occupantHouse: getOccupantHouse(deg, rawCusps), isRetrograde: isRet));
    });

    double rahuDeg = KpAstronomyCore.getPlanetDegree(jd, HeavenlyBody.SE_MEAN_NODE);
    planetsList.add(KpPlanet(name: 'Rahu', degree: rahuDeg, signLord: getSignLord(rahuDeg), starLord: getStarLord(rahuDeg), subLord: getSubLord(rahuDeg), subSubLord: getSubSubLord(rahuDeg), subSubSubLord: getSubSubSubLord(rahuDeg), occupantHouse: getOccupantHouse(rahuDeg, rawCusps), isRetrograde: true));

    double ketuDeg = (rahuDeg + 180.0) % 360.0;
    planetsList.add(KpPlanet(name: 'Ketu', degree: ketuDeg, signLord: getSignLord(ketuDeg), starLord: getStarLord(ketuDeg), subLord: getSubLord(ketuDeg), subSubLord: getSubSubLord(ketuDeg), subSubSubLord: getSubSubSubLord(ketuDeg), occupantHouse: getOccupantHouse(ketuDeg, rawCusps), isRetrograde: true));

    final geoPos = GeoPosition(lon, lat, 0.0);
    double startSearchJD = Sweph.swe_julday(year, month, day, 0.0, CalendarType.SE_GREG_CAL);

    final dynamic riseResult = Sweph.swe_rise_trans(startSearchJD, HeavenlyBody.SE_SUN, SwephFlag.SEFLG_SWIEPH, RiseSetTransitFlag.SE_CALC_RISE | RiseSetTransitFlag.SE_BIT_DISC_CENTER, geoPos, 0.0, 0.0);
    double sunriseJD = (riseResult is double) ? riseResult : riseResult.rise;

    final dynamic setResult = Sweph.swe_rise_trans(sunriseJD + 0.1, HeavenlyBody.SE_SUN, SwephFlag.SEFLG_SWIEPH, RiseSetTransitFlag.SE_CALC_SET | RiseSetTransitFlag.SE_BIT_DISC_CENTER, geoPos, 0.0, 0.0);
    double sunsetJD = (setResult is double) ? setResult : setResult.set;

    bool isBeforeSunrise = jd < sunriseJD;
    double effectiveSunrise = sunriseJD;
    double effectiveSunset = sunsetJD;
    int effectiveWeekday = DateTime(year, month, day).weekday;

    if (isBeforeSunrise) {
      effectiveWeekday -= 1;
      if (effectiveWeekday == 0) effectiveWeekday = 7;

      final dynamic prevRiseResult = Sweph.swe_rise_trans(startSearchJD - 1.0, HeavenlyBody.SE_SUN, SwephFlag.SEFLG_SWIEPH, RiseSetTransitFlag.SE_CALC_RISE | RiseSetTransitFlag.SE_BIT_DISC_CENTER, geoPos, 0.0, 0.0);
      double prevSunrise = (prevRiseResult is double) ? prevRiseResult : prevRiseResult.rise;

      final dynamic prevSetResult = Sweph.swe_rise_trans(prevSunrise + 0.1, HeavenlyBody.SE_SUN, SwephFlag.SEFLG_SWIEPH, RiseSetTransitFlag.SE_CALC_SET | RiseSetTransitFlag.SE_BIT_DISC_CENTER, geoPos, 0.0, 0.0);
      double prevSunset = (prevSetResult is double) ? prevSetResult : prevSetResult.set;

      effectiveSunrise = prevSunrise;
      effectiveSunset = prevSunset;
    }

    final dynamic nextRiseResult = Sweph.swe_rise_trans(effectiveSunset + 0.1, HeavenlyBody.SE_SUN, SwephFlag.SEFLG_SWIEPH, RiseSetTransitFlag.SE_CALC_RISE | RiseSetTransitFlag.SE_BIT_DISC_CENTER, geoPos, 0.0, 0.0);
    double nextSunriseJD = (nextRiseResult is double) ? nextRiseResult : nextRiseResult.rise;

    bool isDayBirth = (jd >= effectiveSunrise && jd < effectiveSunset);
    int dayIndex = effectiveWeekday % 7;

    Map<int, Map<String, int>> mandiSegmentTable = {
      0: {'D': 7, 'N': 3}, 1: {'D': 6, 'N': 2}, 2: {'D': 5, 'N': 1},
      3: {'D': 4, 'N': 7}, 4: {'D': 3, 'N': 6}, 5: {'D': 2, 'N': 5}, 6: {'D': 1, 'N': 4}
    };

    int segmentNumber = isDayBirth ? mandiSegmentTable[dayIndex]!['D']! : mandiSegmentTable[dayIndex]!['N']!;
    double durationJD = isDayBirth ? (effectiveSunset - effectiveSunrise) : (nextSunriseJD - effectiveSunset);
    double startJD = isDayBirth ? effectiveSunrise : effectiveSunset;

    double factor = (segmentNumber - 0.5) / 8.0;
    double mandiTimeJD = startJD + (durationJD * factor);

    double mandiDeg = KpAstronomyCore.getPlacidusCusps(mandiTimeJD, lat, lon)[1];
    planetsList.add(KpPlanet(name: 'Mandi', degree: mandiDeg, signLord: getSignLord(mandiDeg), starLord: getStarLord(mandiDeg), subLord: getSubLord(mandiDeg), subSubLord: getSubSubLord(mandiDeg), subSubSubLord: getSubSubSubLord(mandiDeg), occupantHouse: getOccupantHouse(mandiDeg, rawCusps), isRetrograde: false));

    DateTime bDate = DateTime(year, month, day, h, m);
    double moonDeg = planetsList.firstWhere((p) => p.name == 'Moon').degree;
    List<KpDasa> dbaTimeline = calculateDBA(moonDeg, bDate);

    double lagnaDeg = cuspsList[0].degree;
    Map<String, String> rp = KpRulingPlanetsLogic.calculateRP(year, month, day, hourIST, lat, lon, data.timeZone, lagnaDeg, moonDeg);

    return KpChartResult(planetsList, cuspsList, dbaTimeline, rp);
  }
}