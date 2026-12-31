import 'package:material_ui/material_ui.dart';

import 'screens/startup_screen.dart';
import 'theme/app_theme.dart';

class SafeMateApp extends StatelessWidget {
  const SafeMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SafeMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const StartupScreen(),
    );
  }
}
