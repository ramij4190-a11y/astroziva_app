import 'package:flutter/foundation.dart';

/// Privacy-safe first-party analytics helper (no third-party AD_ID SDK tracking).
class AnalyticsService {
  static Future<void> logAppOpen() async {
    debugPrint('AstroZiva Analytics: app_open');
  }

  static Future<void> logViewContent({required String contentType, required String contentId}) async {
    debugPrint('AstroZiva Analytics: view_content $contentType/$contentId');
  }

  static Future<void> logInitiateCheckout({required double amount, String currency = 'INR'}) async {
    debugPrint('AstroZiva Analytics: initiate_checkout $currency $amount');
  }

  static Future<void> logPurchase({required double amount, String currency = 'INR', Map<String, dynamic>? params}) async {
    debugPrint('AstroZiva Analytics: purchase $currency $amount');
  }
}
