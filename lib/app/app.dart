import 'package:material_ui/material_ui.dart';

import '../core/constants/app_info.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

/// Root widget of the SliversKit demonstration application.
class SliversKitApp extends StatelessWidget {
  const SliversKitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppInfo.name,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
