import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'core/services/firebase_service.dart';
import 'app/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Use path-based URL strategy (removes the # from URLs)
  usePathUrlStrategy();

  // Initialize Firebase first
  final firebaseService = FirebaseService();
  await firebaseService.initialize();
  
  // Start app
  runApp(EcommerceApp(firebaseService: firebaseService));
}
