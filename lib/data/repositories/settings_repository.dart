import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/services/firebase_service.dart';
import '../models/app_settings_model.dart';

class SettingsRepository {
  final FirebaseService _firebaseService;
  static const String _settingsId = 'app_settings';

  SettingsRepository(this._firebaseService);

  CollectionReference get _collection =>
      _firebaseService.firestore.collection('settings');

  // Get app settings
  Future<AppSettingsModel> getSettings() async {
    try {
      final doc = await _collection.doc(_settingsId).get();
      
      if (!doc.exists) {
        // Create default settings if not exists
        final defaultSettings = AppSettingsModel(
          id: _settingsId,
          shippingFee: 50.0,
          updatedAt: DateTime.now(),
        );
        await _collection.doc(_settingsId).set(defaultSettings.toFirestore());
        return defaultSettings;
      }
      
      return AppSettingsModel.fromFirestore(doc);
    } catch (e) {
      _firebaseService.logger.e('Failed to get settings', error: e);
      rethrow;
    }
  }

  // Get settings as stream
  Stream<AppSettingsModel> getSettingsStream() {
    return _collection.doc(_settingsId).snapshots().map((doc) {
      if (!doc.exists) {
        return AppSettingsModel(
          id: _settingsId,
          shippingFee: 50.0,
          updatedAt: DateTime.now(),
        );
      }
      return AppSettingsModel.fromFirestore(doc);
    });
  }

  // Update shipping fee
  Future<void> updateShippingFee(double shippingFee) async {
    try {
      await _collection.doc(_settingsId).set({
        'shippingFee': shippingFee,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      }, SetOptions(merge: true));
      
      _firebaseService.logger.i('Shipping fee updated: $shippingFee');
    } catch (e) {
      _firebaseService.logger.e('Failed to update shipping fee', error: e);
      rethrow;
    }
  }

  // Update settings
  Future<void> updateSettings(AppSettingsModel settings) async {
    try {
      await _collection.doc(_settingsId).set(
        settings.toFirestore(),
        SetOptions(merge: true),
      );
      _firebaseService.logger.i('Settings updated');
    } catch (e) {
      _firebaseService.logger.e('Failed to update settings', error: e);
      rethrow;
    }
  }
}
