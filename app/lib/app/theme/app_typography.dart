import 'package:material_ui/material_ui.dart';

/// Poppins for Latin text with Noto Sans Myanmar as fallback for Burmese.
/// Only light, regular and medium weights are used.
abstract final class AppTypography {
  static const latinFamily = 'Poppins';
  static const myanmarFamily = 'NotoSansMyanmar';

  static TextTheme textTheme(Color color) {
    TextStyle s(double size, FontWeight w, {double height = 1.4}) => TextStyle(
      fontFamily: latinFamily,
      fontFamilyFallback: const [myanmarFamily],
      fontSize: size,
      fontWeight: w,
      height: height,
      color: color,
    );
    return TextTheme(
      headlineMedium: s(26, FontWeight.w500, height: 1.5),
      titleLarge: s(20, FontWeight.w500, height: 1.5),
      titleMedium: s(16, FontWeight.w500, height: 1.5),
      titleSmall: s(14, FontWeight.w500, height: 1.5),
      bodyLarge: s(16, FontWeight.w400, height: 1.6),
      bodyMedium: s(14, FontWeight.w400, height: 1.6),
      bodySmall: s(12, FontWeight.w300, height: 1.6),
      labelLarge: s(14, FontWeight.w500, height: 1.5),
      labelMedium: s(12, FontWeight.w400, height: 1.5),
      labelSmall: s(11, FontWeight.w400, height: 1.5),
    );
  }
}
