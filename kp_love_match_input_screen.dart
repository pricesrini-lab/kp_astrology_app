import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http; 
import 'dart:convert'; 

import 'kp_state_manager.dart';
import 'indian_cities.dart';
import 'kp_storage_service.dart'; 
import 'kp_love_match_result_screen.dart';

class KpLoveMatchInputScreen extends ConsumerStatefulWidget {
  const KpLoveMatchInputScreen({super.key});

  @override
  ConsumerState<KpLoveMatchInputScreen> createState() => _KpLoveMatchInputScreenState();
}

class _KpLoveMatchInputScreenState extends ConsumerState<KpLoveMatchInputScreen> {
  final _formKey = GlobalKey<FormState>(); 
  bool isSaveChecked = true; 

  // --- Person A Variables & Focus Nodes ---
  final _nameCtrlA = TextEditingController();
  final _ddCtrlA = TextEditingController(); final _ddFocusA = FocusNode();
  final _mmCtrlA = TextEditingController(); final _mmFocusA = FocusNode();
  final _yyyyCtrlA = TextEditingController(); final _yyyyFocusA = FocusNode();
  final _hhCtrlA = TextEditingController(); final _hhFocusA = FocusNode();
  final _minCtrlA = TextEditingController(); final _minFocusA = FocusNode();
  final _placeCtrlA = TextEditingController();
  final _tzCtrlA = TextEditingController(text: '5.5');
  
  String amPmA = 'AM';
  double latA = 0.0, lonA = 0.0;
  String locationDisplayA = '';
  List<Map<String, dynamic>> localResultsA = [];
  bool isSearchingNetA = false;
  String searchQueryA = '';

  // --- Person B Variables & Focus Nodes ---
  final _nameCtrlB = TextEditingController();
  final _ddCtrlB = TextEditingController(); final _ddFocusB = FocusNode();
  final _mmCtrlB = TextEditingController(); final _mmFocusB = FocusNode();
  final _yyyyCtrlB = TextEditingController(); final _yyyyFocusB = FocusNode();
  final _hhCtrlB = TextEditingController(); final _hhFocusB = FocusNode();
  final _minCtrlB = TextEditingController(); final _minFocusB = FocusNode();
  final _placeCtrlB = TextEditingController();
  final _tzCtrlB = TextEditingController(text: '5.5');
  
  String amPmB = 'AM';
  double latB = 0.0, lonB = 0.0;
  String locationDisplayB = '';
  List<Map<String, dynamic>> localResultsB = [];
  bool isSearchingNetB = false;
  String searchQueryB = '';

  @override
  void dispose() {
    _ddFocusA.dispose(); _mmFocusA.dispose(); _yyyyFocusA.dispose(); _hhFocusA.dispose(); _minFocusA.dispose();
    _ddFocusB.dispose(); _mmFocusB.dispose(); _yyyyFocusB.dispose(); _hhFocusB.dispose(); _minFocusB.dispose();
    super.dispose();
  }

