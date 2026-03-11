// kp_input_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http; 
import 'dart:convert'; 

import 'kp_dashboard_screen.dart';
import 'kp_state_manager.dart';
import 'kp_storage_service.dart'; 
import 'indian_cities.dart'; 

class KpInputScreen extends ConsumerStatefulWidget {
  const KpInputScreen({super.key});

  @override
  ConsumerState<KpInputScreen> createState() => _KpInputScreenState();
}

class _KpInputScreenState extends ConsumerState<KpInputScreen> {
  final _formKey = GlobalKey<FormState>(); 
  bool isSaveChecked = true; 
  String? selectedGender;
  String selectedAmPm = 'AM'; 
  
  double selectedLat = 11.3410; 
  double selectedLon = 77.7172;
  String selectedLocationDisplay = ''; // தேர்வான ஊரைக் காட்ட

  final _nameCtrl = TextEditingController();
  final _placeCtrl = TextEditingController(); 
  final _tzCtrl = TextEditingController(text: '5.5'); 
  
  final _ddCtrl = TextEditingController();
  final _mmCtrl = TextEditingController();
  final _yyyyCtrl = TextEditingController();
  final _hhCtrl = TextEditingController();
  final _minCtrl = TextEditingController();

  final _ddFocus = FocusNode();
  final _mmFocus = FocusNode();
  final _yyyyFocus = FocusNode();
  final _hhFocus = FocusNode();
  final _minFocus = FocusNode();

