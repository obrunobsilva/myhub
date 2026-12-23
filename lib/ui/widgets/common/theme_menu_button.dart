import 'package:material_ui/material_ui.dart';

import 'package:myhub/domain/theme_preference.dart';
import 'package:myhub/state/finance_scope.dart';

class ThemeMenuButton extends StatelessWidget {
  const ThemeMenuButton({super.key});

  IconData _iconOf(ThemePreference p) => switch (p) {
        ThemePreference.system => Icons.brightness_auto,
        ThemePreference.light => Icons.light_mode,
        ThemePreference.dark => Icons.dark_mode,
      };

  @override
  Widget build(BuildContext context) {
    final controller = FinanceScope.of(context);
    final current = controller.themePreference;
    return PopupMenuButton<ThemePreference>(
      tooltip: 'Tema',
      icon: Icon(_iconOf(current)),
      initialValue: current,
      onSelected: controller.setThemePreference,
      itemBuilder: (_) => [
        for (final p in ThemePreference.values)
          PopupMenuItem(
            value: p,
            child: Row(children: [
              Icon(_iconOf(p)),
              const SizedBox(width: 12),
              Text(p.label),
            ]),
          ),
      ],
    );
  }
}
