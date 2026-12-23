import 'package:material_ui/material_ui.dart';

import 'package:myhub/core/app_theme.dart';
import 'package:myhub/domain/theme_preference.dart';
import 'package:myhub/state/finance_scope.dart';
import 'package:myhub/ui/pages/home_page.dart';
import 'package:myhub/ui/pages/onboarding_page.dart';

class MyHubApp extends StatelessWidget {
  const MyHubApp({super.key});

  ThemeMode _modeOf(ThemePreference p) => switch (p) {
        ThemePreference.system => ThemeMode.system,
        ThemePreference.light => ThemeMode.light,
        ThemePreference.dark => ThemeMode.dark,
      };

  @override
  Widget build(BuildContext context) {
    final controller = FinanceScope.of(context);
    return MaterialApp(
      title: 'MyHub',
      debugShowCheckedModeBanner: false,
      themeMode: _modeOf(controller.themePreference),
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3),
        ),
        child: child!,
      ),
      home: controller.onboarded ? const HomePage() : const OnboardingPage(),
    );
  }
}