  // தேடலுக்கான மாறிகள்
  String searchQuery = '';
  List<Map<String, dynamic>> localResults = [];
  bool isSearchingNet = false;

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
          if (value.length == maxLength && nextFocus != null) FocusScope.of(context).requestFocus(nextFocus);
        },
        validator: (value) {
          if (value == null || value.isEmpty || value.length < maxLength) return '*';
          return null;
        },
      ),
    );
  }

  // --- புதிய இன்லைன் இணையத் தேடல் அல்காரிதம் ---
  Future<void> _searchInternet(String query) async {
    setState(() { isSearchingNet = true; FocusScope.of(context).unfocus(); });
    
    try {
      // 1. Open-Meteo Geocoding API (Google Geocoding போன்றே செயல்படும்)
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

          // 2. Timezone API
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
            searchQuery = ''; // தேடல் பட்டியலை மறைக்க
          });
          
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ஊர் வெற்றிகரமாக எடுக்கப்பட்டது!'), backgroundColor: Colors.green));
          }
        } else {
          if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ஊர் கிடைக்கவில்லை. சரியான ஆங்கிலப் பெயரைத் தரவும்.'), backgroundColor: Colors.red));
        }
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('இணையத் தொடர்பு பிழை! மீண்டும் முயலவும்.'), backgroundColor: Colors.red));
    }
    
    setState(() { isSearchingNet = false; });
  }

  void _showSavedFiles() async {
    List<KpHoroscopeData> savedFiles = await KpStorageService.getSavedHoroscopes();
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
                  const Text('Saved Files (சேமித்த ஜாதகங்கள்)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                  const Divider(),
                  Expanded(
                    child: savedFiles.isEmpty
                        ? const Center(child: Text('எந்த ஜாதகமும் சேமிக்கப்படவில்லை!'))
                        : ListView.builder(
                            itemCount: savedFiles.length,
                            itemBuilder: (context, index) {
                              final data = savedFiles[index];
                              return ListTile(
                                leading: const Icon(Icons.person, color: Colors.deepOrange),
                                title: Text(data.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text('${data.dob} | ${data.place}'),
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () async {
                                    await KpStorageService.deleteHoroscope(index);
                                    final updatedFiles = await KpStorageService.getSavedHoroscopes();
                                    setSheetState(() { savedFiles = updatedFiles; });
                                  },
                                ),
                                onTap: () {
                                  ref.read(kpDataProvider.notifier).saveData(data);
                                  Navigator.pop(context); 
                                  Navigator.push(context, MaterialPageRoute(builder: (context) => const KpDashboardScreen()));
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ஸ்ரீ வள்ளி ஜோதிடம்', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.folder_open, color: Colors.white, size: 28), onPressed: _showSavedFiles),
          const SizedBox(width: 10),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey, 
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'பெயர்:', border: OutlineInputBorder(), prefixIcon: Icon(Icons.person)), validator: (value) => value!.isEmpty ? 'பெயரை உள்ளிடவும்' : null),
              const SizedBox(height: 15),
              const Text('பாலினம்', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange)),
              const SizedBox(height: 5),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: const [DropdownMenuItem(value: 'Male', child: Text('ஆண்')), DropdownMenuItem(value: 'Female', child: Text('பெண்'))],
                onChanged: (value) { setState(() { selectedGender = value; }); },
                validator: (value) => value == null ? 'தேர்ந்தெடுக்கவும்' : null,
              ),
              const SizedBox(height: 20),
              
              // --- நீங்கள் கேட்ட புதிய Location Search Box டிசைன் ---
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade400),
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('பிறந்த ஊர்', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange, fontSize: 16)),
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
                          if (val.isEmpty) {
                            localResults = [];
                          } else {
                            localResults = indianCitiesData.where((city) => 
                              city['name'].toString().toLowerCase().contains(val.toLowerCase())
                            ).toList();
                          }
                        });
                      },
                    ),
                    
                    // உள்ளூர் முடிவுகள் இருந்தால் காட்டப்படும்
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
                                  _tzCtrl.text = '5.5'; // இந்தியா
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
                    
                    // ஊர் உள்ளூரில் இல்லையென்றால் இணையத் தேடல் ஆப்ஷன்
                    if (searchQuery.isNotEmpty && localResults.isEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 10),
                        decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(5)),
                        child: ListTile(
                          leading: const Icon(Icons.public, color: Colors.blue, size: 30),
                          title: Text("'$searchQuery' என்பதை இணையத்தில் தேடவும்...", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          subtitle: const Text("Google Geocoding மூலம் தேடப்படும்", style: TextStyle(color: Colors.black54, fontSize: 12)),
                          onTap: () => _searchInternet(searchQuery),
                        ),
                      ),

                    // லோடிங் ஐகான்
                    if (isSearchingNet)
                      const Padding(padding: EdgeInsets.all(10.0), child: Center(child: CircularProgressIndicator(color: Colors.deepOrange))),
                    
                    // தேர்வான ஊரின் விபரம் பச்சை நிறத்தில்
                    if (selectedLocationDisplay.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12.0),
                        child: Text(selectedLocationDisplay, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 14)),
                      )
                  ],
                ),
              ),

              const SizedBox(height: 20),
              const Text('பிறந்த தேதி (DD - MM - YYYY)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange)),
              const SizedBox(height: 5),
              Row(
                children: [
                  _buildNumberBox('DD', 2, _ddFocus, _mmFocus, 60, _ddCtrl), 
                  const Padding(padding: EdgeInsets.symmetric(horizontal: 5), child: Text('/', style: TextStyle(fontSize: 20, color: Colors.grey))),
                  _buildNumberBox('MM', 2, _mmFocus, _yyyyFocus, 60, _mmCtrl), 
                  const Padding(padding: EdgeInsets.symmetric(horizontal: 5), child: Text('/', style: TextStyle(fontSize: 20, color: Colors.grey))),
                  _buildNumberBox('YYYY', 4, _yyyyFocus, _hhFocus, 90, _yyyyCtrl),
                ],
              ),
              const SizedBox(height: 20),
              const Text('பிறந்த நேரம் (HH : MM)', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange)),
              const SizedBox(height: 5),
              Row(
                children: [
                  _buildNumberBox('HH', 2, _hhFocus, _minFocus, 60, _hhCtrl), 
                  const Padding(padding: EdgeInsets.symmetric(horizontal: 5), child: Text(':', style: TextStyle(fontSize: 20, color: Colors.grey))),
                  _buildNumberBox('MM', 2, _minFocus, null, 60, _minCtrl), 
                  const SizedBox(width: 15),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(4)),
                      child: DropdownButton<String>(
                        value: selectedAmPm,
                        isExpanded: true,
                        underline: const SizedBox(),
                        items: const [DropdownMenuItem(value: 'AM', child: Text('AM')), DropdownMenuItem(value: 'PM', child: Text('PM'))],
                        onChanged: (value) { setState(() { selectedAmPm = value!; }); },
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 35),
              Row(
                children: [
                  Checkbox(value: isSaveChecked, activeColor: Colors.deepOrange, onChanged: (value) { setState(() { isSaveChecked = value ?? true; }); }),
                  const Text('Save', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                  onPressed: () async {
                    if (_formKey.currentState!.validate()) {
                      if (selectedLocationDisplay.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('தயவுசெய்து பிறந்த ஊரைத் தேர்ந்தெடுக்கவும்!'), backgroundColor: Colors.red));
                        return;
                      }

                      final dob = '${_ddCtrl.text}-${_mmCtrl.text}-${_yyyyCtrl.text}';
                      final time = '${_hhCtrl.text}:${_minCtrl.text} $selectedAmPm'; 
                      
                      final inputData = KpHoroscopeData(
                        name: _nameCtrl.text, gender: selectedGender!, dob: dob, time: time, 
                        place: _placeCtrl.text, lat: selectedLat, lon: selectedLon,
                        timeZone: double.tryParse(_tzCtrl.text) ?? 5.5 
                      );

                      if (isSaveChecked) await KpStorageService.saveHoroscope(inputData);
                      
                      if (!context.mounted) return;
                      ref.read(kpDataProvider.notifier).saveData(inputData);
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const KpDashboardScreen()));
                    }
                  },
                  child: const Text('ஜாதகம் கணிக்கவும்', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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