  Future<void> _searchInternet(String query, bool isPersonA) async {
    setState(() { isPersonA ? isSearchingNetA = true : isSearchingNetB = true; FocusScope.of(context).unfocus(); });
    try {
      final url = Uri.parse('https://geocoding-api.open-meteo.com/v1/search?name=$query&count=1&language=en&format=json');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['results'] != null && data['results'].isNotEmpty) {
          var city = data['results'][0];
          double lat = city['latitude']; double lon = city['longitude'];
          String cityName = city['name']; String country = city['country'] ?? '';

          final tzUrl = Uri.parse('https://timeapi.io/api/TimeZone/coordinate?latitude=$lat&longitude=$lon');
          final tzRes = await http.get(tzUrl);
          double offsetHours = 5.5; 
          if (tzRes.statusCode == 200) {
            final tzData = jsonDecode(tzRes.body);
            offsetHours = tzData['currentUtcOffset']['seconds'] / 3600.0;
          }

          setState(() {
            if (isPersonA) {
              latA = lat; lonA = lon; _tzCtrlA.text = offsetHours.toStringAsFixed(1); _placeCtrlA.text = '$cityName, $country';
              locationDisplayA = 'தேர்வு: $cityName'; searchQueryA = '';
            } else {
              latB = lat; lonB = lon; _tzCtrlB.text = offsetHours.toStringAsFixed(1); _placeCtrlB.text = '$cityName, $country';
              locationDisplayB = 'தேர்வு: $cityName'; searchQueryB = '';
            }
          });
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ஊர் வெற்றிகரமாக எடுக்கப்பட்டது!'), backgroundColor: Colors.green));
        } else {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ஊர் கிடைக்கவில்லை.'), backgroundColor: Colors.red));
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('இணையத் தொடர்பு பிழை!'), backgroundColor: Colors.red));
    }
    setState(() { isPersonA ? isSearchingNetA = false : isSearchingNetB = false; });
  }

  void _loadSavedData(KpLoveMatchData data) {
    setState(() {
      _nameCtrlA.text = data.personA.name;
      var dobA = data.personA.dob.split('-');
      if (dobA.length == 3) { _ddCtrlA.text = dobA[0]; _mmCtrlA.text = dobA[1]; _yyyyCtrlA.text = dobA[2]; }
      var timeA = data.personA.time.split(' ');
      if (timeA.length == 2) { var hmA = timeA[0].split(':'); _hhCtrlA.text = hmA[0]; _minCtrlA.text = hmA[1]; amPmA = timeA[1]; }
      _placeCtrlA.text = data.personA.place; latA = data.personA.lat; lonA = data.personA.lon; locationDisplayA = 'தேர்வு: ${data.personA.place}';
      
      _nameCtrlB.text = data.personB.name;
      var dobB = data.personB.dob.split('-');
      if (dobB.length == 3) { _ddCtrlB.text = dobB[0]; _mmCtrlB.text = dobB[1]; _yyyyCtrlB.text = dobB[2]; }
      var timeB = data.personB.time.split(' ');
      if (timeB.length == 2) { var hmB = timeB[0].split(':'); _hhCtrlB.text = hmB[0]; _minCtrlB.text = hmB[1]; amPmB = timeB[1]; }
      _placeCtrlB.text = data.personB.place; latB = data.personB.lat; lonB = data.personB.lon; locationDisplayB = 'தேர்வு: ${data.personB.place}';
    });
  }

  void _showSavedFiles() async {
    List<KpLoveMatchData> savedFiles = await KpStorageService.getSavedLoveMatches();
    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text('சேமித்த பொருத்தங்கள்', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.pinkAccent)),
                  const Divider(),
                  Expanded(
                    child: savedFiles.isEmpty
                        ? const Center(child: Text('எந்தத் தரவும் சேமிக்கப்படவில்லை!'))
                        : ListView.builder(
                            itemCount: savedFiles.length,
                            itemBuilder: (context, index) {
                              final data = savedFiles[index];
                              return ListTile(
                                leading: const Icon(Icons.favorite, color: Colors.pinkAccent),
                                title: Text('${data.personA.name} ♥ ${data.personB.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('${data.personA.place} | ${data.personB.place}'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () async {
                                    await KpStorageService.deleteLoveMatch(index);
                                    final updatedFiles = await KpStorageService.getSavedLoveMatches();
                                    setSheetState(() { savedFiles = updatedFiles; });
                                  },
                                ),
                                onTap: () {
                                  _loadSavedData(data);
                                  Navigator.pop(context); 
                                },
                              );
                            },
                          ),
                  )
                ],
              ),
            );
          }
        );
      },
    );
  }

  // Auto-Focus க்காக FocusNode-ஐ ஏற்கும் புதிய NumberBox
  Widget _buildNumberBox(String hint, int maxLength, FocusNode currentFocus, FocusNode? nextFocus, double width, TextEditingController ctrl) {
    return SizedBox(
      width: width,
      child: TextFormField(
        controller: ctrl, 
        focusNode: currentFocus,
        keyboardType: TextInputType.number, 
        textAlign: TextAlign.center,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(maxLength)],
        decoration: InputDecoration(labelText: hint, border: const OutlineInputBorder(), contentPadding: const EdgeInsets.symmetric(vertical: 15)),
        onChanged: (value) {
          if (value.length == maxLength && nextFocus != null) {
            FocusScope.of(context).requestFocus(nextFocus);
          }
        },
        validator: (value) => (value == null || value.isEmpty || value.length < maxLength) ? '*' : null,
      ),
    );
  }

  Widget _buildPersonFormCard(String title, bool isPersonA) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.pinkAccent.shade100, width: 1)),
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(isPersonA ? Icons.male : Icons.female, color: Colors.pinkAccent, size: 28),
                const SizedBox(width: 8),
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.pinkAccent)),
              ],
            ),
            const Divider(thickness: 1),
            const SizedBox(height: 10),
            
            TextFormField(
              controller: isPersonA ? _nameCtrlA : _nameCtrlB,
              decoration: InputDecoration(labelText: 'பெயர்', border: const OutlineInputBorder(), prefixIcon: const Icon(Icons.person), filled: true, fillColor: Colors.pink.shade50),
              validator: (val) => (val == null || val.isEmpty) ? 'பெயரை உள்ளிடவும்' : null,
            ),
            const SizedBox(height: 15),

            const Text('பிறந்த தேதி:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildNumberBox('DD', 2, isPersonA ? _ddFocusA : _ddFocusB, isPersonA ? _mmFocusA : _mmFocusB, 60, isPersonA ? _ddCtrlA : _ddCtrlB), 
                const Text(' / ', style: TextStyle(fontSize: 20, color: Colors.grey)),
                _buildNumberBox('MM', 2, isPersonA ? _mmFocusA : _mmFocusB, isPersonA ? _yyyyFocusA : _yyyyFocusB, 60, isPersonA ? _mmCtrlA : _mmCtrlB), 
                const Text(' / ', style: TextStyle(fontSize: 20, color: Colors.grey)),
                _buildNumberBox('YYYY', 4, isPersonA ? _yyyyFocusA : _yyyyFocusB, isPersonA ? _hhFocusA : _hhFocusB, 90, isPersonA ? _yyyyCtrlA : _yyyyCtrlB),
              ],
            ),
            const SizedBox(height: 15),

            const Text('பிறந்த நேரம்:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildNumberBox('HH', 2, isPersonA ? _hhFocusA : _hhFocusB, isPersonA ? _minFocusA : _minFocusB, 60, isPersonA ? _hhCtrlA : _hhCtrlB), 
                const Text(' : ', style: TextStyle(fontSize: 20, color: Colors.grey)),
                _buildNumberBox('MM', 2, isPersonA ? _minFocusA : _minFocusB, null, 60, isPersonA ? _minCtrlA : _minCtrlB), 
                const SizedBox(width: 15),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(4)),
                    child: DropdownButton<String>(
                      value: isPersonA ? amPmA : amPmB,
                      isExpanded: true, underline: const SizedBox(),
                      items: const [DropdownMenuItem(value: 'AM', child: Text('AM')), DropdownMenuItem(value: 'PM', child: Text('PM'))],
                      onChanged: (val) { setState(() { isPersonA ? amPmA = val! : amPmB = val!; }); },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),

            const Text('பிறந்த ஊர்:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: isPersonA ? _placeCtrlA : _placeCtrlB,
              decoration: InputDecoration(
                hintText: 'ஊரின் பெயரை ஆங்கிலத்தில் டைப் செய்யவும்...', suffixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(5)), contentPadding: const EdgeInsets.symmetric(horizontal: 10)
              ),
              onChanged: (val) {
                setState(() {
                  if (isPersonA) {
                    searchQueryA = val;
                    localResultsA = val.isEmpty ? [] : indianCitiesData.where((c) => c['name'].toString().toLowerCase().contains(val.toLowerCase())).toList();
                  } else {
                    searchQueryB = val;
                    localResultsB = val.isEmpty ? [] : indianCitiesData.where((c) => c['name'].toString().toLowerCase().contains(val.toLowerCase())).toList();
                  }
                });
              },
            ),
            
            if ((isPersonA ? searchQueryA : searchQueryB).isNotEmpty && (isPersonA ? localResultsA : localResultsB).isNotEmpty)
              Container(
                constraints: const BoxConstraints(maxHeight: 150), margin: const EdgeInsets.only(top: 5),
                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), color: Colors.grey.shade50),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: (isPersonA ? localResultsA : localResultsB).length > 3 ? 3 : (isPersonA ? localResultsA : localResultsB).length,
                  itemBuilder: (ctx, idx) {
                    var city = isPersonA ? localResultsA[idx] : localResultsB[idx];
                    return ListTile(
                      dense: true, title: Text(city['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                      onTap: () {
                        setState(() {
                          if (isPersonA) {
                            latA = city['lat']; lonA = city['lng']; _tzCtrlA.text = '5.5';
                            locationDisplayA = 'தேர்வு: ${city['name']}'; searchQueryA = ''; _placeCtrlA.text = city['name'];
                          } else {
                            latB = city['lat']; lonB = city['lng']; _tzCtrlB.text = '5.5';
                            locationDisplayB = 'தேர்வு: ${city['name']}'; searchQueryB = ''; _placeCtrlB.text = city['name'];
                          }
                          FocusScope.of(context).unfocus();
                        });
                      },
                    );
                  },
                ),
              ),
              
            if ((isPersonA ? searchQueryA : searchQueryB).isNotEmpty && (isPersonA ? localResultsA : localResultsB).isEmpty)
              ListTile(
                leading: const Icon(Icons.public, color: Colors.pinkAccent),
                title: Text("'${isPersonA ? searchQueryA : searchQueryB}' இணையத்தில் தேடவும்"),
                onTap: () => _searchInternet(isPersonA ? searchQueryA : searchQueryB, isPersonA),
              ),
              
            if (isPersonA ? isSearchingNetA : isSearchingNetB) const Center(child: CircularProgressIndicator(color: Colors.pinkAccent)),
            
            if ((isPersonA ? locationDisplayA : locationDisplayB).isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(isPersonA ? locationDisplayA : locationDisplayB, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
              )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KP Love Matching', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.pinkAccent,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.folder_open, color: Colors.white, size: 28), onPressed: _showSavedFiles),
          const SizedBox(width: 10),
        ],
      ),
      body: Container(
        color: Colors.pink.shade50.withOpacity(0.3),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 10),
                const Text('துல்லியமான KP சப்-லார்டு பொருத்தம்', style: TextStyle(color: Colors.pinkAccent, fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 20),
                
                _buildPersonFormCard('முதல் நபர் விவரங்கள்', true),
                _buildPersonFormCard('இரண்டாம் நபர் விவரங்கள்', false),

                const SizedBox(height: 10),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Checkbox(
                      value: isSaveChecked,
                      activeColor: Colors.pinkAccent,
                      onChanged: (val) => setState(() => isSaveChecked = val ?? true),
                    ),
                    const Text('பொருத்தத் தரவைச் சேமிக்க (Save)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.black87)),
                  ],
                ),
                const SizedBox(height: 5),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pinkAccent, foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      elevation: 5
                    ),
                    onPressed: () async {
                      if (!_formKey.currentState!.validate()) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('தவறான உள்ளீடுகள்! சிவப்பு நிறத்தில் காட்டும் தவறுகளைச் சரிசெய்யவும்.'), backgroundColor: Colors.red));
                        return; 
                      }
                      if (locationDisplayA.isEmpty || locationDisplayB.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('இருவரின் பிறந்த ஊரையும் தேர்ந்தெடுக்கவும்!'), backgroundColor: Colors.red));
                        return; 
                      }

                      final dataA = KpHoroscopeData(
                        name: _nameCtrlA.text, gender: 'Unknown',
                        dob: '${_ddCtrlA.text}-${_mmCtrlA.text}-${_yyyyCtrlA.text}',
                        time: '${_hhCtrlA.text}:${_minCtrlA.text} $amPmA',
                        place: _placeCtrlA.text, lat: latA, lon: lonA, timeZone: double.tryParse(_tzCtrlA.text) ?? 5.5,
                      );

                      final dataB = KpHoroscopeData(
                        name: _nameCtrlB.text, gender: 'Unknown',
                        dob: '${_ddCtrlB.text}-${_mmCtrlB.text}-${_yyyyCtrlB.text}',
                        time: '${_hhCtrlB.text}:${_minCtrlB.text} $amPmB',
                        place: _placeCtrlB.text, lat: latB, lon: lonB, timeZone: double.tryParse(_tzCtrlB.text) ?? 5.5,
                      );

                      final loveMatchData = KpLoveMatchData(personA: dataA, personB: dataB);

                      if (isSaveChecked) {
                        await KpStorageService.saveLoveMatch(loveMatchData);
                      }

                      ref.read(kpLoveMatchProvider.notifier).saveData(dataA, dataB);

                      if (context.mounted) {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const KpLoveMatchResultScreen()));
                      }
                    },
                    child: const Text('பொருத்தம் கணி (Calculate Match)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}