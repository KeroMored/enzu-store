import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'dart:html' as html;

/// Service to generate and store unique device identifier
class DeviceService {
  static const String _deviceIdKey = 'enzu_device_id';

  /// Get or generate device ID
  Future<String> getDeviceId() async {
    try {
      // Try to get from SharedPreferences first
      final prefs = await SharedPreferences.getInstance();
      String? deviceId = prefs.getString(_deviceIdKey);

      if (deviceId != null && deviceId.isNotEmpty) {
        return deviceId;
      }

      // Try to get from localStorage
      deviceId = html.window.localStorage[_deviceIdKey];

      if (deviceId != null && deviceId.isNotEmpty) {
        // Save to SharedPreferences for consistency
        await prefs.setString(_deviceIdKey, deviceId);
        return deviceId;
      }

      // Generate new device ID based on browser fingerprint
      deviceId = await _generateDeviceId();

      // Save to both storage mechanisms
      await prefs.setString(_deviceIdKey, deviceId);
      html.window.localStorage[_deviceIdKey] = deviceId;

      return deviceId;
    } catch (e) {
      print('❌ Error getting device ID: $e');
      // Fallback: generate UUID
      return const Uuid().v4();
    }
  }

  /// Generate device ID using browser fingerprint
  Future<String> _generateDeviceId() async {
    try {
      // Collect browser information
      final userAgent = html.window.navigator.userAgent;
      final language = html.window.navigator.language;
      final platform = html.window.navigator.platform;
      final screenResolution =
          '${html.window.screen?.width}x${html.window.screen?.height}';
      final timezone = DateTime.now().timeZoneOffset.inHours;

      // Combine all information
      final fingerprint =
          '$userAgent|$language|$platform|$screenResolution|$timezone';

      // Hash the fingerprint
      final bytes = utf8.encode(fingerprint);
      final hash = sha256.convert(bytes);

      return hash.toString();
    } catch (e) {
      print('❌ Error generating fingerprint: $e');
      // Fallback: generate UUID
      return const Uuid().v4();
    }
  }

  /// Clear device ID (for testing)
  Future<void> clearDeviceId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_deviceIdKey);
      html.window.localStorage.remove(_deviceIdKey);
    } catch (e) {
      print('❌ Error clearing device ID: $e');
    }
  }
}
