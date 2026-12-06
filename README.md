# Force Update Splash

A Flutter package to enforce app updates by displaying a splash screen and a modal bottom sheet prompting users to update the app.

## Features

- Displays a splash screen while checking for updates.
- Shows a modal bottom sheet if an update is required.
- Supports multiple languages for the update prompt.
- Optional updates with "Later", a minimum supported version, and a "What's new" section (opt-in via `updateConfig`).
- Follows the app theme (light / dark) and RTL languages.

## Screenshots

Android. On iOS the sheet shows the App Store icon and a blue accent.

| Optional update | Optional update (dark) | Optional update (Arabic) |
|:---:|:---:|:---:|
| <img src="doc/screenshots/01-optional-en.png" width="240"> | <img src="doc/screenshots/02-optional-en-dark.png" width="240"> | <img src="doc/screenshots/03-optional-ar.png" width="240"> |

| Required update | Required update (Arabic, dark) | Without `updateConfig` (original behaviour) |
|:---:|:---:|:---:|
| <img src="doc/screenshots/04-forced-en.png" width="240"> | <img src="doc/screenshots/05-forced-ar-dark.png" width="240"> | <img src="doc/screenshots/06-legacy-en.png" width="240"> |

## Requirements

- Flutter **3.50.2** or newer.
- The app must be built on **`material_ui`**: its `MaterialApp` comes from
  `package:material_ui/material_ui.dart`, not the deprecated
  `package:flutter/material.dart`. Otherwise `ForceUpdateSplashScreen` throws
  `MaterialUiRequiredError`.

| Your app | Use |
|---|---|
| Flutter 3.50.2+, built on `material_ui` | `main` (2.x) |
| Flutter 3.50.2+, still on `flutter/material` | `ref: v1.0.0` |
| Flutter older than 3.50.2 | `ref: v0.0.3` |

## Installation

Add the following to your `pubspec.yaml` file:

```yaml
dependencies:
  force_update_splash:
    git:
      url: https://github.com/AQuadic/force_update_splash.git
```

## Usage

```dart
ForceUpdateSplashScreen(
  splashScreen: const MySplash(),
  nextScreen: const HomeScreen(), // optional
  appLocale: Localizations.localeOf(context),
  contactUsUrl: 'https://example.com/contact', // optional
)
```

Without `updateConfig`, behaviour is unchanged: **every** newer store version
shows a sheet that cannot be closed.

## Optional updates

Pass an `UpdateConfig` to make an update optional unless it has to be forced:

```dart
ForceUpdateSplashScreen(
  splashScreen: const MySplash(),
  appLocale: Localizations.localeOf(context),
  updateConfig: UpdateConfig(
    // Lowest version still allowed to run. Read it from anywhere: Firebase
    // Remote Config, your backend, a constant... The package itself has no
    // Firebase dependency.
    minSupportedVersion: () async => myRemoteConfig.getString('min_supported_version'),
    // 2.0.x -> 2.1.0 or 3.0.0 is forced; 2.0.7 -> 2.0.8 is optional (default true).
    forceOnMajorMinorChange: true,
    // After "Later", ask again after this long (or at once for a newer version).
    remindAfter: const Duration(days: 3),
    // "What's new" text per language. Falls back to the App Store notes.
    releaseNotes: (languageCode) async => myRemoteConfig.getString('release_notes_$languageCode'),
    onEvent: (event, info) => analytics.log('update_${event.name}'),
    onError: (error, stack) => crashlytics.recordError(error, stack),
  ),
)
```

| Installed version | Store version | Result |
|---|---|---|
| below `minSupportedVersion` | any | forced |
| 2.0.7 | 2.1.0 / 3.0.0 | forced (when `forceOnMajorMinorChange`) |
| 2.0.7 | 2.0.8 | optional: "Later" button, badge, "What's new" |
| 2.0.8 | 2.0.8 | nothing |

The optional sheet can be closed with "Later", by dragging it down or by
tapping outside; any of these postpones it for `remindAfter`. When the store
lookup fails, a `minSupportedVersion` above the installed version still forces
the update; otherwise the app continues.

The sheet is pushed on the root navigator, so it still appears when the app
has already moved past the splash before the store answered.
