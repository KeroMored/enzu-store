import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import '../core/services/firebase_service.dart';
import '../features/home/presentation/pages/simple_home_page.dart';

class EcommerceApp extends StatelessWidget {
  final FirebaseService firebaseService;

  const EcommerceApp({super.key, required this.firebaseService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ENZU STORE',
      
      // Simple theme
      theme: ThemeData(
        primaryColor: Colors.black,
        fontFamily: 'Tajawal',
        useMaterial3: true,
      ),
      
      // Arabic localization
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar', ''),
        Locale('en', ''),
      ],
      locale: const Locale('ar', ''),
      
      // Simple home page
      home: const SplashToHome(),
    );
  }
}

class SplashToHome extends StatefulWidget {
  const SplashToHome({super.key});

  @override
  State<SplashToHome> createState() => _SplashToHomeState();
}

class _SplashToHomeState extends State<SplashToHome> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    
    // Show splash for 2 seconds then show home
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _showSplash = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash) {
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
    
    // Show home page
    return const SimpleHomePage();
  }
}
