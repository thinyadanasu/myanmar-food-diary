import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.olive,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.olive,
          onPrimary: Colors.white,
          primaryContainer: AppColors.oliveLight,
          onPrimaryContainer: AppColors.oliveDark,
          surface: AppColors.cream,
          onSurface: AppColors.ink,
          outline: AppColors.outline,
        );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.cream,
      textTheme: AppTypography.textTheme(AppColors.ink),
      fontFamily: AppTypography.latinFamily,
      fontFamilyFallback: const [AppTypography.myanmarFamily],
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cream,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppColors.surface,
        indicatorColor: AppColors.oliveLight,
        labelTextStyle: WidgetStatePropertyAll(
          AppTypography.textTheme(AppColors.ink).labelMedium,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          side: const BorderSide(color: AppColors.outline),
        ),
      ),
    );
  }
}
