import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import 'material_ui_check.dart';
import 'update_config.dart';
import 'update_handler.dart';
import 'update_sheet.dart';
import 'update_snooze.dart';

class ForceUpdateSplashScreen extends StatefulWidget {
  final Future? fetchData;
  final Widget splashScreen;
  final Widget? nextScreen;
  final String? contactUsUrl;
  final Locale appLocale;

  /// Opt-in settings for optional updates, a minimum supported version and
  /// "What's new" text. Leave it null to keep the original behaviour: every
  /// newer store version forces an update.
  final UpdateConfig? updateConfig;

  const ForceUpdateSplashScreen({
    super.key,
    required this.splashScreen,
    this.nextScreen,
    this.contactUsUrl,
    this.appLocale = const Locale('en'),
    this.fetchData,
    this.updateConfig,
  });

  @override
  State<ForceUpdateSplashScreen> createState() =>
      _ForceUpdateSplashScreenState();
}

class _ForceUpdateSplashScreenState extends State<ForceUpdateSplashScreen> {
  bool _loading = true;
  String? iosAppId;

  /// The root navigator, captured while this widget is mounted. The sheet is
  /// pushed on it, so the check still shows the sheet when the app has moved
  /// past the splash before the store answered.
  NavigatorState? _navigator;

  /// Whether the update check has started (it runs once).
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Fails loudly in apps whose MaterialApp still comes from flutter/material.
    ensureMaterialUi(context);
    _navigator = Navigator.maybeOf(context, rootNavigator: true);
    if (!_started) {
      _started = true;
      _initApp();
    }
  }

  void _finishLoading() {
    if (mounted) setState(() => _loading = false);
  }

  void _reportError(Object error, StackTrace stackTrace) {
    debugPrint("Error initializing app: $error");
    widget.updateConfig?.onError?.call(error, stackTrace);
  }

  Future<void> _initApp() async {
    try {
      if (widget.fetchData != null) await widget.fetchData!;
      final config = widget.updateConfig;
      final currentVersion = await _getCurrentVersion();

      StoreInfo store = const StoreInfo();
      try {
        store = await getStoreInfo();
      } catch (e, s) {
        // Without a config a failed lookup ends the check, as before. With
        // one, the minimum supported version can still force an update.
        if (config == null) rethrow;
        _reportError(e, s);
      }

      String? minSupported;
      if (config?.minSupportedVersion != null) {
        try {
          minSupported = await config!.minSupportedVersion!();
        } catch (e, s) {
          _reportError(e, s);
        }
      }

      final type = decideUpdateType(
        currentVersion: currentVersion,
        latestVersion: store.version,
        minSupportedVersion: minSupported,
        config: config,
      );
      if (type == UpdateType.none) {
        _finishLoading();
        return;
      }

      String? notes;
      if (config?.releaseNotes != null) {
        try {
          notes = await config!.releaseNotes!(widget.appLocale.languageCode);
        } catch (e, s) {
          _reportError(e, s);
        }
      }
      if (notes == null || notes.trim().isEmpty) notes = store.releaseNotes;

      final info = UpdateInfo(
        type: type,
        currentVersion: currentVersion,
        latestVersion: store.version,
        minSupportedVersion: minSupported,
        releaseNotes: notes,
        storeUrl: store.storeUrl,
      );

      if (type == UpdateType.optional) {
        if (await UpdateSnooze.isSnoozed(store.version, config!.remindAfter)) {
          config.onEvent?.call(UpdatePromptEvent.snoozed, info);
          _finishLoading();
          return;
        }
        // An optional update never blocks: move on and show the sheet on top.
        _finishLoading();
        _showUpdateDialog(info);
        return;
      }

      // A forced update keeps the splash on screen under the sheet.
      _showUpdateDialog(info);
    } catch (e, s) {
      _reportError(e, s);
      _finishLoading();
    }
  }

  Future<String> _getCurrentVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    return packageInfo.version;
  }

  void _showUpdateDialog(UpdateInfo info) {
    final navigator = _navigator;
    if (navigator == null || !navigator.mounted) return;
    final config = widget.updateConfig;
    final optional = info.type == UpdateType.optional;

    config?.onEvent?.call(UpdatePromptEvent.shown, info);
    navigator
        .push(ModalBottomSheetRoute<void>(
      isScrollControlled: true,
      enableDrag: optional,
      isDismissible: optional,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (context) => UpdateSheet(
        appLocale: widget.appLocale,
        contactUsUrl: widget.contactUsUrl,
        info: info,
        hasConfig: config != null,
        onUpdate: () =>
            config?.onEvent?.call(UpdatePromptEvent.updateClicked, info),
      ),
    ))
        .then((_) {
      // Only an optional sheet can close: "Later", a drag or a tap outside.
      if (!optional) return;
      config?.onEvent?.call(UpdatePromptEvent.laterClicked, info);
      UpdateSnooze.snooze(info.latestVersion)
          .catchError((Object e, StackTrace s) => _reportError(e, s));
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || widget.nextScreen == null) return widget.splashScreen;
    return widget.nextScreen ?? const SizedBox();
  }
}
