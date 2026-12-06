import 'package:flutter_test/flutter_test.dart';
import 'package:force_update_splash/force_update_splash.dart';
import 'package:force_update_splash/src/update_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('parseVersion', () {
    test('ignores build and pre-release suffixes', () {
      expect(parseVersion('2.0.7+207'), [2, 0, 7]);
      expect(parseVersion('2.1.0-beta.1'), [2, 1, 0]);
      expect(parseVersion(' 3.4 '), [3, 4]);
    });

    test('returns empty for nothing numeric', () {
      expect(parseVersion(null), isEmpty);
      expect(parseVersion(''), isEmpty);
      expect(parseVersion('abc'), isEmpty);
    });
  });

  group('compareVersions', () {
    test('treats missing segments as zero', () {
      expect(compareVersions('2.0', '2.0.0'), 0);
      expect(compareVersions('2.0.1', '2.0'), greaterThan(0));
      expect(compareVersions('2.0.9', '2.0.10'), lessThan(0));
    });
  });

  group('isUpdateRequired (legacy API)', () {
    test('keeps its original answers', () {
      expect(isUpdateRequired('1.0.0', '1.0.1'), isTrue);
      expect(isUpdateRequired('1.0.1', '1.0.0'), isFalse);
      expect(isUpdateRequired('1.0.0', '1.0.0'), isFalse);
      expect(isUpdateRequired('1.0', '1.0.1'), isTrue);
    });

    test('no longer throws on suffixes or an empty store version', () {
      expect(isUpdateRequired('2.0.7-beta', '2.0.8'), isTrue);
      expect(isUpdateRequired('2.0.7', ''), isFalse);
    });
  });

  group('decideUpdateType', () {
    test('without a config every newer version is forced (old behaviour)', () {
      expect(
        decideUpdateType(currentVersion: '2.0.7', latestVersion: '2.0.8'),
        UpdateType.forced,
      );
      expect(
        decideUpdateType(currentVersion: '2.0.7', latestVersion: '2.0.7'),
        UpdateType.none,
      );
      expect(
        decideUpdateType(currentVersion: '2.0.7', latestVersion: null),
        UpdateType.none,
      );
    });

    const config = UpdateConfig();

    test('a patch bump is optional', () {
      expect(
        decideUpdateType(
            currentVersion: '2.0.7', latestVersion: '2.0.8', config: config),
        UpdateType.optional,
      );
    });

    test('a minor or major bump is forced by default', () {
      expect(
        decideUpdateType(
            currentVersion: '2.0.7', latestVersion: '2.1.0', config: config),
        UpdateType.forced,
      );
      expect(
        decideUpdateType(
            currentVersion: '2.0.7', latestVersion: '3.0.0', config: config),
        UpdateType.forced,
      );
    });

    test('the semver rule can be turned off', () {
      expect(
        decideUpdateType(
          currentVersion: '2.0.7',
          latestVersion: '3.0.0',
          config: const UpdateConfig(forceOnMajorMinorChange: false),
        ),
        UpdateType.optional,
      );
    });

    test('below the minimum supported version is forced', () {
      expect(
        decideUpdateType(
          currentVersion: '2.0.7',
          latestVersion: '2.0.9',
          minSupportedVersion: '2.0.8',
          config: config,
        ),
        UpdateType.forced,
      );
    });

    test('the minimum forces an update even when the store is unreachable', () {
      expect(
        decideUpdateType(
          currentVersion: '2.0.7',
          latestVersion: null,
          minSupportedVersion: '2.0.8',
          config: config,
        ),
        UpdateType.forced,
      );
    });

    test('at or above the minimum a patch stays optional', () {
      expect(
        decideUpdateType(
          currentVersion: '2.0.8',
          latestVersion: '2.0.9',
          minSupportedVersion: '2.0.8',
          config: config,
        ),
        UpdateType.optional,
      );
    });

    test('an empty or invalid minimum is ignored', () {
      for (final min in ['', 'abc', null]) {
        expect(
          decideUpdateType(
            currentVersion: '2.0.7',
            latestVersion: '2.0.7',
            minSupportedVersion: min,
            config: config,
          ),
          UpdateType.none,
        );
      }
    });

    test('an older store version never prompts', () {
      expect(
        decideUpdateType(
            currentVersion: '2.1.0', latestVersion: '2.0.9', config: config),
        UpdateType.none,
      );
    });
  });

  group('UpdateSnooze', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    final day0 = DateTime(2026, 12, 1);
    const remind = Duration(days: 3);

    test('nothing is snoozed by default', () async {
      expect(await UpdateSnooze.isSnoozed('2.0.8', remind, now: day0), isFalse);
    });

    test('"Later" hides the prompt until remindAfter has passed', () async {
      await UpdateSnooze.snooze('2.0.8', now: day0);
      expect(
        await UpdateSnooze.isSnoozed('2.0.8', remind,
            now: day0.add(const Duration(days: 2))),
        isTrue,
      );
      expect(
        await UpdateSnooze.isSnoozed('2.0.8', remind,
            now: day0.add(const Duration(days: 3))),
        isFalse,
      );
    });

    test('a newer store version brings the prompt back at once', () async {
      await UpdateSnooze.snooze('2.0.8', now: day0);
      expect(
        await UpdateSnooze.isSnoozed('2.0.9', remind,
            now: day0.add(const Duration(hours: 1))),
        isFalse,
      );
    });

    test('clear forgets the snooze', () async {
      await UpdateSnooze.snooze('2.0.8', now: day0);
      await UpdateSnooze.clear();
      expect(await UpdateSnooze.isSnoozed('2.0.8', remind, now: day0), isFalse);
    });
  });
}
