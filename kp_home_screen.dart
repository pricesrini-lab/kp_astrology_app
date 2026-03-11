import 'package:flutter/material.dart';
import 'kp_input_screen.dart'; 
import 'kp_horary_input_screen.dart'; 
import 'kp_love_match_input_screen.dart'; // KP பொருத்தம் ஃபைல் இணைக்கப்பட்டுள்ளது

class KpHomeScreen extends StatelessWidget {
  const KpHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212), 
      appBar: AppBar(
        backgroundColor: Colors.deepOrange,
        title: const Text('ஸ்ரீ வள்ளி ஜோதிடம்', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const KpInputScreen()));
              },
              child: Container(
                height: 100,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E1E1E),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.deepOrange, width: 1.5),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.person, color: Colors.deepOrange, size: 40),
                    SizedBox(width: 15),
                    Text(
                      'KP ஜாதகம்',
                      style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, 
                  crossAxisSpacing: 15,
                  mainAxisSpacing: 15,
                  childAspectRatio: 1.2,
                ),
                itemCount: 6,
                itemBuilder: (context, index) {
                  
                  // --- Grid 1: KP பிரசன்னம் ---
                  if (index == 0) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const KpHoraryInputScreen()));
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E1E),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.blueAccent, width: 1.5),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.psychology, color: Colors.blueAccent, size: 40),
                            SizedBox(height: 10),
                            Text(
                              'KP பிரசன்னம்',
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // --- Grid 2: KP பொருத்தம் (Love Match) ---
                  if (index == 1) {
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const KpLoveMatchInputScreen()));
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E1E),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: Colors.pinkAccent, width: 1.5), // Pink நிற Border
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.favorite, color: Colors.pinkAccent, size: 40), // காதல்/பொருத்தம் குறிக்க இதய ஐகான்
                            SizedBox(height: 10),
                            Text(
                              'KP LOVE MATCHING',
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  // --- மற்ற காலியான Grid-கள் (Grid 3 முதல் 6 வரை) ---
                  return Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E1E1E),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.grey.shade800, width: 1),
                    ),
                    child: Center(
                      child: Text(
                        'Grid ${index + 1}',
                        style: const TextStyle(color: Colors.white70, fontSize: 18),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}