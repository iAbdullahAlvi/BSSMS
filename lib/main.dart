import 'dart:async';
import 'package:flutter/material.dart';
import 'data.dart';
import 'screens/auth.dart';
import 'widgets.dart';

Future<void> main() async {
  // Initialise Flutter before accessing local storage.
  WidgetsFlutterBinding.ensureInitialized();
  final data = await AppData.open();
  runApp(BssmsApp(data: data));
}

class BssmsApp extends StatelessWidget {
  final AppData data;
  const BssmsApp({super.key, required this.data});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'BSSMS',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: teal),
          scaffoldBackgroundColor: paper,
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFFF8FAFA),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: teal,
              foregroundColor: Colors.white,
              minimumSize: const Size(64, 48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
              foregroundColor: teal,
              minimumSize: const Size(64, 48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ),
        home: SplashScreen(data: data),
      );
}

class SplashScreen extends StatefulWidget {
  final AppData data;
  const SplashScreen({super.key, required this.data});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? timer;

  @override
  void initState() {
    super.initState();
    // Display the splash screen briefly, then open Login automatically.
    timer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (_) => LoginScreen(data: widget.data),
      ));
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: TechBackground(
          child: SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(26),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Brand(light: true),
                    const SizedBox(height: 32),
                    const SizedBox(width: 28, height: 28,
                      child: CircularProgressIndicator(color: orange, strokeWidth: 3)),
                    const SizedBox(height: 16),
                    Text('BSSMS  •  Academic prototype',
                        style: TextStyle(color: Colors.white.withAlpha(170))),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}
