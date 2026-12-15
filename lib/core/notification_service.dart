import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_client.dart';
import 'auth_service.dart';
import 'glass_ui.dart';

class NotificationService {
  static const MethodChannel _channel = MethodChannel('com.astroziva.app/notifications');
  static const _storage = FlutterSecureStorage();
  static const _lastIdKey = 'az_last_notif_id';

  static final ValueNotifier<List<Map<String, dynamic>>> items = ValueNotifier([]);
  static final ValueNotifier<int> unreadCount = ValueNotifier(0);

  static Timer? _timer;
  static bool _started = false;
  static int _lastSeenId = 0;

  static Future<void> initAndRegister({required String platform}) async {
    await startMonitoring();
  }

  static Future<void> startMonitoring() async {
    if (_started) return;
    _started = true;

    try {
      final saved = await _storage.read(key: _lastIdKey);
      _lastSeenId = int.tryParse(saved ?? '0') ?? 0;
    } catch (_) {}

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        await _channel.invokeMethod('requestPermission');
      } catch (_) {}
    }

    await checkNow(notifyNew: true);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 45), (_) {
      checkNow(notifyNew: true);
    });
  }

  static Future<void> checkNow({bool notifyNew = true}) async {
    try {
      final phone = AuthService.currentUser.value?.phone ?? '';
      final res = await ApiClient().client.get(
        '/mobile_app.php',
        queryParameters: {
          'action': 'notifications',
          'after_id': 0,
          if (phone.isNotEmpty) 'phone': phone,
        },
      );
      if (res.data is! Map<String, dynamic> || res.data['success'] != true) return;

      final rawList = (res.data['notifications'] as List?) ?? [];
      final list = rawList.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      items.value = list;

      if (list.isEmpty) {
        unreadCount.value = 0;
        return;
      }

      final newestId = (list.first['id'] as num?)?.toInt() ?? 0;
      if (_lastSeenId == 0) {
        // First launch: mark existing notifications as baseline without spamming old alerts
        _lastSeenId = newestId;
        await _saveLastSeen(newestId);
        unreadCount.value = 0;
        return;
      }

      final unseen = list.where((n) => ((n['id'] as num?)?.toInt() ?? 0) > _lastSeenId).toList();
      unreadCount.value = unseen.length;

      if (notifyNew && unseen.isNotEmpty && !kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        for (final n in unseen.reversed) {
          final id = (n['id'] as num?)?.toInt() ?? 1;
          final title = (n['title'] ?? 'AstroZiva').toString();
          final body = (n['body'] ?? '').toString();
          try {
            await _channel.invokeMethod('showLocalNotification', {
              'id': id,
              'title': title,
              'body': body,
            });
          } catch (_) {}
        }
        _lastSeenId = newestId;
        await _saveLastSeen(newestId);
      }
    } catch (_) {}
  }

  static Future<void> _saveLastSeen(int id) async {
    try {
      await _storage.write(key: _lastIdKey, value: id.toString());
    } catch (_) {}
  }

  static Future<void> markAllRead() async {
    if (items.value.isNotEmpty) {
      final newestId = (items.value.first['id'] as num?)?.toInt() ?? _lastSeenId;
      _lastSeenId = newestId;
      await _saveLastSeen(newestId);
    }
    unreadCount.value = 0;
  }

  static Future<void> openNotificationsSheet(BuildContext context) async {
    await checkNow(notifyNew: false);
    if (!context.mounted) return;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.62,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, scrollCtrl) => Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: Colors.black12, borderRadius: BorderRadius.circular(999)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 14, 10),
              child: Row(
                children: [
                  const Icon(Icons.notifications_active_rounded, color: AzColors.saffron),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text('Notifications', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AzColors.textPrimary)),
                  ),
                  TextButton(
                    onPressed: () async {
                      await markAllRead();
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    child: const Text('Mark Read', style: TextStyle(color: AzColors.saffron, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ValueListenableBuilder<List<Map<String, dynamic>>>(
                valueListenable: items,
                builder: (_, list, __) {
                  if (list.isEmpty) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'No notifications yet.\nYou will receive Puja, Kundli & offer alerts here.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AzColors.textSecondary, fontSize: 13.5),
                        ),
                      ),
                    );
                  }
                  return ListView.separated(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.all(14),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final n = list[i];
                      return Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFAF5),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFFED7AA)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              (n['title'] ?? 'AstroZiva').toString(),
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AzColors.textPrimary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              (n['body'] ?? '').toString(),
                              style: const TextStyle(fontSize: 12.5, color: AzColors.textSecondary, height: 1.4),
                            ),
                            if ((n['created_at'] ?? '').toString().isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                n['created_at'].toString(),
                                style: const TextStyle(fontSize: 10.5, color: AzColors.textMuted),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    await markAllRead();
  }
}
