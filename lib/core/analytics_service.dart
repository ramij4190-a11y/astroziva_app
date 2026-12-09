import 'package:facebook_app_events/facebook_app_events.dart';

class AnalyticsService {
  static final FacebookAppEvents _fbEvents = FacebookAppEvents();

  static Future<void> logAppOpen() async {
    await _fbEvents.logEvent(name: 'fb_mobile_activate_app');
  }

  static Future<void> logViewContent({required String contentType, required String contentId}) async {
    await _fbEvents.logViewContent(type: contentType, id: contentId);
  }

  static Future<void> logInitiateCheckout({required double amount, String currency = 'INR'}) async {
    await _fbEvents.logInitiatedCheckout(totalPrice: amount, currency: currency);
  }

  static Future<void> logPurchase({required double amount, String currency = 'INR', Map<String, dynamic>? params}) async {
    await _fbEvents.logPurchase(amount: amount, currency: currency, parameters: params);
  }
}
