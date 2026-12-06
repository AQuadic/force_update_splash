// ignore: deprecated_member_use
import 'package:flutter/material.dart' as legacy;
import 'package:flutter_test/flutter_test.dart';
import 'package:force_update_splash/force_update_splash.dart';
import 'package:force_update_splash/src/update_sheet.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

const _splash = Text('splash', textDirection: TextDirection.ltr);

void main() {
  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'app',
      packageName: 'com.example.app',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  group('ForceUpdateSplashScreen', () {
    testWidgets('works in a material_ui app', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: ForceUpdateSplashScreen(splashScreen: _splash),
      ));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('splash'), findsOneWidget);
    });

    testWidgets('throws MaterialUiRequiredError in a flutter/material app',
        (tester) async {
      await tester.pumpWidget(legacy.MaterialApp(
        home: ForceUpdateSplashScreen(splashScreen: _splash),
      ));
      final error = tester.takeException();
      expect(error, isA<MaterialUiRequiredError>());
      expect(error.toString(), contains('material_ui'));
      expect(error.toString(), contains('ref: v1.0.0'));
    });

    testWidgets('throws MaterialUiRequiredError without any MaterialApp',
        (tester) async {
      await tester.pumpWidget(WidgetsApp(
        color: const Color(0xFF000000),
        builder: (context, child) =>
            ForceUpdateSplashScreen(splashScreen: _splash),
      ));
      expect(tester.takeException(), isA<MaterialUiRequiredError>());
    });
  });

  group('UpdateSheet in a material_ui app', () {
    Future<({Future<void> closed})> open(
      WidgetTester tester,
      UpdateInfo info, {
      Brightness brightness = Brightness.light,
    }) async {
      final key = GlobalKey<NavigatorState>();
      await tester.pumpWidget(MaterialApp(
        navigatorKey: key,
        theme: ThemeData(brightness: brightness),
        home: const SizedBox(),
      ));
      final optional = info.type == UpdateType.optional;
      final closed = key.currentState!.push(ModalBottomSheetRoute<void>(
        isScrollControlled: true,
        isDismissible: optional,
        enableDrag: optional,
        builder: (_) => UpdateSheet(
          appLocale: const Locale('en'),
          info: info,
          hasConfig: true,
        ),
      ));
      await tester.pumpAndSettle();
      return (closed: closed);
    }

    for (final brightness in Brightness.values) {
      testWidgets('optional sheet follows the theme (${brightness.name})',
          (tester) async {
        await open(
          tester,
          const UpdateInfo(
            type: UpdateType.optional,
            currentVersion: '1.0.0',
            latestVersion: '1.0.1',
            releaseNotes: '- Faster loading.',
          ),
          brightness: brightness,
        );
        expect(tester.takeException(), isNull);
        expect(find.text('Optional update'), findsOneWidget);
        expect(find.text("What's new"), findsOneWidget);
        final ctx = tester.element(find.byType(UpdateSheet));
        expect(Theme.of(ctx).brightness, brightness);
      });
    }

    testWidgets('"Later" closes an optional sheet', (tester) async {
      final closed = await open(
        tester,
        const UpdateInfo(
          type: UpdateType.optional,
          currentVersion: '1.0.0',
          latestVersion: '1.0.1',
        ),
      );
      var done = false;
      closed.closed.then((_) => done = true);
      await tester.tap(find.text('Later'));
      await tester.pumpAndSettle();
      expect(find.byType(UpdateSheet), findsNothing);
      expect(done, isTrue);
    });

    testWidgets('a forced sheet has no "Later" and stays open',
        (tester) async {
      await open(
        tester,
        const UpdateInfo(
          type: UpdateType.forced,
          currentVersion: '1.0.0',
          latestVersion: '1.1.0',
        ),
      );
      expect(find.text('Required update'), findsOneWidget);
      expect(find.text('Later'), findsNothing);
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byType(UpdateSheet), findsOneWidget);
    });
  });
}
