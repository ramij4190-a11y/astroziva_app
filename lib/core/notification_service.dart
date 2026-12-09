import 'package:firebase_messaging/firebase_messaging.dart';
import 'api_client.dart';

class NotificationService {
  static final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  static Future<void> initAndRegister({required String platform}) async {
    await _fcm.requestPermission(alert: true, badge: true, sound: true);
    final token = await _fcm.getToken();
    if (token != null && token.isNotEmpty) {
      try {
        await ApiClient().client.post('/v1/auth/register-device', data: {
          'fcm_token': token,
          'platform': platform,
        });
      } catch (_) {}
    }
  }
}
