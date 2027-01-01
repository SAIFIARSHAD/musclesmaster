
import 'package:material_ui/material_ui.dart';

import 'theme_controller.dart';

class ThemeToggleButton extends StatelessWidget {
  final ThemeController controller;
  final bool showLabel;

  const ThemeToggleButton({
    super.key,
    required this.controller,
    this.showLabel = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = controller.isDarkMode;

    return IconButton(
      tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
      onPressed: () {
        controller.toggleTheme();
      },
      icon: Icon(
        isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}
