import 'dart:async';

import 'version_utils.dart';

/// How strongly the user is asked to update.
enum UpdateType {
  /// The installed version is current (or the store could not be reached).
  none,

  /// A newer version exists; the user may update now or choose "Later".
  optional,

  /// The installed version is no longer supported; the sheet cannot be closed.
  forced,
}

/// Something that happened to the update prompt, for analytics.
enum UpdatePromptEvent {
  /// The sheet was shown.
  shown,

  /// The user tapped "Update now".
  updateClicked,

  /// The user tapped "Later" or dismissed an optional sheet.
  laterClicked,

  /// An optional prompt was skipped because the user chose "Later" recently.
  snoozed,
}

/// What the update check found.
class UpdateInfo {
  const UpdateInfo({
    required this.type,
    required this.currentVersion,
    this.latestVersion,
    this.minSupportedVersion,
    this.releaseNotes,
    this.storeUrl,
  });

  final UpdateType type;
  final String currentVersion;

  /// The version published in the store, when the lookup succeeded.
  final String? latestVersion;
  final String? minSupportedVersion;

  /// "What's new" text: the one the app supplied, else the store's own notes.
  final String? releaseNotes;

  /// Store page for this app, when it is known.
  final String? storeUrl;

  bool get isForced => type == UpdateType.forced;
}

/// Opt-in settings for optional updates.
///
/// Leave [ForceUpdateSplashScreen.updateConfig] null to keep the original
/// behaviour, where every newer store version forces an update.
///
/// With a config, an update is **forced** when:
///  * the installed version is below [minSupportedVersion], or
///  * [forceOnMajorMinorChange] is true and the store version changes the
///    major or minor number (2.0.x → 2.1.0).
///
/// Any other newer store version (a patch, 2.0.7 → 2.0.8) is **optional**: the
/// sheet shows a "Later" button and comes back after [remindAfter].
///
/// The package has no Firebase dependency: the app can read the values from
/// Firebase Remote Config, its own backend or anywhere else, and pass them
/// through [minSupportedVersion] and [releaseNotes].
class UpdateConfig {
  const UpdateConfig({
    this.minSupportedVersion,
    this.forceOnMajorMinorChange = true,
    this.remindAfter = const Duration(days: 3),
    this.releaseNotes,
    this.onEvent,
    this.onError,
  });

  /// Returns the lowest version still allowed to run, or null or empty for
  /// none. Called once per check, so it can await a remote source.
  final FutureOr<String?> Function()? minSupportedVersion;

  /// Force updates that change the major or minor number.
  final bool forceOnMajorMinorChange;

  /// After "Later", how long to wait before the optional prompt comes back.
  /// A store version newer than the one postponed brings it back at once.
  final Duration remindAfter;

  /// Returns the "What's new" text for a language code ('en', 'ar', ...).
  /// When it returns null or empty, the store's notes are used (App Store
  /// only: Google Play exposes none).
  final FutureOr<String?> Function(String languageCode)? releaseNotes;

  /// Reports prompt events, e.g. to analytics.
  final void Function(UpdatePromptEvent event, UpdateInfo info)? onEvent;

  /// Reports errors from the check, e.g. to a crash reporter. The check never
  /// throws: on error the app simply continues.
  final void Function(Object error, StackTrace stackTrace)? onError;
}

/// Decides the [UpdateType] for the given versions.
///
/// [config] null keeps the original rule: any newer store version is forced.
UpdateType decideUpdateType({
  required String currentVersion,
  required String? latestVersion,
  String? minSupportedVersion,
  UpdateConfig? config,
}) {
  if (config == null) {
    return isNewerVersion(latestVersion, currentVersion)
        ? UpdateType.forced
        : UpdateType.none;
  }
  if (isValidVersion(minSupportedVersion) &&
      compareVersions(currentVersion, minSupportedVersion) < 0) {
    return UpdateType.forced;
  }
  if (!isNewerVersion(latestVersion, currentVersion)) return UpdateType.none;
  if (config.forceOnMajorMinorChange &&
      isMajorOrMinorBump(latestVersion, currentVersion)) {
    return UpdateType.forced;
  }
  return UpdateType.optional;
}
