import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http; 
import 'dart:convert'; 

import 'kp_dashboard_screen.dart';
import 'kp_state_manager.dart';
import 'indian_cities.dart'; 

class KpHoraryInputScreen extends ConsumerStatefulWidget {
  const KpHoraryInputScreen({super.key});

  @override
  ConsumerState<KpHoraryInputScreen> createState() => _KpHoraryInputScreenState();
}

class _KpHoraryInputScreenState extends ConsumerState<KpHoraryInputScreen> {
  final _formKey = GlobalKey<FormState>(); 
  
  // தற்போதைய நேரம் / இடம்
  double selectedLat = 11.3410; 
  double selectedLon = 77.7172;
  String selectedLocationDisplay = ''; 
  String selectedAmPm = 'AM';

  final _clientNameCtrl = TextEditingController();
  final _horaryNumCtrl = TextEditingController(); // 1 to 249
  final _questionCtrl = TextEditingController(); 
  
  final _placeCtrl = TextEditingController(); 
  final _tzCtrl = TextEditingController(text: '5.5'); 
  
  final _ddCtrl = TextEditingController();
  final _mmCtrl = TextEditingController();
  final _yyyyCtrl = TextEditingController();
  final _hhCtrl = TextEditingController();
  final _minCtrl = TextEditingController();

  String searchQuery = '';
  List<Map<String, dynamic>> localResults = [];
  bool isSearchingNet = false;

  @override
  void initState() {
    super.initState();
    // பிரசன்னத்திற்கு தற்போதைய தேதி மற்றும் நேரம் தானாக நிரப்பப்படும்
    DateTime now = DateTime.now();
    _ddCtrl.text = now.day.toString().padLeft(2, '0');
    _mmCtrl.text = now.month.toString().padLeft(2, '0');
    _yyyyCtrl.text = now.year.toString();
    
    int hour = now.hour % 12;
    if (hour == 0) hour = 12;
    _hhCtrl.text = hour.toString().padLeft(2, '0');
    _minCtrl.text = now.minute.toString().padLeft(2, '0');
    selectedAmPm = now.hour >= 12 ? 'PM' : 'AM';
  }

