## 2.0.0

**Breaking:** the package is built on `material_ui` (the replacement for the
deprecated `package:flutter/material.dart`, Flutter 3.50+), and the host app
must be too.

* The update sheet and splash use `package:material_ui/material_ui.dart`
  widgets, `Theme` and `ModalBottomSheetRoute`.
* `ForceUpdateSplashScreen` throws `MaterialUiRequiredError` (exported) when
  there is no material_ui `Theme` or `MaterialLocalizations` above it, i.e.
  when the app's `MaterialApp` still comes from `flutter/material`. The check
  runs before the store lookup starts.
* Apps that have not migrated stay on `ref: v1.0.0` (or `ref: v0.0.3` for
  Flutter older than 3.50.2).
* Public API otherwise unchanged.

## 1.0.0

**Major version:** now requires Flutter 3.50.2 (latest stable) / Dart 3.14.2 or
newer. The public API stays backward compatible: apps that don't pass
`updateConfig` behave as before.

* Optional updates, opt-in through the new `updateConfig` parameter
  (`UpdateConfig`). Without it every newer version is still forced, as before.
* `minSupportedVersion`: versions below it are always forced, even when the
  store cannot be reached. The value comes from the app (Remote Config,
  backend, ...): the package adds no Firebase dependency.
* `forceOnMajorMinorChange`: a major or minor bump is forced, a patch is
  optional (default true).
* "Later" postpones an optional update for `remindAfter` (default 3 days), or
  until a newer store version is published.
* The sheet shows an "Optional update" / "Required update" badge, the
  installed → store version, and a "What's new" section (app-supplied notes,
  or the App Store's own release notes).
* `onEvent` and `onError` callbacks for analytics and crash reporting.
* Fix: the iOS "Update now" button opened a placeholder App Store id; it now
  opens the app's real page from the App Store lookup.
* Fix: `setState() called after dispose()` when the splash closed before the
  store answered; the sheet now still shows in that case.
* Fix: versions with a suffix (`2.0.7-beta`, `2.0.7+207`) no longer throw.
* The sheet follows the app theme (dark mode) and the text direction of
  `appLocale`.

## 0.0.1

* Initial release.
* Display splash screen while checking for updates.
* Show modal bottom sheet if an update is required.
* Support for multiple languages (English, Arabic, Spanish, French, German).
