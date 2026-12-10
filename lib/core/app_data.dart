import 'api_client.dart';

class AstroZivaSyncData {
  final List<Map<String, dynamic>> astrologers;
  final List<Map<String, dynamic>> mandirs;
  final List<Map<String, dynamic>> blogs;
  final List<Map<String, dynamic>> questionPackages;
  final List<Map<String, dynamic>> faqs;

  const AstroZivaSyncData({
    this.astrologers = const [],
    this.mandirs = const [],
    this.blogs = const [],
    this.questionPackages = const [],
    this.faqs = const [],
  });

  factory AstroZivaSyncData.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> listOf(dynamic v) =>
        v is List ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : [];

    return AstroZivaSyncData(
      astrologers: listOf(json['astrologers']),
      mandirs: listOf(json['mandirs']),
      blogs: listOf(json['blogs']),
      questionPackages: listOf(json['question_packages']),
      faqs: listOf(json['faqs']),
    );
  }
}

class PujaSyncData {
  final List<Map<String, dynamic>> pujas;
  final List<Map<String, dynamic>> temples;
  final List<Map<String, dynamic>> chadhawas;
  final List<Map<String, dynamic>> faqs;

  const PujaSyncData({
    this.pujas = const [],
    this.temples = const [],
    this.chadhawas = const [],
    this.faqs = const [],
  });

  factory PujaSyncData.fromJson(Map<String, dynamic> json) {
    List<Map<String, dynamic>> listOf(dynamic v) =>
        v is List ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : [];

    return PujaSyncData(
      pujas: listOf(json['pujas']),
      temples: listOf(json['temples']),
      chadhawas: listOf(json['chadhawas']),
      faqs: listOf(json['faqs']),
    );
  }
}

class SyncRepository {
  static AstroZivaSyncData? _cached;
  static PujaSyncData? _cachedPuja;
  static Future<AstroZivaSyncData> Function()? testLoader;
  static Future<PujaSyncData> Function()? testPujaLoader;

  static Future<AstroZivaSyncData> fetchHome({bool forceRefresh = false}) async {
    if (testLoader != null) return testLoader!();
    if (!forceRefresh && _cached != null) return _cached!;
    final res = await ApiClient().client.get('/mobile_sync.php', queryParameters: {'action': 'home'});
    final data = res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : <String, dynamic>{};
    _cached = AstroZivaSyncData.fromJson(data);
    return _cached!;
  }

  static Future<PujaSyncData> fetchPujaHome({bool forceRefresh = false}) async {
    if (testPujaLoader != null) return testPujaLoader!();
    if (!forceRefresh && _cachedPuja != null) return _cachedPuja!;
    final res = await ApiClient().client.get('/mobile_sync.php', queryParameters: {'action': 'puja_home'});
    final data = res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : <String, dynamic>{};
    _cachedPuja = PujaSyncData.fromJson(data);
    return _cachedPuja!;
  }

  static Future<Map<String, dynamic>> fetchPujaDetail(int id) async {
    final res = await ApiClient().client.get('/mobile_sync.php', queryParameters: {'action': 'puja_detail', 'id': id});
    return res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : <String, dynamic>{};
  }

  static Future<List<Map<String, dynamic>>> fetchPujaChadhawas(int pujaId) async {
    final res = await ApiClient().client.get('/mobile_sync.php', queryParameters: {'action': 'puja_chadhawas', 'puja_id': pujaId});
    final data = res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : <String, dynamic>{};
    return (data['chadhawas'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? [];
  }

  static Future<Map<String, dynamic>> fetchAstrologerDetail(int id) async {
    final res = await ApiClient().client.get('/mobile_sync.php', queryParameters: {'action': 'astrologer_detail', 'id': id});
    return res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : <String, dynamic>{};
  }

  static Future<Map<String, dynamic>> fetchMandirDetail(int id) async {
    final res = await ApiClient().client.get('/mobile_sync.php', queryParameters: {'action': 'mandir_detail', 'id': id});
    return res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : <String, dynamic>{};
  }

  static Future<Map<String, dynamic>> fetchBlogDetail(int id) async {
    final res = await ApiClient().client.get('/mobile_sync.php', queryParameters: {'action': 'blog_detail', 'id': id});
    return res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : <String, dynamic>{};
  }
}
