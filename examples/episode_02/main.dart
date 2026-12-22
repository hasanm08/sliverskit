import 'package:material_ui/material_ui.dart';
import 'package:sliverskit/app/theme/app_theme.dart';
import 'package:sliverskit/features/episodes/episode_02/episode_02_page.dart';

/// Standalone entry point for the Episode 02 laboratory.
void main() {
  runApp(const Episode02ExampleApp());
}

/// Hosts [Episode02Page] without the rest of the SliversKit shell.
class Episode02ExampleApp extends StatelessWidget {
  const Episode02ExampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SliversKit · Episode 02',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      home: const Episode02Page(),
    );
  }
}
