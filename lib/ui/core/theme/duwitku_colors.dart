import 'package:flutter/material.dart';

/// Token warna semantik Duwitku v4 (WCAG AA) sebagai [ThemeExtension].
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
  final Color subtleText;
  final List<Color> chartPalette;

  static const DuwitkuColors light = DuwitkuColors(
    income: Color(0xFF15803D),
    onIncome: Color(0xFFFFFFFF),
    incomeContainer: Color(0xFFDCFCE7),
    expense: Color(0xFFB91C1C),
    onExpense: Color(0xFFFFFFFF),
    expenseContainer: Color(0xFFFEE2E2),
    warning: Color(0xFFB45309),
    warningContainer: Color(0xFFFEF3C7),
    heroGradientStart: Color(0xFF14894E),
    heroGradientEnd: Color(0xFF1FA662),
    onHero: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFFFFFFF),
    subtleText: Color(0xFF4B5563),
    chartPalette: [
      Color(0xFF16A34A),
      Color(0xFF2563EB),
      Color(0xFFD97706),
      Color(0xFF7C3AED),
      Color(0xFFDB2777),
      Color(0xFF0891B2),
    ],
  );

  static const DuwitkuColors dark = DuwitkuColors(
    income: Color(0xFF4ADE80),
    onIncome: Color(0xFF052E16),
    incomeContainer: Color(0xFF14532D),
    expense: Color(0xFFF87171),
    onExpense: Color(0xFF450A0A),
    expenseContainer: Color(0xFF7F1D1D),
    warning: Color(0xFFFBBF24),
    warningContainer: Color(0xFF78350F),
    heroGradientStart: Color(0xFF0F5132),
    heroGradientEnd: Color(0xFF157347),
    onHero: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFF1E2421),
    subtleText: Color(0xFF9CA3AF),
    chartPalette: [
      Color(0xFF4ADE80),
      Color(0xFF60A5FA),
      Color(0xFFFBBF24),
      Color(0xFFA78BFA),
      Color(0xFFF472B6),
      Color(0xFF22D3EE),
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
