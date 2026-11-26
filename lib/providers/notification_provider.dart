import 'package:flutter/foundation.dart';
import '../services/notification_service.dart';

/// Thin provider around NotificationService so widgets can trigger/observe
/// notification permission state without importing Firebase Messaging
/// directly.
class NotificationProvider extends ChangeNotifier {
  final NotificationService _notificationService = NotificationService();

  String? _deviceToken;
  String? get deviceToken => _deviceToken;

  Future<void> initialize() async {
    await _notificationService.initialize();
    _deviceToken = await _notificationService.getDeviceToken();
    notifyListeners();

    _notificationService.onTokenRefresh.listen((token) {
      _deviceToken = token;
      notifyListeners();
    });
  }
}
