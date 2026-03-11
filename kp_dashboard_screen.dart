// kp_dashboard_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'kp_state_manager.dart';
import 'kp_math_utils.dart'; 
import 'kp_models.dart';
import 'kp_chart_widget.dart'; 
import 'kp_significators.dart';

class KpDashboardScreen extends ConsumerWidget {
  const KpDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userData = ref.watch(kpDataProvider);
    final chartAsync = ref.watch(chartProvider); 

    // இது பிரசன்னமா? சாதாரண ஜாதகமா? எனக் கண்டறியும் குறியீடு
    final bool isHorary = (userData?.horaryNumber ?? 0) > 0;
    final String appBarTitle = isHorary ? 'KP PRASANNAM' : 'KP ASTROLOGY';

    return DefaultTabController(
      length: 6, 
      child: Scaffold(
        appBar: AppBar(
          title: Text(appBarTitle, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.5)),
          centerTitle: true,
          backgroundColor: isHorary ? Colors.blueAccent : Colors.deepOrange, // பிரசன்னத்திற்கு நீல நிறம்
          foregroundColor: Colors.white,
          bottom: const TabBar(
            isScrollable: true,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            tabs: [
              Tab(text: 'Basic & RP', icon: Icon(Icons.person, size: 22)),
              Tab(text: 'கட்டங்கள்', icon: Icon(Icons.grid_on, size: 22)), 
              Tab(text: 'கிரகங்கள்', icon: Icon(Icons.public, size: 22)), 
              Tab(text: 'பாவங்கள்', icon: Icon(Icons.house, size: 22)),   
              Tab(text: 'தொடர்புகள்', icon: Icon(Icons.table_chart, size: 22)),
              Tab(text: 'DBA', icon: Icon(Icons.timeline, size: 22)),
            ],
          ),
        ),
        body: chartAsync.when(
          data: (chart) {
            if (chart == null) return const Center(child: Text('டேட்டா இல்லை'));
            return TabBarView(
              children: [
                _BasicDetailsTab(userData: userData!, rp: chart.rulingPlanets, isHorary: isHorary),
                _ChartsTab(planets: chart.planets, cusps: chart.cusps, userData: userData, dbaTimeline: chart.dbaTimeline, isHorary: isHorary),
                _PlanetsTab(planets: chart.planets), 
                _CuspsTab(cusps: chart.cusps),       
                _SignificatorsTab(planets: chart.planets, cusps: chart.cusps),
                _DbaTab(dbaTimeline: chart.dbaTimeline, dobStr: userData.dob),
              ],
            );
          },
          loading: () => Center(child: CircularProgressIndicator(color: isHorary ? Colors.blueAccent : Colors.deepOrange)),
          error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: Colors.red))),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// Tab 2: ராசி & நவாம்ச கட்டங்கள் (Charts Tab)
// ---------------------------------------------------------
class _ChartsTab extends StatefulWidget {
  final List<KpPlanet> planets;
  final List<KpCusp> cusps;
  final KpHoroscopeData userData;
  final List<KpDasa> dbaTimeline;
  final bool isHorary;

  const _ChartsTab({required this.planets, required this.cusps, required this.userData, required this.dbaTimeline, required this.isHorary});

  @override
  State<_ChartsTab> createState() => _ChartsTabState();
}

class _ChartsTabState extends State<_ChartsTab> {
  String selectedChart = 'D-1'; 

