import 'package:material_ui/material_ui.dart';
import 'package:sliverskit/app/theme/app_theme.dart';
import 'package:sliverskit/features/episodes/episode_03/episode_03_page.dart';

/// Standalone entry point for the Episode 03 discovery dashboard.
void main() {
  runApp(const Episode03ExampleApp());
}

/// Hosts [Episode03Page] without the rest of the SliversKit shell.
class Episode03ExampleApp extends StatelessWidget {
  const Episode03ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SliversKit · Episode 03',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      home: const Episode03Page(),
    );
  }
}
