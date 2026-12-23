import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Temas de la app. Material genera los tonos intermedios a partir del
/// color principal y luego fijamos los roles con los colores de la marca.
abstract final class AppTheme {
  static final light = _build(
    ColorScheme.fromSeed(seedColor: AppColors.tomato).copyWith(
      primary: AppColors.tomato,
      secondary: AppColors.basil,
      surface: AppColors.cream,
      onSurface: AppColors.charcoal,
    ),
  );

  static final dark = _build(
    ColorScheme.fromSeed(
      seedColor: AppColors.tomato,
      brightness: Brightness.dark,
    ).copyWith(
      primary: AppColors.tomato,
      secondary: AppColors.basil,
      surface: AppColors.charcoal,
      onSurface: AppColors.cream,
    ),
  );

  static ThemeData _build(ColorScheme scheme) {
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
      ),
    );
  }
}
