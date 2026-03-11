import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart'; // இங்குதான் திருத்தம் செய்யப்பட்டுள்ளது
import 'kp_state_manager.dart';

class KpStorageService {
  static const String _key = 'saved_horoscopes';
  static const String _loveKey = 'saved_love_matches'; 

  // -----------------------------------------------------------------
  // 1. ஒற்றை ஜாதகச் சேமிப்பு (பழையது - டூப்ளிகேட் தடுப்புடன்)
  // -----------------------------------------------------------------
  static Future<void> saveHoroscope(KpHoroscopeData data) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> savedList = prefs.getStringList(_key) ?? [];

    // டூப்ளிகேட் செக்: பெயரும் பிறந்த தேதியும் ஏற்கனவே இருக்கிறதா எனப் பார்க்கிறோம்
    bool isDuplicate = false;
    for (String savedStr in savedList) {
      var map = jsonDecode(savedStr);
      if (map['name'] == data.name && map['dob'] == data.dob) {
        isDuplicate = true;
        break; 
      }
    }

    if (!isDuplicate) {
      Map<String, dynamic> mapData = {
        'name': data.name, 'gender': data.gender, 'dob': data.dob, 'time': data.time, 
        'place': data.place, 'lat': data.lat, 'lon': data.lon, 'timeZone': data.timeZone, 
      };
      savedList.add(jsonEncode(mapData));
      await prefs.setStringList(_key, savedList);
    }
  }

  static Future<List<KpHoroscopeData>> getSavedHoroscopes() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> savedList = prefs.getStringList(_key) ?? [];
    return savedList.map((str) {
      var map = jsonDecode(str);
      return KpHoroscopeData(
        name: map['name'], gender: map['gender'], dob: map['dob'], time: map['time'], place: map['place'],
        lat: (map['lat'] ?? 11.3410).toDouble(), lon: (map['lon'] ?? 77.7172).toDouble(), timeZone: (map['timeZone'] ?? 5.5).toDouble(), 
      );
    }).toList();
  }

  static Future<void> deleteHoroscope(int index) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> savedList = prefs.getStringList(_key) ?? [];
    if (index >= 0 && index < savedList.length) {
      savedList.removeAt(index);
      await prefs.setStringList(_key, savedList);
    }
  }

  // -----------------------------------------------------------------
  // 2. KP பொருத்தம் (Love Match) சேமிப்பு (டூப்ளிகேட் தடுப்புடன்)
  // -----------------------------------------------------------------
  static Future<void> saveLoveMatch(KpLoveMatchData data) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> savedList = prefs.getStringList(_loveKey) ?? [];

    // டூப்ளிகேட் செக்: இருவரின் பெயரும் பிறந்த தேதியும் ஏற்கனவே இருக்கிறதா எனப் பார்க்கிறோம்
    bool isDuplicate = false;
    for (String savedStr in savedList) {
      var map = jsonDecode(savedStr);
      var sA = map['personA'];
      var sB = map['personB'];
      
      if (sA['name'] == data.personA.name && sA['dob'] == data.personA.dob &&
          sB['name'] == data.personB.name && sB['dob'] == data.personB.dob) {
        isDuplicate = true;
        break; 
      }
    }

    if (!isDuplicate) {
      Map<String, dynamic> mapA = {
        'name': data.personA.name, 'gender': data.personA.gender, 'dob': data.personA.dob, 
        'time': data.personA.time, 'place': data.personA.place, 'lat': data.personA.lat, 
        'lon': data.personA.lon, 'timeZone': data.personA.timeZone, 
      };
      Map<String, dynamic> mapB = {
        'name': data.personB.name, 'gender': data.personB.gender, 'dob': data.personB.dob, 
        'time': data.personB.time, 'place': data.personB.place, 'lat': data.personB.lat, 
        'lon': data.personB.lon, 'timeZone': data.personB.timeZone, 
      };
      
      savedList.add(jsonEncode({'personA': mapA, 'personB': mapB}));
      await prefs.setStringList(_loveKey, savedList);
    }
  }

  static Future<List<KpLoveMatchData>> getSavedLoveMatches() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> savedList = prefs.getStringList(_loveKey) ?? [];

    return savedList.map((str) {
      var map = jsonDecode(str);
      var mapA = map['personA'];
      var mapB = map['personB'];

      var personA = KpHoroscopeData(
        name: mapA['name'] ?? '', gender: mapA['gender'] ?? 'Unknown', dob: mapA['dob'] ?? '', time: mapA['time'] ?? '', 
        place: mapA['place'] ?? '', lat: (mapA['lat'] ?? 11.3410).toDouble(), lon: (mapA['lon'] ?? 77.7172).toDouble(), timeZone: (mapA['timeZone'] ?? 5.5).toDouble(), 
      );
      var personB = KpHoroscopeData(
        name: mapB['name'] ?? '', gender: mapB['gender'] ?? 'Unknown', dob: mapB['dob'] ?? '', time: mapB['time'] ?? '', 
        place: mapB['place'] ?? '', lat: (mapB['lat'] ?? 11.3410).toDouble(), lon: (mapB['lon'] ?? 77.7172).toDouble(), timeZone: (mapB['timeZone'] ?? 5.5).toDouble(), 
      );

      return KpLoveMatchData(personA: personA, personB: personB);
    }).toList();
  }

  static Future<void> deleteLoveMatch(int index) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> savedList = prefs.getStringList(_loveKey) ?? [];
    if (index >= 0 && index < savedList.length) {
      savedList.removeAt(index);
      await prefs.setStringList(_loveKey, savedList);
    }
  }
}