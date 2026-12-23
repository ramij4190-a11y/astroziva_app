import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'api_client.dart';
import 'glass_ui.dart';

class AppUpdater {
  static const MethodChannel _channel = MethodChannel('com.astroziva.app/updater');
  static bool _checkedOnLaunch = false;

  static Future<void> checkForUpdate(BuildContext context, {bool manual = false}) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      if (manual && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('In-app APK updates run on Android devices.')),
        );
      }
      return;
    }
    if (!manual && _checkedOnLaunch) return;
    _checkedOnLaunch = true;

    try {
      final infoRaw = await _channel.invokeMethod<Map>('getAppInfo');
      final currentBuild = (infoRaw?['buildNumber'] as num?)?.toInt() ?? 1;
      final currentVersion = (infoRaw?['version'] ?? '1.0.0').toString();
      final res = await ApiClient().client.get('/mobile_app.php', queryParameters: {'action': 'app_update'});
      if (res.data is! Map<String, dynamic> || res.data['success'] != true) return;
      final d = res.data as Map<String, dynamic>;
      final latestBuild = (d['latest_build'] as num?)?.toInt() ?? currentBuild;
      final latestVersion = (d['latest_version'] ?? '1.0.1').toString();
      final apkUrl = (d['apk_url'] ?? '').toString();
      final notes = (d['release_notes'] ?? 'New improvements and bug fixes.').toString();
      final force = d['force_update'] == true;

      final parsedApk = Uri.tryParse(apkUrl);
      final host = (parsedApk?.host ?? '').toLowerCase();
      final trustedHost = host == 'github.com' ||
          host.endsWith('.githubusercontent.com') ||
          host == 'astroziva.com' ||
          host.endsWith('.astroziva.com');

      if (latestBuild > currentBuild && parsedApk != null && parsedApk.scheme.toLowerCase() == 'https' && trustedHost) {
        if (!context.mounted) return;
        await _showUpdateDialog(
          context,
          currentVersion: currentVersion,
          currentBuild: currentBuild,
          version: latestVersion,
          latestBuild: latestBuild,
          notes: notes,
          apkUrl: apkUrl,
          force: force,
        );
      } else if (manual && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('You are on the latest version (v${infoRaw?['version'] ?? latestVersion}).')),
        );
      }
    } catch (_) {
      if (manual && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not check updates. Please try again.')),
        );
      }
    }
  }

  static Future<void> _showUpdateDialog(
    BuildContext context, {
    required String currentVersion,
    required int currentBuild,
    required String version,
    required int latestBuild,
    required String notes,
    required String apkUrl,
    required bool force,
  }) async {
    bool downloading = false;
    double progress = 0;
    String status = '';
    String? downloadedPath;

    await showDialog(
      context: context,
      barrierDismissible: !force,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) {
          Future<void> triggerInstall(String path) async {
            final res = await _channel.invokeMethod<String>('installApk', {'path': path});
            if (res == 'PERMISSION_REQUIRED') {
              setD(() {
                downloading = false;
                status = 'Allow "Install unknown apps" for AstroZiva, then tap Install Now.';
              });
            } else if (ctx.mounted) {
              Navigator.of(ctx).pop();
            }
          }

          Future<void> startUpdate() async {
            if (downloadedPath != null) {
              await triggerInstall(downloadedPath!);
              return;
            }
            setD(() {
              downloading = true;
              progress = 0;
              status = 'Downloading AstroZiva v$version...';
            });
            try {
              final cacheDir = await _channel.invokeMethod<String>('getCacheDir');
              final savePath = '$cacheDir/astroziva_update_b$latestBuild.apk';
              final oldFile = File(savePath);
              if (oldFile.existsSync()) {
                oldFile.deleteSync();
              }
              final dlUrl = apkUrl.contains('?') ? '$apkUrl&v=$latestBuild' : '$apkUrl?v=$latestBuild';
              await Dio().download(
                dlUrl,
                savePath,
                options: Options(headers: {'Cache-Control': 'no-cache'}),
                onReceiveProgress: (recv, total) {
                  if (total > 0 && ctx.mounted) {
                    setD(() {
                      progress = recv / total;
                      status = 'Downloading ${(progress * 100).toStringAsFixed(0)}%';
                    });
                  }
                },
              );
              downloadedPath = savePath;
              setD(() {
                status = 'Opening Android installer...';
                progress = 1.0;
              });
              await triggerInstall(savePath);
            } catch (_) {
              if (ctx.mounted) {
                setD(() {
                  downloading = false;
                  status = 'Download failed. Check internet and try again.';
                });
              }
            }
          }

          return PopScope(
            canPop: !force && !downloading,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              title: Row(
                children: [
                  const Icon(Icons.system_update_rounded, color: AzColors.saffron),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('Update Ready (v$version)', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Installed: v$currentVersion (Build $currentBuild)  →  New: v$version (Build $latestBuild)',
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: AzColors.saffron),
                  ),
                  const SizedBox(height: 8),
                  Text(notes, style: const TextStyle(fontSize: 13, color: AzColors.textSecondary, height: 1.45)),
                  const SizedBox(height: 8),
                  const Text(
                    'Tip: If Android says "package conflicts", uninstall the old preview APK once and install again — future updates will install smoothly.',
                    style: TextStyle(fontSize: 11, color: AzColors.textMuted, height: 1.35),
                  ),
                  if (downloading || status.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    if (downloading)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress > 0 ? progress : null,
                          minHeight: 8,
                          color: AzColors.saffron,
                          backgroundColor: const Color(0xFFFFF7ED),
                        ),
                      ),
                    const SizedBox(height: 8),
                    Text(status, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AzColors.saffron)),
                  ],
                ],
              ),
              actions: [
                if (!force && !downloading)
                  TextButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    child: const Text('Later', style: TextStyle(color: AzColors.textSecondary)),
                  ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AzColors.saffron,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: downloading ? null : startUpdate,
                  child: Text(downloadedPath != null ? 'Install Now' : 'Update Now'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