  int calculateAge(String dob) {
    try {
      var parts = dob.split('-');
      DateTime birthDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));
      DateTime today = DateTime.now();
      int age = today.year - birthDate.year;
      if (today.month < birthDate.month || (today.month == birthDate.month && today.day < birthDate.day)) age--;
      return age;
    } catch(e) { return 0; }
  }

  String _getCurrentDBA(List<KpDasa> timeline) {
    DateTime now = DateTime.now();
    for (var d in timeline) {
      if (now.isAfter(d.startDate) && now.isBefore(d.endDate)) {
        for (var b in d.bhuktis) {
          if (now.isBefore(b.endDate)) {
            for (var a in b.antaras) {
              if (now.isBefore(a.endDate)) {
                String dLord = KpMathUtils.tLord[d.lord] ?? d.lord;
                String bLord = KpMathUtils.tLord[b.lord] ?? b.lord;
                String aLord = KpMathUtils.tLord[a.lord] ?? a.lord;
                
                final date = a.endDate;
                final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
                final ampm = date.hour < 12 ? 'am' : 'pm';
                final min = date.minute.toString().padLeft(2, '0');
                final sec = date.second.toString().padLeft(2, '0');
                String endStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ($hour:$min:$sec $ampm)";

                return "$dLord திசை - $bLord புக்தி - $aLord அந்தரம்\n(முடிவு: $endStr)";
              }
            }
          }
        }
      }
    }
    return "தற்போதைய திசை கிடைக்கவில்லை";
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, String> shortTamilNames = {
      'Sun': 'சூரி', 'Moon': 'சந்', 'Mars': 'செவ்', 'Mercury': 'புத',
      'Jupiter': 'குரு', 'Venus': 'சுக்', 'Saturn': 'சனி', 'Rahu': 'ராகு', 'Ketu': 'கேது', 'Mandi': 'மாந்'
    };
    final List<String> rasiNames = ['மேஷம்', 'ரிஷபம்', 'மிதுனம்', 'கடகம்', 'சிம்மம்', 'கன்னி', 'துலாம்', 'விருச்சிகம்', 'தனுசு', 'மகரம்', 'கும்பம்', 'மீனம்'];

    Map<int, List<String>> rasiMap = {};
    Map<int, List<String>> navamsaMap = {};
    Map<int, List<String>> bhavaMap = {}; 
    Map<String, String> planetaryStatus = {}; 

    int lagnaRasi = (widget.cusps[0].degree / 30).floor();
    double lagnaNavamsaDeg = (widget.cusps[0].degree * 9) % 360.0;
    int lagnaNavamsaSign = (lagnaNavamsaDeg / 30).floor();
    
    int moonSign = 0;

    for (var c in widget.cusps) {
      int sign = (c.degree / 30).floor();
      bhavaMap.putIfAbsent(sign, () => []).add('பா-${c.cuspNumber}'); 
    }

    for (var p in widget.planets) {
      int rSign = (p.degree / 30).floor();
      int nSign = ((p.degree * 9) % 360.0 / 30).floor();
      String tName = shortTamilNames[p.name] ?? p.name;
      
      if (p.isRetrograde && p.name != 'Rahu' && p.name != 'Ketu') {
        tName = '($tName)';
      }

      rasiMap.putIfAbsent(rSign, () => []).add(tName);
      navamsaMap.putIfAbsent(nSign, () => []).add(tName);
      bhavaMap.putIfAbsent(rSign, () => []).add(tName);

      if (p.name == 'Moon') moonSign = rSign;

      if (p.name != 'Rahu' && p.name != 'Ketu' && p.name != 'Mandi') {
        String status = '';
        if (p.name == 'Sun') { if(rSign==4) status = 'ஆட்சி'; if(rSign==0) status = 'உச்சம்'; if(rSign==6) status = 'நீசம்'; }
        if (p.name == 'Moon') { if(rSign==3) status = 'ஆட்சி'; if(rSign==1) status = 'உச்சம்'; if(rSign==7) status = 'நீசம்'; }
        if (p.name == 'Mars') { if(rSign==0||rSign==7) status = 'ஆட்சி'; if(rSign==9) status = 'உச்சம்'; if(rSign==3) status = 'நீசம்'; }
        if (p.name == 'Mercury') { if(rSign==2||rSign==5) status = 'ஆட்சி'; if(rSign==5) status = 'உச்சம்'; if(rSign==11) status = 'நீசம்'; }
        if (p.name == 'Jupiter') { if(rSign==8||rSign==11) status = 'ஆட்சி'; if(rSign==3) status = 'உச்சம்'; if(rSign==9) status = 'நீசம்'; }
        if (p.name == 'Venus') { if(rSign==1||rSign==6) status = 'ஆட்சி'; if(rSign==11) status = 'உச்சம்'; if(rSign==5) status = 'நீசம்'; }
        if (p.name == 'Saturn') { if(rSign==9||rSign==10) status = 'ஆட்சி'; if(rSign==6) status = 'உச்சம்'; if(rSign==0) status = 'நீசம்'; }
        
        if (p.isRetrograde) status += (status.isEmpty ? 'வக்ரம்' : ' (வக்ரம்)');
        if (status.isNotEmpty) planetaryStatus[KpMathUtils.tPlanet[p.name] ?? p.name] = status;
      }
    }

    String ageStr = calculateAge(widget.userData.dob).toString();
    String rasiName = rasiNames[moonSign];
    String lagnaName = rasiNames[lagnaRasi];
    String currentDbaText = _getCurrentDBA(widget.dbaTimeline);
    
    Color themeColor = widget.isHorary ? Colors.blueAccent : Colors.deepOrange;

    Widget centerInfo = FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(widget.userData.name, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: themeColor)),
          const SizedBox(height: 4),
          if (!widget.isHorary) Text('$ageStr வயது', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: widget.isHorary ? Colors.blue.shade50 : Colors.orange.shade100, borderRadius: BorderRadius.circular(6)),
            child: Text('${widget.userData.dob}\n${widget.userData.time}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87)),
          ),
          const SizedBox(height: 8),
          Text('ராசி: $rasiName', style: const TextStyle(fontSize: 16, color: Colors.blue, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('லக்னம்: $lagnaName', style: const TextStyle(fontSize: 16, color: Colors.red, fontWeight: FontWeight.bold)),
        ],
      ),
    );

    double screenWidth = MediaQuery.of(context).size.width;
    double chartSize = screenWidth - 24; 
    if (chartSize < 350) chartSize = 350; 

    return ListView(
      padding: const EdgeInsets.all(12.0),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(border: Border.all(color: themeColor), borderRadius: BorderRadius.circular(8)),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedChart,
              isExpanded: true,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: themeColor),
              items: const [
                DropdownMenuItem(value: 'D-1', child: Text('ராசி கட்டம் (D-1)')),
                DropdownMenuItem(value: 'D-9', child: Text('நவாம்ச கட்டம் (D-9)')),
                DropdownMenuItem(value: 'Bhava', child: Text('பாவ கட்டம் (Nirayana)')),
              ],
              onChanged: (value) { setState(() { selectedChart = value!; }); },
            ),
          ),
        ),
        const SizedBox(height: 15),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal, 
          child: SizedBox(
            width: chartSize,
            height: chartSize, 
            child: selectedChart == 'D-1'
                ? KpChartWidget(signPlanets: rasiMap, lagnaSign: lagnaRasi, centerContent: centerInfo)
                : selectedChart == 'D-9'
                    ? KpChartWidget(signPlanets: navamsaMap, lagnaSign: lagnaNavamsaSign, centerContent: FittedBox(fit: BoxFit.scaleDown, child: Text('நவாம்சம்', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: themeColor))))
                    : KpChartWidget(signPlanets: bhavaMap, lagnaSign: lagnaRasi, centerContent: FittedBox(fit: BoxFit.scaleDown, child: Text('பாவ சக்கரம்\n(KP முறை)', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: themeColor)))),
          ),
        ),

        const SizedBox(height: 20),
        Divider(color: themeColor, thickness: 1.5),
        const SizedBox(height: 10),
        
        Text(widget.isHorary ? 'பிரசன்ன குறிப்புகள்:' : 'ஜாதகர் குறிப்புகள்:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: themeColor)),
        const SizedBox(height: 12),
        
        const Text('நடப்பு திசை - புத்தி:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87)),
        const SizedBox(height: 4),
        Text(currentDbaText, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 18),

        const Text('கிரக விஷேச நிலைகள்:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87)),
        const SizedBox(height: 6),
        if (planetaryStatus.isEmpty)
          const Text('- இல்லை -', style: TextStyle(color: Colors.grey, fontSize: 14))
        else
          ...planetaryStatus.entries.map((e) => Text('• ${e.key} : ${e.value}', style: const TextStyle(fontSize: 14, color: Colors.black87, fontWeight: FontWeight.w500))),
          
        const SizedBox(height: 30), 
      ],
    );
  }
}

