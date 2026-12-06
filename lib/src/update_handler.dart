import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import 'version_utils.dart';

/// What the store says about the published app.
class StoreInfo {
  const StoreInfo({this.version, this.releaseNotes, this.storeUrl});

  final String? version;

  /// The store's own "What's new" text (App Store only).
  final String? releaseNotes;

  /// The app's page in the store.
  final String? storeUrl;
}

/// Fetches the latest version of the app from the respective app store.
Future<String?> getLatestVersion() async => (await getStoreInfo()).version;

/// Fetches the version, release notes and store page of the published app.
Future<StoreInfo> getStoreInfo() async {
  final packageName = await _getPackageName();
  if (Platform.isAndroid) {
    return StoreInfo(
      version: await _getLatestVersionFromPlayStore(packageName),
      storeUrl: playStoreUrl(packageName),
    );
  } else if (Platform.isIOS) {
    return _getStoreInfoFromAppStore(packageName);
  }
  return const StoreInfo();
}

/// The Google Play page for [packageName].
String playStoreUrl(String packageName) =>
    'https://play.google.com/store/apps/details?id=$packageName';

/// Fetches the latest version of the app from the Google Play Store.
Future<String?> _getLatestVersionFromPlayStore(String packageName) async {
  final response = await http.get(Uri.parse(
      'https://play.google.com/store/apps/details?id=$packageName&hl=en'));

  if (response.statusCode == 200) {
    final match = RegExp(r'\[\[\["([0-9]+(?:\.[0-9]+)*)"\]\]')
        .firstMatch(response.body);
    return match?.group(1);
  } else {
    throw Exception('Failed to fetch latest version from Play Store');
  }
}

/// Fetches version, release notes and page URL from the Apple App Store.
Future<StoreInfo> _getStoreInfoFromAppStore(String bundleId) async {
  final url = Uri.parse('https://itunes.apple.com/lookup?bundleId=$bundleId');
  final response = await http.get(url);

  if (response.statusCode == 200) {
    final jsonData = json.decode(response.body);
    if (jsonData['results'].isEmpty) {
      throw Exception('App not found in App Store');
    }
    final result = jsonData['results'][0];
    return StoreInfo(
      version: result['version'] as String?,
      releaseNotes: result['releaseNotes'] as String?,
      storeUrl: result['trackViewUrl'] as String?,
    );
  } else {
    throw Exception('Failed to fetch latest version from App Store');
  }
}

/// Retrieves the package name of the app.
Future<String> _getPackageName() async {
  PackageInfo packageInfo = await PackageInfo.fromPlatform();
  return packageInfo.packageName;
}

/// Determines if an update is required by comparing the current version with
/// the latest version. Suffixes such as `-beta` or `+207` are ignored rather
/// than throwing.
bool isUpdateRequired(String current, String latest) =>
    isNewerVersion(latest, current);
