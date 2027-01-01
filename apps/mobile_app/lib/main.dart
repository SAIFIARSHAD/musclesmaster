import 'package:material_ui/material_ui.dart';

import 'core/network/api_client.dart';
import 'core/routes/app_router.dart';
import 'core/theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await ApiClient.initialize();

  final themeController = ThemeController.instance;
  await themeController.loadTheme();

  runApp(
    MusclesMasterApp(
      themeController: themeController,
    ),
  );
}

class MusclesMasterApp extends StatelessWidget {
  final ThemeController themeController;

  const MusclesMasterApp({
    super.key,
    required this.themeController,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, child) {
       return MaterialApp.router(
  key: ValueKey(themeController.isDarkMode),
  title: 'MusclesMaster AI',
  debugShowCheckedModeBanner: false,
  theme: themeController.currentTheme,
  themeAnimationDuration: Duration.zero,
  routerConfig: appRouter,
);
      },
    );
  }
}