// ---------------------------------------------------------
// Tab 1: அடிப்படை விவரங்கள் & ஆளும் கிரகங்கள் (RP)
// ---------------------------------------------------------
class _BasicDetailsTab extends StatelessWidget {
  final KpHoroscopeData userData;
  final Map<String, String> rp; 
  final bool isHorary;

  const _BasicDetailsTab({required this.userData, required this.rp, required this.isHorary});

  TableRow _buildRpRow(String title, String planetName) {
    String tName = KpMathUtils.tLord[planetName] ?? planetName;
    return TableRow(
      decoration: BoxDecoration(color: isHorary ? Colors.blue.shade50 : Colors.orange.shade50),
      children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12), child: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14))),
        Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12), child: Text(tName, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isHorary ? Colors.blue.shade900 : Colors.blue))),
      ]
    );
  }

  @override
  Widget build(BuildContext context) {
    Color themeColor = isHorary ? Colors.blueAccent : Colors.deepOrange;

    return ListView(
      padding: const EdgeInsets.all(12.0),
      children: [
        Center(
          child: Text('ஸ்ரீவள்ளி ஜோதிடம்', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: themeColor, letterSpacing: 1.0)),
        ),
        const SizedBox(height: 15),

        // பிரசன்னமாக இருந்தால் பிரசன்ன எண் மற்றும் கேள்வியைக் காட்டுகிறோம்
        if (isHorary) ...[
          Card(
            color: Colors.blue.shade50,
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: const BorderSide(color: Colors.blueAccent, width: 1)),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('பிரசன்ன எண் : ${userData.horaryNumber}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent)),
                  const SizedBox(height: 5),
                  Text('கேள்வி : ${(userData.horaryQuestion ?? '').isEmpty ? "-" : userData.horaryQuestion}', style: const TextStyle(fontSize: 15, color: Colors.black87, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],

        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: ListTile(
            leading: Icon(Icons.person, color: themeColor, size: 36),
            title: Text(userData.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            subtitle: Text('Date: ${userData.dob} | Time: ${userData.time}\nPlace: ${userData.place}', style: const TextStyle(fontSize: 14)),
          ),
        ),
        const SizedBox(height: 25),
        Text('ஆளும் கிரகங்கள் (Ruling Planets)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: themeColor)),
        const SizedBox(height: 12),
        
        Table(
          border: TableBorder.all(color: isHorary ? Colors.blue.shade300 : Colors.orange.shade300, width: 1.0),
          columnWidths: const { 0: FlexColumnWidth(2), 1: FlexColumnWidth(1) },
          children: [
            _buildRpRow('லக்னாதிபதி', rp['Lagna Lord']!),
            _buildRpRow('லக்ன நட். அதிபதி', rp['Lagna Star Lord']!),
            _buildRpRow('ராசி அதிபதி', rp['Moon Sign Lord']!),
            _buildRpRow('ராசி நட். அதிபதி', rp['Moon Star Lord']!),
            _buildRpRow('தினாதிபதி', rp['Day Lord']!),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------
// Tab 3: அசல் கிரகங்களின் அட்டவணை (Planets Table)
// ---------------------------------------------------------
class _PlanetsTab extends StatelessWidget {
  final List<KpPlanet> planets;
  const _PlanetsTab({required this.planets});

  String _shortDegree(double degree) {
    int d = degree.floor();
    int m = ((degree - d) * 60).floor();
    return "$d° $m'"; 
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 15, 
          dataRowMinHeight: 40,
          dataRowMaxHeight: 45,
          horizontalMargin: 10,
          border: TableBorder.all(color: Colors.grey.shade400, width: 1),
          headingRowColor: const WidgetStatePropertyAll(Color(0xFFFFE0B2)),
          headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
          dataTextStyle: const TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.w500),
          columns: const [
            DataColumn(label: Text('கிர')),
            DataColumn(label: Text('பாக')),
            DataColumn(label: Text('ரா.அ')),
            DataColumn(label: Text('ந.அ')),
            DataColumn(label: Text('உ.அ')),
            DataColumn(label: Text('உ.உ')),
            DataColumn(label: Text('உ.உ.உ')),
            DataColumn(label: Text('பாவ')),
          ],
          rows: planets.map((p) => DataRow(cells: [
            DataCell(Text(KpMathUtils.tLord[p.name] ?? p.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue))),
            DataCell(Text(_shortDegree(p.degree))), 
            DataCell(Text(KpMathUtils.tLord[p.signLord] ?? p.signLord)),
            DataCell(Text(KpMathUtils.tLord[p.starLord] ?? p.starLord)),
            DataCell(Text(KpMathUtils.tLord[p.subLord] ?? p.subLord)),
            DataCell(Text(KpMathUtils.tLord[p.subSubLord] ?? p.subSubLord)),
            DataCell(Text(KpMathUtils.tLord[p.subSubSubLord] ?? p.subSubSubLord)),
            DataCell(Text(p.occupantHouse.toString())),
          ])).toList(),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// Tab 4: அசல் பாவ முனைகள் அட்டவணை (Cusps Table)
// ---------------------------------------------------------
class _CuspsTab extends StatelessWidget {
  final List<KpCusp> cusps;
  const _CuspsTab({required this.cusps});

  String _shortDegree(double degree) {
    int d = degree.floor();
    int m = ((degree - d) * 60).floor();
    return "$d° $m'"; 
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columnSpacing: 15,
          dataRowMinHeight: 40,
          dataRowMaxHeight: 45,
          horizontalMargin: 10,
          border: TableBorder.all(color: Colors.grey.shade400, width: 1),
          headingRowColor: const WidgetStatePropertyAll(Color(0xFFFFE0B2)),
          headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.black87),
          dataTextStyle: const TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.w500),
          columns: const [
            DataColumn(label: Text('பாவ')),
            DataColumn(label: Text('பாக')),
            DataColumn(label: Text('ரா.அ')),
            DataColumn(label: Text('ந.அ')),
            DataColumn(label: Text('உ.அ')),
            DataColumn(label: Text('உ.உ')),
            DataColumn(label: Text('உ.உ.உ')),
          ],
          rows: cusps.map((c) => DataRow(cells: [
            DataCell(Text(c.cuspNumber.toString(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue))),
            DataCell(Text(_shortDegree(c.degree))),
            DataCell(Text(KpMathUtils.tLord[c.signLord] ?? c.signLord)),
            DataCell(Text(KpMathUtils.tLord[c.starLord] ?? c.starLord)),
            DataCell(Text(KpMathUtils.tLord[c.subLord] ?? c.subLord)),
            DataCell(Text(KpMathUtils.tLord[c.subSubLord] ?? c.subSubLord)),
            DataCell(Text(KpMathUtils.tLord[c.subSubSubLord] ?? c.subSubSubLord)),
          ])).toList(),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// Tab 5: தொடர்புகள் (Significators A, B, C, D)
// ---------------------------------------------------------
class _SignificatorsTab extends StatelessWidget {
  final List<KpPlanet> planets;
  final List<KpCusp> cusps;

  const _SignificatorsTab({required this.planets, required this.cusps});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12.0),
      children: [
        const Text('கிரக தொடர்புகள்', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topCenter,
          child: DataTable(
            columnSpacing: 15, 
            horizontalMargin: 10,
            dataRowMinHeight: 40,
            dataRowMaxHeight: 50,
            border: TableBorder.all(color: Colors.grey.shade500, width: 1.5), 
            headingRowColor: const WidgetStatePropertyAll(Color(0xFFFFE0B2)),
            headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            dataTextStyle: const TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.w600),
            columns: const [
              DataColumn(label: Text('கிரகம்')),
              DataColumn(label: Text('A(மிகவலு)', style: TextStyle(color: Colors.green))),
              DataColumn(label: Text('B(வலு)', style: TextStyle(color: Colors.blue))),
              DataColumn(label: Text('C(சுமார்)')),
              DataColumn(label: Text('D(குறைவு)')),
            ],
            rows: planets.where((p) => p.name != 'Mandi').map((p) {
              var sig = KpSignificatorsLogic.getSignificatorsForPlanet(p, planets, cusps);
              return DataRow(cells: [
                DataCell(Text(KpMathUtils.tLord[p.name] ?? p.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue))),
                DataCell(Text(sig.typeA.join(', '), style: const TextStyle(fontWeight: FontWeight.bold))),
                DataCell(Text(sig.typeB.join(', '), style: const TextStyle(fontWeight: FontWeight.bold))),
                DataCell(Text(sig.typeC.join(', '))),
                DataCell(Text(sig.typeD.join(', '))),
              ]);
            }).toList(),
          ),
        ),
        
        const SizedBox(height: 25),
        const Divider(color: Colors.deepOrange, thickness: 1.5),
        const SizedBox(height: 15),

        const Text('பாவத் தொடர்புகள்', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.deepOrange)),
        const SizedBox(height: 10),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.topCenter,
          child: DataTable(
            columnSpacing: 15, 
            horizontalMargin: 10,
            dataRowMinHeight: 40,
            dataRowMaxHeight: 50,
            border: TableBorder.all(color: Colors.grey.shade500, width: 1.5), 
            headingRowColor: const WidgetStatePropertyAll(Color(0xFFFFE0B2)),
            headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            dataTextStyle: const TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.w600),
            columns: const [
              DataColumn(label: Text('பாவம்')),
              DataColumn(label: Text('A(மிகவலு)', style: TextStyle(color: Colors.green))),
              DataColumn(label: Text('B(வலு)', style: TextStyle(color: Colors.blue))),
              DataColumn(label: Text('C(சுமார்)')),
              DataColumn(label: Text('D(குறைவு)')),
            ],
            rows: List.generate(12, (index) {
              int house = index + 1;
              var hSig = KpSignificatorsLogic.getPlanetsForHouse(house, planets, cusps);
              
              String aNames = hSig['A']!.map((n) => KpMathUtils.tLord[n] ?? n).join(', ');
              String bNames = hSig['B']!.map((n) => KpMathUtils.tLord[n] ?? n).join(', ');
              String cNames = hSig['C']!.map((n) => KpMathUtils.tLord[n] ?? n).join(', ');
              String dNames = hSig['D']!.map((n) => KpMathUtils.tLord[n] ?? n).join(', ');

              return DataRow(cells: [
                DataCell(Text(house.toString(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue))),
                DataCell(Text(aNames, style: const TextStyle(fontWeight: FontWeight.bold))),
                DataCell(Text(bNames, style: const TextStyle(fontWeight: FontWeight.bold))),
                DataCell(Text(cNames)),
                DataCell(Text(dNames)),
              ]);
            }),
          ),
        ),
        const SizedBox(height: 30),
      ],
    );
  }
}

