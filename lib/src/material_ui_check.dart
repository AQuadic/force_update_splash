import 'package:material_ui/material_ui.dart';

/// Thrown when [ForceUpdateSplashScreen] is used in an app that is not built
/// on `material_ui`.
///
/// Since 2.0.0 the package is built on `material_ui` (Flutter 3.50+), whose
/// `Theme` and `MaterialLocalizations` are separate from the deprecated
/// `flutter/material` ones. In an app whose `MaterialApp` still comes from
/// `package:flutter/material.dart` the update sheet would have no theme and
/// no localizations, so the package fails loudly instead.
///
/// Fix: build the app's `MaterialApp` from
/// `package:material_ui/material_ui.dart`, or stay on `force_update_splash`
/// 1.x (`ref: v1.0.0`) or 0.x (`ref: v0.0.3`) until the app migrates.
class MaterialUiRequiredError extends Error {
  MaterialUiRequiredError(this.message);

  final String message;

  @override
  String toString() => 'MaterialUiRequiredError: $message';
}

/// Throws [MaterialUiRequiredError] unless [context] sits under a
/// `material_ui` `MaterialApp` (its `Theme` and `MaterialLocalizations`).
void ensureMaterialUi(BuildContext context) {
  final hasTheme = context.findAncestorWidgetOfExactType<Theme>() != null;
  final hasLocalizations = Localizations.of<MaterialLocalizations>(
        context,
        MaterialLocalizations,
      ) !=
      null;
  if (hasTheme && hasLocalizations) return;

  final missing = [
    if (!hasTheme) 'Theme',
    if (!hasLocalizations) 'MaterialLocalizations',
  ].join(' and ');
  throw MaterialUiRequiredError(
    'force_update_splash requires an app built on material_ui, but no '
    'material_ui $missing was found above ForceUpdateSplashScreen. Build the '
    "app's MaterialApp from package:material_ui/material_ui.dart instead of "
    'package:flutter/material.dart, or depend on force_update_splash '
    '`ref: v1.0.0` until the app migrates.',
  );
}
