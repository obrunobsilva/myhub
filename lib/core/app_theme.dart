import 'package:material_ui/material_ui.dart';

/// Tema moderno com contraste garantido: todo texto e ícone usa as cores
/// "on*" do ColorScheme, que são geradas para contrastar com suas superfícies
/// tanto no claro quanto no escuro.
abstract final class AppTheme {
  static const _seed = Color(0xFF10B981);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: _seed, brightness: brightness);
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final secondaryText = scheme.onSurface.withValues(alpha: 0.78);

    return base.copyWith(
      textTheme: base.textTheme.apply(bodyColor: scheme.onSurface, displayColor: scheme.onSurface),
      iconTheme: IconThemeData(color: scheme.onSurface),
      listTileTheme: ListTileThemeData(
        textColor: scheme.onSurface,
        iconColor: scheme.onSurface,
        subtitleTextStyle: base.textTheme.bodyMedium?.copyWith(color: secondaryText),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surfaceContainerHighest,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        labelStyle: TextStyle(color: secondaryText),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        foregroundColor: scheme.onSurface,
        iconTheme: IconThemeData(color: scheme.onSurface),
      ),
    );
  }
}
