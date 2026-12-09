import 'api_client.dart';

class AstroZivaSyncData {
  final List<Map<String, dynamic>> astrologers;
  final List<Map<String, dynamic>> mandirs;
  final List<Map<String, dynamic>> blogs;
  final List<Map<String, dynamic>> mallProducts;
  final List<Map<String, dynamic>> questionPackages;
  final List<Map<String, dynamic>> faqs;

  const AstroZivaSyncData({
    this.astrologers = const [],
    this.mandirs = const [],
    this.blogs = const [],
    this.mallProducts = const [],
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
      mallProducts: listOf(json['mall_products']),
      questionPackages: listOf(json['question_packages']),
      faqs: listOf(json['faqs']),
    );
  }
}

class SyncRepository {
  static AstroZivaSyncData? _cached;

  static Future<AstroZivaSyncData> fetchHome({bool forceRefresh = false}) async {
    if (!forceRefresh && _cached != null) return _cached!;
    final res = await ApiClient().client.get('/mobile_sync.php', queryParameters: {'action': 'home'});
    final data = res.data is Map<String, dynamic> ? res.data as Map<String, dynamic> : <String, dynamic>{};
    _cached = AstroZivaSyncData.fromJson(data);
    return _cached!;
  }
}