  // இணையத் தேடல் (அதே லாஜிக்)
  Future<void> _searchInternet(String query) async {
    setState(() { isSearchingNet = true; FocusScope.of(context).unfocus(); });
    try {
      final url = Uri.parse('https://geocoding-api.open-meteo.com/v1/search?name=$query&count=1&language=en&format=json');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['results'] != null && data['results'].isNotEmpty) {
          var city = data['results'][0];
          double lat = city['latitude'];
          double lon = city['longitude'];
          String cityName = city['name'];
          String country = city['country'] ?? '';

          final tzUrl = Uri.parse('https://timeapi.io/api/TimeZone/coordinate?latitude=$lat&longitude=$lon');
          final tzRes = await http.get(tzUrl);
          double offsetHours = 5.5; 
          if (tzRes.statusCode == 200) {
            final tzData = jsonDecode(tzRes.body);
            offsetHours = tzData['currentUtcOffset']['seconds'] / 3600.0;
          }

          setState(() {
            selectedLat = lat;
            selectedLon = lon;
            _tzCtrl.text = offsetHours.toStringAsFixed(1);
            _placeCtrl.text = '$cityName, $country';
            selectedLocationDisplay = 'தேர்வு: $cityName (Lat: ${lat.toStringAsFixed(2)}, Lng: ${lon.toStringAsFixed(2)})';
            searchQuery = ''; 
          });
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ஊர் வெற்றிகரமாக எடுக்கப்பட்டது!'), backgroundColor: Colors.green));
        } else {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ஊர் கிடைக்கவில்லை.'), backgroundColor: Colors.red));
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('இணையத் தொடர்பு பிழை!'), backgroundColor: Colors.red));
    }
    setState(() { isSearchingNet = false; });
  }

  Widget _buildNumberBox(String hint, int maxLength, double width, TextEditingController ctrl) {
    return SizedBox(
      width: width,
      child: TextFormField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(maxLength)],
        decoration: InputDecoration(labelText: hint, border: const OutlineInputBorder(), contentPadding: const EdgeInsets.symmetric(vertical: 15)),
        validator: (value) => (value == null || value.isEmpty) ? '*' : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KP பிரசன்னம் (Horary)', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey, 
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // பிரசன்ன எண் (மிக முக்கியம்)
              const Text('பிரசன்ன எண் (1 முதல் 249 வரை)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent, fontSize: 16)),
              const SizedBox(height: 8),
              TextFormField(
                controller: _horaryNumCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                decoration: InputDecoration(
                  labelText: 'எண்ணை உள்ளிடுக (உ-ம்: 108)', 
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)), 
                  prefixIcon: const Icon(Icons.looks_one, color: Colors.blueAccent),
                  filled: true,
                  fillColor: Colors.blue.shade50
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'எண்ணை உள்ளிடவும்';
                  int? num = int.tryParse(value);
                  if (num == null || num < 1 || num > 249) return 'எண் 1 முதல் 249-க்குள் இருக்க வேண்டும்!';
                  return null;
                }
              ),
              const SizedBox(height: 20),

              // வாடிக்கையாளர் பெயர் & கேள்வி
              TextFormField(
                controller: _clientNameCtrl, 
                decoration: const InputDecoration(labelText: 'வாடிக்கையாளர் பெயர் (Optional):', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person))
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _questionCtrl, 
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'கேள்வி என்ன? (Optional):', border: OutlineInputBorder(), prefixIcon: Icon(Icons.help_outline))
              ),
              const SizedBox(height: 20),
              
              // பிறந்த ஊர் தேடல்
              Container(
                decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade400), borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('பிரசன்னம் பார்க்கும் ஊர்', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent, fontSize: 16)),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _placeCtrl,
                      decoration: InputDecoration(
                        hintText: 'Type city name...',
                        suffixIcon: const Icon(Icons.search, color: Colors.black54),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0)
                      ),
                      onChanged: (val) {
                        setState(() {
                          searchQuery = val;
                          if (val.isEmpty) { localResults = []; } 
                          else {
                            localResults = indianCitiesData.where((city) => city['name'].toString().toLowerCase().contains(val.toLowerCase())).toList();
                          }
                        });
                      },
                    ),
                    if (searchQuery.isNotEmpty && localResults.isNotEmpty)
                      Container(
                        constraints: const BoxConstraints(maxHeight: 150),
                        margin: const EdgeInsets.only(top: 5),
                        decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), color: Colors.grey.shade50),
                        child: ListView.builder(
                          shrinkWrap: true,
                          itemCount: localResults.length > 4 ? 4 : localResults.length,
                          itemBuilder: (context, index) {
                            var city = localResults[index];
                            return ListTile(
                              dense: true,
                              title: Text(city['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                              onTap: () {
                                setState(() {
                                  selectedLat = city['lat'];
                                  selectedLon = city['lng'];
                                  _tzCtrl.text = '5.5'; 
                                  selectedLocationDisplay = 'தேர்வு: ${city['name']} (Lat: $selectedLat, Lng: $selectedLon)';
                                  searchQuery = '';
                                  _placeCtrl.text = city['name'];
                                  FocusScope.of(context).unfocus();
                                });
                              },
                            );
                          },
                        ),
                      ),
                    if (searchQuery.isNotEmpty && localResults.isEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 10),
                        decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(5)),
                        child: ListTile(
                          leading: const Icon(Icons.public, color: Colors.blue, size: 30),
                          title: Text("'$searchQuery' இணையத்தில் தேடவும்...", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          onTap: () => _searchInternet(searchQuery),
                        ),
                      ),
                    if (isSearchingNet) const Padding(padding: EdgeInsets.all(10.0), child: Center(child: CircularProgressIndicator(color: Colors.blueAccent))),
                    if (selectedLocationDisplay.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12.0),
                        child: Text(selectedLocationDisplay, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 14)),
                      )
                  ],
                ),
              ),

              const SizedBox(height: 20),
              const Text('பிரசன்னம் பார்க்கும் தேதி & நேரம்', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildNumberBox('DD', 2, 60, _ddCtrl), const Text(' / ', style: TextStyle(fontSize: 20, color: Colors.grey)),
                  _buildNumberBox('MM', 2, 60, _mmCtrl), const Text(' / ', style: TextStyle(fontSize: 20, color: Colors.grey)),
                  _buildNumberBox('YYYY', 4, 90, _yyyyCtrl),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  _buildNumberBox('HH', 2, 60, _hhCtrl), const Text(' : ', style: TextStyle(fontSize: 20, color: Colors.grey)),
                  _buildNumberBox('MM', 2, 60, _minCtrl), const SizedBox(width: 15),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(4)),
                      child: DropdownButton<String>(
                        value: selectedAmPm,
                        isExpanded: true, underline: const SizedBox(),
                        items: const [DropdownMenuItem(value: 'AM', child: Text('AM')), DropdownMenuItem(value: 'PM', child: Text('PM'))],
                        onChanged: (value) { setState(() { selectedAmPm = value!; }); },
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      if (selectedLocationDisplay.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('தயவுசெய்து ஊரைத் தேர்ந்தெடுக்கவும்!'), backgroundColor: Colors.red));
                        return;
                      }

                      final dob = '${_ddCtrl.text}-${_mmCtrl.text}-${_yyyyCtrl.text}';
                      final time = '${_hhCtrl.text}:${_minCtrl.text} $selectedAmPm'; 
                      
                      final inputData = KpHoroscopeData(
                        name: _clientNameCtrl.text.isEmpty ? 'வாடிக்கையாளர்' : _clientNameCtrl.text, 
                        gender: 'Unknown', // பிரசன்னத்திற்கு பாலினம் தேவையில்லை
                        dob: dob, time: time, 
                        place: _placeCtrl.text, lat: selectedLat, lon: selectedLon,
                        timeZone: double.tryParse(_tzCtrl.text) ?? 5.5,
                        horaryNumber: int.parse(_horaryNumCtrl.text),
                        horaryQuestion: _questionCtrl.text
                      );
                      
                      ref.read(kpDataProvider.notifier).saveData(inputData);
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const KpDashboardScreen()));
                    }
                  },
                  child: const Text('பிரசன்னம் கணிக்கவும்', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}