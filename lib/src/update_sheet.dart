import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'manual_localization.dart';
import 'update_config.dart';
import 'update_handler.dart';

const _appStoreBlue = Color(0xFF00A1FE);
const _playStoreGreen = Color(0xFF007559);

class UpdateSheet extends StatefulWidget {
  final Locale appLocale;
  final String? contactUsUrl;

  /// What the check found. Null shows the original forced sheet.
  final UpdateInfo? info;

  /// Whether the app opted in with an [UpdateConfig]. Without it the sheet
  /// keeps its original wording.
  final bool hasConfig;

  final VoidCallback? onUpdate;

  const UpdateSheet({
    super.key,
    required this.appLocale,
    this.contactUsUrl,
    this.info,
    this.hasConfig = false,
    this.onUpdate,
  });

  @override
  State<UpdateSheet> createState() => _UpdateSheetState();
}

class _UpdateSheetState extends State<UpdateSheet> {
  late Map<String, String> localizedText;

  bool get _isOptional => widget.info?.type == UpdateType.optional;

  @override
  void initState() {
    localizedText = getLocalizedText(widget.appLocale.languageCode);
    super.initState();
  }

  Future<void> _launchStore() async {
    widget.onUpdate?.call();
    try {
      String? url = widget.info?.storeUrl;
      if (url == null || url.isEmpty) {
        if (Platform.isAndroid) {
          final packageInfo = await PackageInfo.fromPlatform();
          url = playStoreUrl(packageInfo.packageName);
        } else {
          url = (await getStoreInfo()).storeUrl;
        }
      }
      if (url == null) {
        debugPrint('Could not resolve the store link.');
        return;
      }
      final launched =
          await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
      if (!launched) debugPrint('Could not open the store link.');
    } catch (e) {
      debugPrint('Could not open the store link: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isIOS = Platform.isIOS;
    final brand = isIOS ? _appStoreBlue : _playStoreGreen;
    // The store colour is dark: lighten it for text on a dark surface.
    final accent = theme.brightness == Brightness.dark
        ? Color.lerp(brand, colors.onSurface, 0.45)!
        : brand;
    final info = widget.info;
    final notes = info?.releaseNotes?.trim();
    final isRtl = widget.appLocale.languageCode == 'ar';

    final String title;
    final String message;
    if (!widget.hasConfig) {
      title = localizedText['title']!;
      message = localizedText['message']!;
    } else if (_isOptional) {
      title = localizedText['optionalTitle']!;
      message = localizedText['optionalMessage']!;
    } else {
      title = localizedText['title']!;
      message = localizedText['forcedMessage']!;
    }

    return PopScope(
      canPop: _isOptional,
      child: Directionality(
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: Container(
          width: MediaQuery.of(context).size.width,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: _isOptional
                        ? colors.onSurface.withValues(alpha: 0.2)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Image.asset(
                  isIOS
                      ? 'packages/force_update_splash/assets/images/app_store.png'
                      : 'packages/force_update_splash/assets/images/play_store.png',
                  width: 56,
                ),
                const SizedBox(height: 16),
                if (widget.hasConfig && info != null) ...[
                  _Badge(
                    label: localizedText[
                        _isOptional ? 'optionalBadge' : 'forcedBadge']!,
                    icon: _isOptional
                        ? Icons.schedule_rounded
                        : Icons.priority_high_rounded,
                    color: _isOptional ? accent : colors.error,
                  ),
                  const SizedBox(height: 12),
                ],
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: accent,
                  ),
                ),
                if (info?.latestVersion != null) ...[
                  const SizedBox(height: 8),
                  _VersionRow(
                    current: info!.currentVersion,
                    latest: info.latestVersion!,
                    accent: accent,
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (notes != null && notes.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _WhatsNew(
                    title: localizedText['whatsNew']!,
                    notes: notes,
                    accent: accent,
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.system_update_rounded),
                    style: FilledButton.styleFrom(
                      backgroundColor: brand,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _launchStore,
                    label: Text(
                      localizedText['updateNow']!,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                if (_isOptional) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: colors.onSurfaceVariant,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      // Closing the sheet in any way (this button, a drag or
                      // a tap outside) counts as "Later".
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: Text(localizedText['later']!),
                    ),
                  ),
                ],
                if (widget.contactUsUrl != null) ...[
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        localizedText['runningAnIssue']!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 5),
                      InkWell(
                        onTap: () => launchUrl(Uri.parse(widget.contactUsUrl!)),
                        child: Text(
                          localizedText['contactUs']!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.icon, required this.color});

  final String label;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _VersionRow extends StatelessWidget {
  const _VersionRow({
    required this.current,
    required this.latest,
    required this.accent,
  });

  final String current;
  final String latest;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    // Version numbers always read left to right, also in RTL layouts.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            current,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: muted,
              decoration: TextDecoration.lineThrough,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.arrow_forward_rounded, size: 16, color: muted),
          ),
          Text(
            latest,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: accent,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _WhatsNew extends StatelessWidget {
  const _WhatsNew({
    required this.title,
    required this.notes,
    required this.accent,
  });

  final String title;
  final String notes;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.onSurface.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.outline.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome_rounded, size: 18, color: accent),
              const SizedBox(width: 8),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.25,
            ),
            child: SingleChildScrollView(
              child: Text(
                notes,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
