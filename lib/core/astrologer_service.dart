import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'api_client.dart';

class AstrologerService {
  static const _tokenKey = 'az_astro_token';
  static final ValueNotifier<Map<String, dynamic>?> currentAstro = ValueNotifier(null);
  static String? _token;
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiClient.baseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 15),
    headers: {'Accept': 'application/json'},
  ));

  static Future<String?> getToken() async {
    if (_token != null && _token!.isNotEmpty) return _token;
    try {
      _token = await ApiClient.storage.read(key: _tokenKey);
    } catch (_) {}
    return _token;
  }

  static Future<Options> _authOptions() async {
    final t = await getToken();
    return Options(
      headers: t != null && t.isNotEmpty
          ? {
              'Authorization': 'Bearer $t',
              'X-Auth-Token': t,
            }
          : {},
    );
  }

  static Future<Map<String, dynamic>> login(String username, String password) async {
    final res = await _dio.post(
      '/astrologer_mobile.php',
      queryParameters: {'action': 'login'},
      data: {'username': username.trim(), 'password': password},
    );
    final data = res.data as Map<String, dynamic>;
    final token = (data['token'] ?? '').toString();
    if (token.isNotEmpty) {
      _token = token;
      try {
        await ApiClient.storage.write(key: _tokenKey, value: token);
      } catch (_) {}
    }
    final astro = data['astrologer'] as Map<String, dynamic>?;
    currentAstro.value = astro;
    return data;
  }

  static Future<void> logout() async {
    _token = null;
    currentAstro.value = null;
    try {
      await ApiClient.storage.delete(key: _tokenKey);
    } catch (_) {}
  }

  static Future<Map<String, dynamic>> fetchDashboard({String? onlineDate}) async {
    try {
      final params = <String, dynamic>{'action': 'dashboard'};
      if (onlineDate != null && onlineDate.isNotEmpty) {
        params['online_date'] = onlineDate;
      }
      final res = await _dio.get(
        '/astrologer_mobile.php',
        queryParameters: params,
        options: await _authOptions(),
      );
      final data = res.data as Map<String, dynamic>;
      if (data['astrologer'] is Map<String, dynamic>) {
        currentAstro.value = data['astrologer'] as Map<String, dynamic>;
      }
      return data;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await logout();
      }
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> fetchOnlineTime(String date) async {
    final res = await _dio.get(
      '/astrologer_mobile.php',
      queryParameters: {'action': 'online_time', 'date': date},
      options: await _authOptions(),
    );
    return res.data as Map<String, dynamic>;
  }

  static Future<bool> toggleOnline(bool isOnline) async {
    final res = await _dio.post(
      '/astrologer_mobile.php',
      queryParameters: {'action': 'toggle_online'},
      data: {'is_online': isOnline},
      options: await _authOptions(),
    );
    return (res.data as Map<String, dynamic>)['is_online'] == true;
  }

  static Future<Map<String, dynamic>> updateConsultation({
    required String orderId,
    required String status,
    required String notes,
  }) async {
    final res = await _dio.post(
      '/astrologer_mobile.php',
      queryParameters: {'action': 'update_consultation'},
      data: {
        'order_id': orderId,
        'consultation_status': status,
        'astrologer_notes': notes,
      },
      options: await _authOptions(),
    );
    return res.data as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> answerQuestion({
    required int questionId,
    required String answerText,
  }) async {
    final res = await _dio.post(
      '/astrologer_mobile.php',
      queryParameters: {'action': 'answer_question'},
      data: {'question_id': questionId, 'answer_text': answerText},
      options: await _authOptions(),
    );
    return res.data as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> fetchChatMessages(int sessionId) async {
    final res = await _dio.get(
      '/astrologer_mobile.php',
      queryParameters: {'action': 'chat_messages', 'session_id': sessionId},
      options: await _authOptions(),
    );
    return res.data as Map<String, dynamic>;
  }

  static Future<void> sendChatMessage(int sessionId, String message) async {
    await _dio.post(
      '/astrologer_mobile.php',
      queryParameters: {'action': 'chat_send'},
      data: {'session_id': sessionId, 'message': message},
      options: await _authOptions(),
    );
  }

  static Future<void> updateChatStatus(int sessionId, String status) async {
    await _dio.post(
      '/astrologer_mobile.php',
      queryParameters: {'action': 'chat_status'},
      data: {'session_id': sessionId, 'status': status},
      options: await _authOptions(),
    );
  }

  static Future<void> sendChatMedia(int sessionId, String filePath) async {
    final form = FormData.fromMap({
      'session_id': sessionId,
      'media': await MultipartFile.fromFile(filePath),
    });
    await _dio.post(
      '/astrologer_mobile.php',
      queryParameters: {'action': 'chat_send_media'},
      data: form,
      options: await _authOptions(),
    );
  }

  static Future<Map<String, dynamic>> requestPayout({
    required double amount,
    required String panNumber,
    String upiId = '',
    String bankName = '',
    String accountNumber = '',
    String ifscCode = '',
    String accountHolderName = '',
  }) async {
    final res = await _dio.post(
      '/astrologer_mobile.php',
      queryParameters: {'action': 'request_payout'},
      data: {
        'amount': amount,
        'pan_number': panNumber,
        'upi_id': upiId,
        'bank_name': bankName,
        'account_number': accountNumber,
        'ifsc_code': ifscCode,
        'account_holder_name': accountHolderName,
      },
      options: await _authOptions(),
    );
    return res.data as Map<String, dynamic>;
  }

  static Future<void> saveSlots(String slots) async {
    await _dio.post(
      '/astrologer_mobile.php',
      queryParameters: {'action': 'save_slots'},
      data: {'available_slots': slots},
      options: await _authOptions(),
    );
  }

  static Future<Map<String, dynamic>> fetchClientHistory({int? sessionId, String? orderId}) async {
    final res = await _dio.get(
      '/astrologer_mobile.php',
      queryParameters: {
        'action': 'client_history',
        if (sessionId != null) 'session_id': sessionId,
        if (orderId != null && orderId.isNotEmpty) 'order_id': orderId,
      },
      options: await _authOptions(),
    );
    return res.data as Map<String, dynamic>;
  }

  static Future<String> buildKundliUrl({
    String? orderId,
    int? questionId,
    int? sessionId,
    String? customName,
    String? customDob,
    String? customTob,
    String? customPob,
  }) async {
    final token = await getToken() ?? '';
    final qp = <String, String>{
      'action': 'kundli_page',
      'token': token,
      if (orderId != null && orderId.isNotEmpty) 'order_id': orderId,
      if (questionId != null && questionId > 0) 'question_id': '$questionId',
      if (sessionId != null && sessionId > 0) 'session_id': '$sessionId',
      if (customDob != null && customDob.isNotEmpty) ...{
        'custom': '1',
        'name': customName ?? 'Client',
        'dob': customDob,
        'tob': customTob ?? '12:00 PM',
        'pob': customPob ?? 'New Delhi',
      },
    };
    return Uri.parse('${ApiClient.baseUrl}/astrologer_mobile.php').replace(queryParameters: qp).toString();
  }
}
