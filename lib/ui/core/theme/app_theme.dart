import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:flex_color_scheme/flex_color_scheme.dart';
import 'package:flutter/material.dart';

/// Konfigurasi tema Light & Dark Duwitku v4.1 (Deep Emerald × PlusJakartaSans).
class AppTheme {
  const AppTheme._();

  static const String fontFamily = 'PlusJakartaSans';

  static const FlexSchemeColor _lightColors = FlexSchemeColor(
    primary: Color(0xFF0D7A56),
    primaryContainer: Color(0xFFD6F3E7),
    secondary: Color(0xFF146C55),
    secondaryContainer: Color(0xFFE0F2EC),
    tertiary: Color(0xFFD97706),
    tertiaryContainer: Color(0xFFFEF3C7),
  );

  static const FlexSchemeColor _darkColors = FlexSchemeColor(
    primary: Color(0xFF34D399),
    primaryContainer: Color(0xFF0F4C38),
    secondary: Color(0xFF5EEAD4),
    secondaryContainer: Color(0xFF134E4A),
    tertiary: Color(0xFFFBBF24),
    tertiaryContainer: Color(0xFF422A0B),
  );

  static const FlexSubThemesData _subThemes = FlexSubThemesData(
    useMaterial3Typography: true,
    defaultRadius: 14,
    cardRadius: AppSpacing.radiusXl,
    cardElevation: 0,
    inputDecoratorRadius: 14,
    inputDecoratorIsFilled: true,
    inputDecoratorBorderType: FlexInputBorderType.outline,
    inputDecoratorUnfocusedHasBorder: true,
    filledButtonRadius: 14,
    outlinedButtonRadius: 14,
    textButtonRadius: 12,
    chipRadius: 12,
    bottomSheetRadius: AppSpacing.radiusXxl,
    bottomSheetElevation: 0,
    bottomSheetModalElevation: 0,
    appBarScrolledUnderElevation: 0,
    blendOnColors: false,
  );

  static ThemeData light() {
    const ext = DuwitkuColors.light;
    final base = FlexThemeData.light(
      colors: _lightColors,
      fontFamily: fontFamily,
      scaffoldBackground: const Color(0xFFF4F7F5),
      surface: ext.surfaceElevated,
      surfaceTint: const Color(0x00000000),
      appBarBackground: const Color(0xFFF4F7F5),
      appBarOpacity: 1,
      subThemesData: _subThemes,
      visualDensity: FlexColorScheme.comfortablePlatformDensity,
      useMaterial3: true,
      extensions: const [ext],
    );
    return base.copyWith(
      cardTheme: base.cardTheme.copyWith(
        color: ext.surfaceElevated,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: const Color(0x00000000),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          side: const BorderSide(color: Color(0xFFE3EBE6)),
        ),
      ),
      dividerTheme: base.dividerTheme.copyWith(
        color: ext.cardBorder,
        thickness: 1,
        space: 1,
      ),
      bottomSheetTheme: base.bottomSheetTheme.copyWith(
        backgroundColor: ext.surfaceElevated,
        surfaceTintColor: const Color(0x00000000),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXxl),
          ),
        ),
      ),
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: const Color(0xFFF4F7F5),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
    );
  }

  static ThemeData dark() {
    const ext = DuwitkuColors.dark;
    final base = FlexThemeData.dark(
      colors: _darkColors,
      fontFamily: fontFamily,
      scaffoldBackground: const Color(0xFF0C110F),
      surface: ext.surfaceElevated,
      surfaceTint: const Color(0x00000000),
      appBarBackground: const Color(0xFF0C110F),
      appBarOpacity: 1,
      subThemesData: _subThemes,
      visualDensity: FlexColorScheme.comfortablePlatformDensity,
      useMaterial3: true,
      extensions: const [ext],
    );
    return base.copyWith(
      cardTheme: base.cardTheme.copyWith(
        color: ext.surfaceElevated,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: const Color(0x00000000),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          side: const BorderSide(color: Color(0xFF23302B)),
        ),
      ),
      dividerTheme: base.dividerTheme.copyWith(
        color: ext.cardBorder,
        thickness: 1,
        space: 1,
      ),
      bottomSheetTheme: base.bottomSheetTheme.copyWith(
        backgroundColor: ext.surfaceElevated,
        surfaceTintColor: const Color(0x00000000),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusXxl),
          ),
        ),
      ),
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: const Color(0xFF0C110F),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
      ),
    );
  }
}
