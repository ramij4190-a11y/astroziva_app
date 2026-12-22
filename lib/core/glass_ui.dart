import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'notification_service.dart';

Future<void> launchTrustedUrl(BuildContext context, String rawUrl) async {
  final uri = Uri.tryParse(rawUrl);
  if (uri == null || uri.scheme.toLowerCase() != 'https') {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Only verified HTTPS links are permitted.')),
      );
    }
    return;
  }
  final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!launched && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open browser. Please visit astroziva.com.')),
    );
  }
}

class AzColors {
  static const Color bgCanvas = Color(0xFFFFFAF5);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color surfaceWarm = Color(0xFFFFF7ED);
  static const Color peachWash = Color(0xFFFFEDD5);
  static const Color saffron = Color(0xFFEA580C);
  static const Color saffronDeep = Color(0xFFC2410C);
  static const Color royalPlum = Color(0xFF7C2D12);
  static const Color gold = Color(0xFFF59E0B);
  static const Color amberGold = Color(0xFFF9AE10);
  static const Color emerald = Color(0xFF16A34A);
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF334155);
  static const Color textMuted = Color(0xFF64748B);
  static const Color borderLight = Color(0xFFF6EEE0);
  static const Color borderAccent = Color(0xFFFED7AA);
  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF28183A), Color(0xFF28183A)],
  );
  static const LinearGradient brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFEA5A0B), Color(0xFFF9AE10)],
  );
}

enum AppWorld { astrology, puja }

PreferredSizeWidget buildAzHeader({
  String? subtitle,
  bool showBack = false,
  List<Widget>? actions,
  AppWorld? activeWorld,
  ValueChanged<AppWorld>? onSwitchWorld,
}) {
  final hasSwitcher = activeWorld != null && onSwitchWorld != null;
  return AppBar(
    automaticallyImplyLeading: showBack,
    iconTheme: const IconThemeData(color: Colors.white),
    elevation: 0,
    toolbarHeight: 54,
    flexibleSpace: Container(decoration: const BoxDecoration(gradient: AzColors.headerGradient)),
    title: Row(
      children: [
        Image.asset('assets/images/logobanner.png', height: 28, fit: BoxFit.contain),
        if (subtitle != null) ...[
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ],
    ),
    actions: [
      if (!showBack) const _NotificationBellButton(),
      if (actions != null) ...actions,
    ],
    bottom: hasSwitcher
        ? PreferredSize(
            preferredSize: const Size.fromHeight(46),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Container(
                height: 36,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
                ),
                child: Row(
                  children: [
                    _WorldSegment(
                      label: '✨ Astrology',
                      active: activeWorld == AppWorld.astrology,
                      onTap: () => onSwitchWorld(AppWorld.astrology),
                    ),
                    _WorldSegment(
                      label: '🪔 Puja',
                      active: activeWorld == AppWorld.puja,
                      onTap: () => onSwitchWorld(AppWorld.puja),
                    ),
                  ],
                ),
              ),
            ),
          )
        : null,
  );
}

class _NotificationBellButton extends StatelessWidget {
  const _NotificationBellButton();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: NotificationService.unreadCount,
      builder: (_, count, __) {
        return IconButton(
          tooltip: 'Notifications',
          onPressed: () => NotificationService.openNotificationsSheet(context),
          icon: Stack(
            clipBehavior: Clip.none,
            children: [
              const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 23),
              if (count > 0)
                Positioned(
                  right: -3,
                  top: -3,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: Colors.white, width: 1.2),
                    ),
                    child: Text(
                      count > 9 ? '9+' : '$count',
                      style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _WorldSegment extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _WorldSegment({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: active ? Colors.white : Colors.transparent,
            boxShadow: active
                ? [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 8, offset: const Offset(0, 2))]
                : null,
          ),
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: active ? AzColors.saffronDeep : Colors.white.withValues(alpha: 0.90),
            ),
          ),
        ),
      ),
    );
  }
}

String formatExp(dynamic raw) {
  final s = (raw ?? '5+').toString().trim();
  if (s.toLowerCase().contains('year') || s.toLowerCase().contains('yr')) {
    return s.replaceAll(RegExp(r'Years?', caseSensitive: false), 'yrs');
  }
  return '$s yrs';
}

/// Extracts consultation time slots from an astrologer payload.
List<String> parseAstrologerSlots(Map<String, dynamic> astrologer) {
  final raw = astrologer['slots'];
  if (raw is List && raw.isNotEmpty) {
    return raw.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
  }
  final str = (astrologer['available_slots'] ?? '11 AM, 12 PM, 1 PM, 2 PM, 3 PM, 4 PM, 5 PM').toString();
  return str.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
}

/// Returns true if [slot] (e.g. "11 AM", "6PM", "10:30 AM") is already in the past for [dayOffset] (0 = Today).
bool isConsultationSlotPast(String slot, int dayOffset, {DateTime? now}) {
  if (dayOffset > 0) return false;
  if (dayOffset < 0) return true;

  final match = RegExp(r'^\s*(\d{1,2})(?::(\d{2}))?\s*(AM|PM)?\s*$', caseSensitive: false).firstMatch(slot);
  if (match == null) return false;

  var hour = int.tryParse(match.group(1) ?? '');
  final minute = int.tryParse(match.group(2) ?? '0') ?? 0;
  final meridiem = match.group(3)?.toUpperCase();
  if (hour == null) return false;

  if (meridiem == 'AM') {
    if (hour == 12) hour = 0;
  } else if (meridiem == 'PM') {
    if (hour < 12) hour += 12;
  }
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return false;

  final current = now ?? DateTime.now();
  final slotTime = DateTime(current.year, current.month, current.day, hour, minute);
  return !slotTime.isAfter(current);
}

