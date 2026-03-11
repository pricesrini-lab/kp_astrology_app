import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sweph/sweph.dart';
import 'kp_home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // App writable directory
  final dir = await getApplicationSupportDirectory();

  // Sweph ephemeris path set
  Sweph.setEphePath('${dir.path}/ephe_files');

  runApp(const ProviderScope(child: KpAstrologyApp()));
}

class KpAstrologyApp extends StatelessWidget {
  const KpAstrologyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'KP Astrology',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        useMaterial3: true,
      ),
      home: const KpHomeScreen(),
    );
  }
}