// ---------------------------------------------------------
// Tab 6: தசா-புக்தி-அந்தரம் (DBA Timeline)
// ---------------------------------------------------------
class _DbaTab extends StatelessWidget {
  final List<KpDasa> dbaTimeline;
  final String dobStr;

  const _DbaTab({required this.dbaTimeline, required this.dobStr});

  String formatDate(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final ampm = date.hour < 12 ? 'am' : 'pm';
    final min = date.minute.toString().padLeft(2, '0');
    final sec = date.second.toString().padLeft(2, '0');
    
    return "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')} ($hour:$min:$sec $ampm)";
  }

  @override
  Widget build(BuildContext context) {
    var parts = dobStr.split('-');
    DateTime birthDate = DateTime(int.parse(parts[2]), int.parse(parts[1]), int.parse(parts[0]));

    List<Widget> dasaWidgets = [];

    for (int dIndex = 0; dIndex < dbaTimeline.length; dIndex++) {
      var dasa = dbaTimeline[dIndex];
      if (dasa.endDate.isBefore(birthDate)) continue;

      String dLordTamil = KpMathUtils.tLord[dasa.lord] ?? dasa.lord;
      bool isCurrentDasa = birthDate.isBefore(dasa.endDate) && DateTime.now().isBefore(dasa.endDate) && DateTime.now().isAfter(dasa.startDate);

      List<Widget> bhuktiWidgets = [];
      for (int bIndex = 0; bIndex < dasa.bhuktis.length; bIndex++) {
        var bhukti = dasa.bhuktis[bIndex];
        if (bhukti.endDate.isBefore(birthDate)) continue;
        
        DateTime bStart = bIndex == 0 ? dasa.startDate : dasa.bhuktis[bIndex - 1].endDate;
        String bLordTamil = KpMathUtils.tLord[bhukti.lord] ?? bhukti.lord;
        
        List<Widget> antaraWidgets = [];
        for (int aIndex = 0; aIndex < bhukti.antaras.length; aIndex++) {
          var antara = bhukti.antaras[aIndex];
          if (antara.endDate.isBefore(birthDate)) continue;
          
          DateTime aStart = aIndex == 0 ? bStart : bhukti.antaras[aIndex - 1].endDate;
          String aLordTamil = KpMathUtils.tLord[antara.lord] ?? antara.lord;
          
          antaraWidgets.add(
            ListTile(
              contentPadding: const EdgeInsets.only(left: 40, right: 10),
              title: Text('• $aLordTamil அந்தரம்', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.black)), 
              subtitle: Text('${formatDate(aStart)} முதல்\n${formatDate(antara.endDate)} வரை', style: const TextStyle(fontSize: 13, color: Colors.black, fontWeight: FontWeight.bold)), 
            )
          );
        }
        
        bhuktiWidgets.add(
          ExpansionTile(
            title: Text('↳ $bLordTamil புக்தி', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.indigo)), 
            subtitle: Text('${formatDate(bStart)} முதல்\n${formatDate(bhukti.endDate)} வரை', style: const TextStyle(fontSize: 13, color: Colors.black, fontWeight: FontWeight.bold)), 
            children: antaraWidgets,
          )
        );
      }

      dasaWidgets.add(
        Card(
          elevation: 2,
          margin: const EdgeInsets.symmetric(vertical: 6),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: isCurrentDasa ? Colors.deepOrange : Colors.transparent, width: 2)),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              title: Text('$dLordTamil திசை', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: isCurrentDasa ? Colors.deepOrange : Colors.black)),
              subtitle: Text('${formatDate(dasa.startDate)} முதல்\n${formatDate(dasa.endDate)} வரை', style: const TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.bold)),
              children: bhuktiWidgets,
            ),
          ),
        )
      );
    }

    return ListView(
      padding: const EdgeInsets.all(10.0),
      children: dasaWidgets,
    );
  }
}