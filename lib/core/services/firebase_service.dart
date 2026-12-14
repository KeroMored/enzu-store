import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:logger/logger.dart';
import '../../firebase_options.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;
  FirebaseStorage? _storage;
  Logger? _logger;

  bool _initialized = false;

  FirebaseAuth get auth {
    if (_auth == null) {
      _auth = FirebaseAuth.instance;
    }
    return _auth!;
  }
  
  FirebaseFirestore get firestore {
    if (_firestore == null) {
      _firestore = FirebaseFirestore.instance;
    }
    return _firestore!;
  }
  
  FirebaseStorage get storage {
    if (_storage == null) {
      _storage = FirebaseStorage.instance;
    }
    return _storage!;
  }
  
  Logger get logger {
    if (_logger == null) {
      _logger = Logger(
        printer: PrettyPrinter(
          methodCount: 0,
          errorMethodCount: 5,
          lineLength: 50,
          colors: true,
          printEmojis: true,
        ),
      );
    }
    return _logger!;
  }

  bool get isInitialized => _initialized;

  Future<void> initialize() async {
    if (_initialized) return;

    try {
      // Initialize Firebase with platform-specific options
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      logger.i('Firebase initialized successfully');

      // Configure Firestore settings - disable persistence for web to avoid multi-tab issues
      firestore.settings = const Settings(
        persistenceEnabled: false, // Disabled for web compatibility
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );

      _initialized = true;
      logger.i('Firebase services ready');
    } catch (e, stackTrace) {
      logger.e(
        'Failed to initialize Firebase',
        error: e,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<void> ensureInitialized() async {
    if (!_initialized) {
      await initialize();
    }
  }
}
