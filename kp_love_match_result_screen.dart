// kp_love_match_result_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'kp_state_manager.dart';
import 'kp_love_match_engine.dart';

class KpLoveMatchResultScreen extends ConsumerStatefulWidget {
  const KpLoveMatchResultScreen({super.key});

  @override
  ConsumerState<KpLoveMatchResultScreen> createState() => _KpLoveMatchResultScreenState();
}

class _KpLoveMatchResultScreenState extends ConsumerState<KpLoveMatchResultScreen> {
  Future<KpLoveMatchResult>? _matchFuture;

  @override
  void initState() {
    super.initState();
    final matchData = ref.read(kpLoveMatchProvider);
    if (matchData != null) {
      _matchFuture = KpLoveMatchEngine.calculateMatch(matchData.personA, matchData.personB);
    }
  }

  @override
  Widget build(BuildContext context) {
    final matchData = ref.watch(kpLoveMatchProvider);

    if (matchData == null || _matchFuture == null) {
      return const Scaffold(body: Center(child: Text('தரவுகள் கிடைக்கவில்லை!')));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('KP காதல் பொருத்தம்', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.pinkAccent,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<KpLoveMatchResult>(
        future: _matchFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: Colors.pinkAccent),
                  const SizedBox(height: 20),
                  Text('KP Sub-Lord பொருத்தங்களை\nகணிக்கிறது...', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.pink.shade700, fontWeight: FontWeight.bold)),
                ],
              ),
            );
          }
          if (snapshot.hasError) {
            return Center(child: Text('எரர்: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
          }
          if (!snapshot.hasData) return const SizedBox();

          final result = snapshot.data!;
          return _buildResultsDashboard(context, matchData, result);
        },
      ),
    );
  }

  Widget _buildResultsDashboard(BuildContext context, KpLoveMatchData data, KpLoveMatchResult result) {
    Color getScoreColor(int score) {
      if (score >= 80) return Colors.green.shade600;
      if (score >= 55) return Colors.orange.shade600;
      return Colors.red.shade600;
    }

    Color scoreColor = getScoreColor(result.totalScore);

    return Container(
      color: Colors.pink.shade50.withOpacity(0.3),
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // பெயர்கள் நீளமாக இருந்தால் Overflow ஆகாமல் தடுக்க Flexible சேர்க்கப்பட்டுள்ளது
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(child: Text(data.personA.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueAccent), overflow: TextOverflow.ellipsis)),
              const Padding(padding: EdgeInsets.symmetric(horizontal: 10), child: Icon(Icons.favorite, color: Colors.pinkAccent, size: 30)),
              Flexible(child: Text(data.personB.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blueAccent), overflow: TextOverflow.ellipsis)),
            ],
          ),
          const SizedBox(height: 30),

          Center(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: result.totalScore.toDouble()),
              duration: const Duration(seconds: 2),
              builder: (context, value, child) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 160, height: 160,
                      child: CircularProgressIndicator(
                        value: value / 100,
                        strokeWidth: 14,
                        backgroundColor: Colors.grey.shade300,
                        valueColor: AlwaysStoppedAnimation<Color>(getScoreColor(value.toInt())),
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${value.toInt()}%', style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: getScoreColor(value.toInt()))),
                        const Text('பொருத்தம்', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black54)),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 20),

          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(color: scoreColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20), border: Border.all(color: scoreColor)),
              child: Text(result.scoreInterpretation, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: scoreColor)),
            ),
          ),
          const SizedBox(height: 30),
          const Divider(thickness: 1.5),
          const SizedBox(height: 10),

          const Text('3-அடுக்கு பகுப்பாய்வு (Tri-Layer Analysis)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.pinkAccent)),
          const SizedBox(height: 15),

          _buildLayerCard('Layer 1: ஈர்ப்பு (Attraction)', '${result.attractionScore} / 30', result.attractionDetails, Icons.visibility),
          _buildLayerCard('Layer 2: உறுதிப்பாடு (Commitment)', '${result.commitmentScore} / 40', result.commitmentDetails, Icons.handshake),
          _buildLayerCard('Layer 3: நீடிப்பு (Longevity)', '${result.longevityScore} / 30', result.longevityDetails, Icons.all_inclusive),

          const SizedBox(height: 15),
          const Divider(thickness: 1.5),
          const SizedBox(height: 15),

          _buildInfoCard('திருமண காலம் (Timing Window)', result.timingWindows, Icons.calendar_month, Colors.green),

          const SizedBox(height: 15),

          _buildInfoCard('சவால்கள் & தடைகள் (Obstacles)', result.obstacleWarnings, Icons.warning_amber_rounded, Colors.red),

          const SizedBox(height: 25),

          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
                color: Colors.amber.shade50,
                border: Border.all(color: Colors.amber.shade300, width: 1.5),
                borderRadius: BorderRadius.circular(10)
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.info_outline, color: Colors.amber.shade800, size: 24),
                    const SizedBox(width: 8),
                    // இங்கும் பாதுகாப்பிற்காக Flexible சேர்க்கப்பட்டுள்ளது
                    Flexible(child: Text('முக்கிய குறிப்பு', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.amber.shade800))),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'இந்த மதிப்பெண்கள் KP ஜோதிட விதிகளின் அடிப்படையிலான சாத்தியக்கூறுகள் மட்டுமே. எந்தவொரு கிரக அமைப்பைக் காட்டிலும், இருவரின் அன்பும் விட்டுக்கொடுத்தலுமே ஒரு திருமணத்தை முழுமையாக வெற்றியடையச் செய்யும்.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, height: 1.5, color: Colors.black87, fontStyle: FontStyle.italic, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildLayerCard(String title, String score, List<String> details, IconData icon) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.shade300)),
      child: ExpansionTile(
        leading: Icon(icon, color: Colors.pinkAccent),
        // title பெரியதாக இருந்தால் உடையாமல் இருக்க Expanded சேர்க்கப்பட்டுள்ளது
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        trailing: Text(score, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: Colors.blueAccent)),
        children: details.map((detail) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('• ', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black54)),
              Expanded(child: Text(detail, style: const TextStyle(fontSize: 14, height: 1.4, fontWeight: FontWeight.w600, color: Colors.black87))),
            ],
          ),
        )).toList(),
      ),
    );
  }

  Widget _buildInfoCard(String title, List<String> points, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: color.withOpacity(0.05), border: Border.all(color: color.withOpacity(0.5)), borderRadius: BorderRadius.circular(10)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 28),
              const SizedBox(width: 10),
              // இங்குதான் Overflow எரர் வந்தது! அதைத் தடுக்க Expanded சேர்க்கப்பட்டுள்ளது.
              Expanded(child: Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color))),
            ],
          ),
          const SizedBox(height: 12),
          ...points.map((pt) => Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Text(pt, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, height: 1.4, color: Colors.black87)),
          )),
        ],
      ),
    );
  }
}