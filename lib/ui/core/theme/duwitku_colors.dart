import 'package:flutter/material.dart';

/// Token warna semantik Duwitku v4.1 (Finora × Olivo Deep Emerald, WCAG AA).
///
/// Hindari hardcoded color (`Colors.green`, `Color(0xFF...)`) di layar baru
/// atau hasil refactor; gunakan `context.duwitkuColors` atau `Theme.of(context).colorScheme`.
@immutable
class DuwitkuColors extends ThemeExtension<DuwitkuColors> {
  const DuwitkuColors({
    required this.income,
    required this.onIncome,
    required this.incomeContainer,
    required this.expense,
    required this.onExpense,
    required this.expenseContainer,
    required this.warning,
    required this.warningContainer,
    required this.heroGradientStart,
    required this.heroGradientEnd,
    required this.onHero,
    required this.surfaceElevated,
    required this.surfaceMuted,
    required this.cardBorder,
    required this.subtleText,
    required this.chartPalette,
  });

  final Color income;
  final Color onIncome;
  final Color incomeContainer;
  final Color expense;
  final Color onExpense;
  final Color expenseContainer;
  final Color warning;
  final Color warningContainer;
  final Color heroGradientStart;
  final Color heroGradientEnd;
  final Color onHero;
  final Color surfaceElevated;
  final Color surfaceMuted;
  final Color cardBorder;
  final Color subtleText;
  final List<Color> chartPalette;

  /// Mengembalikan warna aksen konsisten per kategori tanpa hardcode di UI.
  Color categoryColor(int categoryId) =>
      chartPalette[categoryId.abs() % chartPalette.length];

  static const DuwitkuColors light = DuwitkuColors(
    income: Color(0xFF15803D),
    onIncome: Color(0xFFFFFFFF),
    incomeContainer: Color(0xFFDCFCE7),
    expense: Color(0xFFDC2626),
    onExpense: Color(0xFFFFFFFF),
    expenseContainer: Color(0xFFFEE2E2),
    warning: Color(0xFFB45309),
    warningContainer: Color(0xFFFEF3C7),
    heroGradientStart: Color(0xFF0A5C41),
    heroGradientEnd: Color(0xFF138A62),
    onHero: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEDF2EE),
    cardBorder: Color(0xFFE3EBE6),
    subtleText: Color(0xFF52635B),
    chartPalette: [
      Color(0xFF0D9488),
      Color(0xFF2563EB),
      Color(0xFFEA580C),
      Color(0xFF7C3AED),
      Color(0xFFDB2777),
      Color(0xFFD97706),
    ],
  );

  static const DuwitkuColors dark = DuwitkuColors(
    income: Color(0xFF4ADE80),
    onIncome: Color(0xFF052E16),
    incomeContainer: Color(0xFF123B26),
    expense: Color(0xFFFB7185),
    onExpense: Color(0xFF4C0519),
    expenseContainer: Color(0xFF451822),
    warning: Color(0xFFFBBF24),
    warningContainer: Color(0xFF422A0B),
    heroGradientStart: Color(0xFF0B4F39),
    heroGradientEnd: Color(0xFF127452),
    onHero: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFF151D1A),
    surfaceMuted: Color(0xFF1C2722),
    cardBorder: Color(0xFF23302B),
    subtleText: Color(0xFF94A69E),
    chartPalette: [
      Color(0xFF2DD4BF),
      Color(0xFF60A5FA),
      Color(0xFFFB923C),
      Color(0xFFA78BFA),
      Color(0xFFF472B6),
      Color(0xFFFBBF24),
    ],
  );

  @override
  DuwitkuColors copyWith({
    Color? income,
    Color? onIncome,
    Color? incomeContainer,
    Color? expense,
    Color? onExpense,
    Color? expenseContainer,
    Color? warning,
    Color? warningContainer,
    Color? heroGradientStart,
    Color? heroGradientEnd,
    Color? onHero,
    Color? surfaceElevated,
    Color? surfaceMuted,
    Color? cardBorder,
    Color? subtleText,
    List<Color>? chartPalette,
  }) {
    return DuwitkuColors(
      income: income ?? this.income,
      onIncome: onIncome ?? this.onIncome,
      incomeContainer: incomeContainer ?? this.incomeContainer,
      expense: expense ?? this.expense,
      onExpense: onExpense ?? this.onExpense,
      expenseContainer: expenseContainer ?? this.expenseContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      heroGradientStart: heroGradientStart ?? this.heroGradientStart,
      heroGradientEnd: heroGradientEnd ?? this.heroGradientEnd,
      onHero: onHero ?? this.onHero,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      cardBorder: cardBorder ?? this.cardBorder,
      subtleText: subtleText ?? this.subtleText,
      chartPalette: chartPalette ?? this.chartPalette,
    );
  }

  @override
  DuwitkuColors lerp(covariant ThemeExtension<DuwitkuColors>? other, double t) {
    if (other is! DuwitkuColors) return this;
    final paletteLength = chartPalette.length;
    final lerpedPalette = List<Color>.generate(
      paletteLength,
      (i) => Color.lerp(
        chartPalette[i],
        other.chartPalette[i % other.chartPalette.length],
        t,
      )!,
    );
    return DuwitkuColors(
      income: Color.lerp(income, other.income, t)!,
      onIncome: Color.lerp(onIncome, other.onIncome, t)!,
      incomeContainer: Color.lerp(incomeContainer, other.incomeContainer, t)!,
      expense: Color.lerp(expense, other.expense, t)!,
      onExpense: Color.lerp(onExpense, other.onExpense, t)!,
      expenseContainer: Color.lerp(
        expenseContainer,
        other.expenseContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      heroGradientStart: Color.lerp(
        heroGradientStart,
        other.heroGradientStart,
        t,
      )!,
      heroGradientEnd: Color.lerp(heroGradientEnd, other.heroGradientEnd, t)!,
      onHero: Color.lerp(onHero, other.onHero, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      subtleText: Color.lerp(subtleText, other.subtleText, t)!,
      chartPalette: lerpedPalette,
    );
  }
}

/// Akses ringkas token [DuwitkuColors] dari [BuildContext].
extension DuwitkuColorsContext on BuildContext {
  DuwitkuColors get duwitkuColors =>
      Theme.of(this).extension<DuwitkuColors>() ?? DuwitkuColors.light;
}
