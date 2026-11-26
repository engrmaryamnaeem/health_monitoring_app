import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Wraps Firebase Cloud Messaging for:
/// - permission requests (required on iOS and Android 13+)
/// - obtaining/refreshing the device token (a real deployment would save
///   this token against the user's Firestore profile so a backend function
///   could target it for abnormal-reading / emergency alerts)
/// - foreground message handling
///
/// This app does not include a server-side sender (that would require a
/// Cloud Function or backend, which is out of scope for the client app).
/// The structure here is what a Cloud Function would need to call into.
class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('FCM foreground message: ${message.notification?.title}');
    });
  }

  Future<String?> getDeviceToken() async {
    try {
      return await _messaging.getToken();
    } catch (e) {
      debugPrint('Could not get FCM token: $e');
      return null;
    }
  }

  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;
}
