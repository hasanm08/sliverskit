import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliverskit/app/router/app_router.dart';
import 'package:sliverskit/app/theme/app_theme.dart';

/// Pumps [child] inside a themed [MaterialApp] wired to the app router.
Future<void> pumpPage(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.dark(),
      onGenerateRoute: AppRouter.onGenerateRoute,
      home: child,
    ),
  );
}

/// Sets the test surface to [size] logical pixels and restores it on
/// teardown.
void setSurfaceSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}
