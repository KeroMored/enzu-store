import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() {
  runApp(const SimpleEcommerceApp());
}

class SimpleEcommerceApp extends StatelessWidget {
  const SimpleEcommerceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ENZU STORE',
      theme: ThemeData(
        primarySwatch: Colors.grey,
        fontFamily: 'Tajawal',
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Initialize Firebase
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      
      // Wait a moment for everything to be ready
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Navigate to main app
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const MainAppLoader(),
          ),
        );
      }
    } catch (e) {
      debugPrint('Initialization error: $e');
      // Still navigate even if error
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const MainAppLoader(),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo
            Image.asset(
              'assets/images/Logo.png',
              height: 150,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  height: 150,
                  width: 150,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.store,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                );
              },
            ),
            const SizedBox(height: 40),
            // Ink Drop Loading
            LoadingAnimationWidget.inkDrop(
              color: Colors.black,
              size: 60,
            ),
          ],
        ),
      ),
    );
  }
}

class MainAppLoader extends StatefulWidget {
  const MainAppLoader({super.key});

  @override
  State<MainAppLoader> createState() => _MainAppLoaderState();
}

class _MainAppLoaderState extends State<MainAppLoader> {
  @override
  void initState() {
    super.initState();
    _loadMainApp();
  }

  Future<void> _loadMainApp() async {
    // Dynamically import the full app
    final app = await _loadFullApp();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => app),
      );
    }
  }

  Future<Widget> _loadFullApp() async {
    // Import the real app here
    await Future.delayed(const Duration(milliseconds: 100));
    
    // For now, return a placeholder
    // You'll replace this with your actual EcommerceApp
    return Scaffold(
      appBar: AppBar(
        title: const Text('ENZU STORE'),
      ),
      body: const Center(
        child: Text('Main App Loading...'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: LoadingAnimationWidget.inkDrop(
          color: Colors.black,
          size: 60,
        ),
      ),
    );
  }
}