InputDecoration azInputDecoration(String label, {String? hint, String? prefixText, IconData? icon}) {
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixText: prefixText,
    prefixIcon: icon != null ? Icon(icon, color: AzColors.saffron, size: 19) : null,
    filled: true,
    fillColor: AzColors.bgCanvas,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AzColors.borderLight)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AzColors.borderLight)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AzColors.saffron, width: 1.5)),
  );
}

class LightAmbientBackground extends StatelessWidget {
  final Widget child;
  const LightAmbientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFFFFF), Color(0xFFFFFAF5)],
        ),
      ),
      child: child,
    );
  }
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final Color? tint;
  final Color? borderColor;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = 18,
    this.tint,
    this.borderColor,
    this.onTap,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      width: width,
      height: height,
      padding: padding ?? const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: tint ?? Colors.white,
        border: Border.all(
          color: borderColor ?? AzColors.borderLight,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AzColors.saffron.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(borderRadius),
        onTap: onTap,
        child: box,
      ),
    );
  }
}

class SaffronGlowButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final EdgeInsetsGeometry? padding;
  final double fontSize;

  const SaffronGlowButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.padding,
    this.fontSize = 13.5,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        gradient: AzColors.brandGradient,
        boxShadow: [
          BoxShadow(
            color: AzColors.saffron.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: onTap,
          child: Padding(
            padding: padding ?? const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Colors.white, size: fontSize + 3),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: fontSize,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({super.key, required this.title, this.subtitle, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AzColors.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 1),
                  Text(subtitle!, style: const TextStyle(fontSize: 11.5, color: AzColors.textSecondary)),
                ],
              ],
            ),
          ),
          if (actionLabel != null && onAction != null)
            GestureDetector(
              onTap: onTapOrNull(onAction),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFFED7AA)),
                ),
                child: Text(
                  '$actionLabel ›',
                  style: const TextStyle(color: AzColors.saffron, fontWeight: FontWeight.w700, fontSize: 11.5),
                ),
              ),
            ),
        ],
      ),
    );
  }

  VoidCallback? onTapOrNull(VoidCallback? fn) => fn;
}

/// Renders long-form article text (blogs, mandirs) with normalized whitespace,
/// eliminating extra blank-line gaps and styling short standalone subheadings.
class ArticleBody extends StatelessWidget {
  final String rawContent;
  final String? title;

  const ArticleBody({super.key, required this.rawContent, this.title});

  static List<String> parseParagraphs(String raw, {String? title}) {
    final cleaned = raw
        .replaceAll('\u00A0', ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&rsquo;', '’')
        .replaceAll('&lsquo;', '‘')
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</(?:p|div|li|h[1-6]|blockquote)>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'</?(?:p|div|span|strong|b|em|i|u|h[1-6]|ul|ol|li|blockquote)\b[^>]*>', caseSensitive: false), '')
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');

    final lines = cleaned
        .split('\n')
        .map((line) => line.replaceAll(RegExp(r'[ \t]{2,}'), ' ').trim())
        .where((line) => line.isNotEmpty)
        .toList();

    if (lines.isNotEmpty && title != null && title.trim().isNotEmpty) {
      if (lines.first.toLowerCase() == title.trim().toLowerCase()) {
        lines.removeAt(0);
      }
    }
    return lines;
  }

  static int estimateReadMinutes(String raw) {
    final words = parseParagraphs(raw).join(' ').split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    if (words == 0) return 1;
    return (words / 180).ceil().clamp(1, 30);
  }

  static bool _isSubheading(String text) {
    if (text.length < 4 || text.length > 75) return false;
    final words = text.split(' ').where((w) => w.isNotEmpty).length;
    if (words < 2 || words > 11) return false;
    const trailingPunctuation = ['.', '!', '?', ',', ';', ':', '"', '”', "'", '’', ')', '—', '-'];
    return !trailingPunctuation.any(text.endsWith);
  }

  @override
  Widget build(BuildContext context) {
    final paragraphs = parseParagraphs(rawContent, title: title);
    if (paragraphs.isEmpty) return const SizedBox.shrink();

    return SelectionArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(paragraphs.length, (i) {
          final p = paragraphs[i];
          final isLast = i == paragraphs.length - 1;
          final heading = _isSubheading(p);

          return Padding(
            padding: EdgeInsets.only(
              top: heading && i > 0 ? 8 : 0,
              bottom: isLast ? 0 : (heading ? 6 : 12),
            ),
            child: Text(
              p,
              style: heading
                  ? const TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      height: 1.35,
                      color: AzColors.textPrimary,
                    )
                  : const TextStyle(
                      fontSize: 14.5,
                      height: 1.62,
                      color: AzColors.textSecondary,
                    ),
            ),
          );
        }),
      ),
    );
  }
}
