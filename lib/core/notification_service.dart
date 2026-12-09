import 'package:flutter/foundation.dart';

/// Notification readiness helper (Firebase google-services.json can be attached when push is enabled).
class NotificationService {
  static Future<void> initAndRegister({required String platform}) async {
    debugPrint('AstroZiva Notifications ready for $platform');
  }
}
