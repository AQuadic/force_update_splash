import 'package:shared_preferences/shared_preferences.dart';

import 'version_utils.dart';

/// Remembers when the user chose "Later" on an optional update, and for which
/// store version.
class UpdateSnooze {
  static const _atKey = 'force_update_splash.snoozed_at';
  static const _versionKey = 'force_update_splash.snoozed_version';

  /// Whether the optional prompt for [latestVersion] should stay hidden.
  ///
  /// It stays hidden until [remindAfter] has passed since "Later", unless the
  /// store now has a version newer than the one that was postponed.
  static Future<bool> isSnoozed(
    String? latestVersion,
    Duration remindAfter, {
    DateTime? now,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final at = prefs.getInt(_atKey);
    if (at == null) return false;
    final snoozedVersion = prefs.getString(_versionKey);
    if (isNewerVersion(latestVersion, snoozedVersion)) return false;
    final elapsed = (now ?? DateTime.now())
        .difference(DateTime.fromMillisecondsSinceEpoch(at));
    return elapsed < remindAfter;
  }

  /// Records "Later" for [latestVersion].
  static Future<void> snooze(String? latestVersion, {DateTime? now}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
        _atKey, (now ?? DateTime.now()).millisecondsSinceEpoch);
    await prefs.setString(_versionKey, latestVersion ?? '');
  }

  /// Forgets any "Later".
  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_atKey);
    await prefs.remove(_versionKey);
  }
}
