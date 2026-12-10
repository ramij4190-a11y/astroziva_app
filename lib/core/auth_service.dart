import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'api_client.dart';

class AzUser {
  final int id;
  final String name;
  final String phone;
  final String email;
  final String dob;
  final String tob;
  final String pob;
  final double walletBalance;

  const AzUser({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    this.dob = '',
    this.tob = '',
    this.pob = '',
    this.walletBalance = 0.0,
  });

  factory AzUser.fromJson(Map<String, dynamic> j) => AzUser(
        id: (j['id'] as num?)?.toInt() ?? 0,
        name: (j['name'] ?? 'Devotee').toString(),
        phone: (j['phone'] ?? '').toString(),
        email: (j['email'] ?? '').toString(),
        dob: (j['dob'] ?? '').toString(),
        tob: (j['tob'] ?? '').toString(),
        pob: (j['pob'] ?? '').toString(),
        walletBalance: (j['wallet_balance'] as num?)?.toDouble() ?? 0.0,
      );
}

class AppConfig {
  final int price15;
  final int price45;
  final int askQuestionPrice;
  final int minRecharge;

  const AppConfig({
    this.price15 = 101,
    this.price45 = 251,
    this.askQuestionPrice = 99,
    this.minRecharge = 50,
  });

  factory AppConfig.fromJson(Map<String, dynamic> j) => AppConfig(
        price15: (j['price_15'] as num?)?.toInt() ?? 101,
        price45: (j['price_45'] as num?)?.toInt() ?? 251,
        askQuestionPrice: (j['ask_question_price'] as num?)?.toInt() ?? 99,
        minRecharge: (j['min_recharge'] as num?)?.toInt() ?? 50,
      );
}

class AuthService {
  static final ValueNotifier<AzUser?> currentUser = ValueNotifier<AzUser?>(null);
  static AppConfig config = const AppConfig();
  static List<Map<String, dynamic>> transactions = [];
  static List<Map<String, dynamic>> bookings = [];
  static List<Map<String, dynamic>> questionOrders = [];
  static List<Map<String, dynamic>> pujaBookings = [];
  static List<Map<String, dynamic>> chadhawaOrders = [];

  static Future<void> init() async {
    ApiClient.onUnauthorized = () {
      currentUser.value = null;
      transactions = [];
      bookings = [];
      questionOrders = [];
      pujaBookings = [];
      chadhawaOrders = [];
    };
    try {
      final cfgRes = await ApiClient().client.get('/mobile_app.php', queryParameters: {'action': 'config'});
      if (cfgRes.data is Map<String, dynamic> && cfgRes.data['success'] == true) {
        config = AppConfig.fromJson(cfgRes.data as Map<String, dynamic>);
      }
    } catch (_) {}

    final token = await ApiClient.storage.read(key: 'jwt_token');
    if (token != null && token.isNotEmpty) {
      await refreshProfile();
    }
  }

  static Future<Map<String, dynamic>> checkPhone(String phone) async {
    final res = await ApiClient().client.post(
      '/mobile_app.php',
      queryParameters: {'action': 'check_phone'},
      data: {'phone': phone},
    );
    return res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : {};
  }

  static Future<AzUser> authMobile({
    required String phone,
    required String pin,
    String name = '',
    String email = '',
  }) async {
    try {
      final res = await ApiClient().client.post(
        '/mobile_app.php',
        queryParameters: {'action': 'auth_mobile'},
        data: {'phone': phone, 'pin': pin, 'name': name, 'email': email},
      );
      final data = res.data as Map<String, dynamic>;
      if (data['success'] != true || (data['token'] ?? '').toString().isEmpty) {
        throw Exception(data['error'] ?? 'Login failed');
      }
      await ApiClient.storage.write(key: 'jwt_token', value: data['token'].toString());
      final user = AzUser.fromJson(Map<String, dynamic>.from(data['user'] as Map));
      await ApiClient.storage.write(key: 'user_phone', value: user.phone);
      currentUser.value = user;
      await refreshProfile();
      return user;
    } catch (e) {
      throw Exception(ApiClient.formatError(e));
    }
  }

  static Future<AzUser> authWithFirebaseOtp({
    required String firebaseIdToken,
    required String phone,
    String name = '',
    String email = '',
  }) async {
    try {
      final res = await ApiClient().client.post(
        '/mobile_app.php',
        queryParameters: {'action': 'auth_firebase_otp'},
        data: {
          'firebase_id_token': firebaseIdToken,
          'phone': phone,
          'name': name,
          'email': email,
        },
      );
      final data = res.data as Map<String, dynamic>;
      if (data['success'] != true || (data['token'] ?? '').toString().isEmpty) {
        throw Exception(data['error'] ?? 'OTP verification failed');
      }
      await ApiClient.storage.write(key: 'jwt_token', value: data['token'].toString());
      final user = AzUser.fromJson(Map<String, dynamic>.from(data['user'] as Map));
      await ApiClient.storage.write(key: 'user_phone', value: user.phone);
      currentUser.value = user;
      await refreshProfile();
      return user;
    } catch (e) {
      throw Exception(ApiClient.formatError(e));
    }
  }

  static Future<void> refreshProfile() async {
    try {
      final res = await ApiClient().client.get('/mobile_app.php', queryParameters: {'action': 'profile'});
      if (res.data is Map<String, dynamic> && res.data['success'] == true) {
        final d = res.data as Map<String, dynamic>;
        currentUser.value = AzUser.fromJson(Map<String, dynamic>.from(d['user'] as Map));
        transactions = _listOf(d['transactions']);
        bookings = _listOf(d['bookings']);
        questionOrders = _listOf(d['question_orders']);
        pujaBookings = _listOf(d['puja_bookings']);
        chadhawaOrders = _listOf(d['chadhawa_orders']);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        currentUser.value = null;
        transactions = [];
        bookings = [];
        questionOrders = [];
        pujaBookings = [];
        chadhawaOrders = [];
      }
    } catch (_) {}
  }

  static Future<void> updateProfile({
    required String name,
    required String email,
    required String dob,
    required String tob,
    required String pob,
  }) async {
    final res = await ApiClient().client.post(
      '/mobile_app.php',
      queryParameters: {'action': 'update_profile'},
      data: {'name': name, 'email': email, 'dob': dob, 'tob': tob, 'pob': pob},
    );
    if (res.data is Map<String, dynamic> && res.data['success'] == true) {
      currentUser.value = AzUser.fromJson(Map<String, dynamic>.from(res.data['user'] as Map));
    }
  }

  static Future<void> logout() async {
    await ApiClient.storage.deleteAll();
    currentUser.value = null;
    transactions = [];
    bookings = [];
    questionOrders = [];
    pujaBookings = [];
    chadhawaOrders = [];
  }

  static void setUser(Map<String, dynamic> rawUser) {
    currentUser.value = AzUser.fromJson(rawUser);
  }

  static List<Map<String, dynamic>> _listOf(dynamic v) =>
      v is List ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : [];
}
