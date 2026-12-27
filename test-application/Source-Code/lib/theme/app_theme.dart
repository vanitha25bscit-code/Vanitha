import 'package:material_ui/material_ui.dart';

/// Semantic and brand color tokens extending Material 3 [ColorScheme] for
/// CalloraLang's Milk Chocolate (Light) and Dark Chocolate (Dark) theme.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.deepPurple,
    required this.royalBlue,
    required this.violet,
    required this.teal,
    required this.coral,
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.infoContainer,
    required this.coralContainer,
    required this.violetContainer,
    required this.callerBubble,
    required this.callerBubbleBorder,
    required this.learnerBubble,
    required this.learnerBubbleBorder,
    required this.cardBorder,
    required this.shadowColor,
    required this.subtleSurface,
    required this.textMuted,
    required this.pageGradientTop,
    required this.pageGradientBottom,
    required this.heroGradientStart,
    required this.heroGradientMid,
    required this.heroGradientEnd,
    required this.practiceGradientStart,
    required this.practiceGradientMid,
    required this.practiceGradientEnd,
  });

  // Legacy token names preserved for compatibility and mapped cleanly to the
  // Milk Chocolate & Dark Chocolate palette.
  final Color deepPurple; // Deep Dark Chocolate
  final Color royalBlue; // Rich Cocoa / Milk Chocolate primary accent
  final Color violet; // Roasted Mocha / Warm Bronze accent
  final Color teal; // Warm Sage / Positive feedback accent
  final Color coral; // Spiced Cinnamon / Error & bookmark accent
  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color infoContainer;
  final Color coralContainer;
  final Color violetContainer;
  final Color callerBubble;
  final Color callerBubbleBorder;
  final Color learnerBubble;
  final Color learnerBubbleBorder;
  final Color cardBorder;
  final Color shadowColor;
  final Color subtleSurface;
  final Color textMuted;
  final Color pageGradientTop;
  final Color pageGradientBottom;
  final Color heroGradientStart;
  final Color heroGradientMid;
  final Color heroGradientEnd;
  final Color practiceGradientStart;
  final Color practiceGradientMid;
  final Color practiceGradientEnd;

  // Chocolate-named semantic aliases for new screens.
  Color get darkChocolate => deepPurple;
  Color get milkChocolate => royalBlue;
  Color get caramel => violet;
  Color get creamSurface => subtleSurface;
  Color get cinnamon => coral;

  LinearGradient get heroGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [heroGradientStart, heroGradientMid],
      );

  LinearGradient get practiceGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [practiceGradientStart, practiceGradientMid],
      );

  LinearGradient get progressGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [heroGradientStart, heroGradientMid],
      );

  LinearGradient get topicsGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [heroGradientStart, heroGradientMid],
      );

  LinearGradient get authGradient => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2B1810), Color(0xFF3A2116)],
      );

  LinearGradient get pageBackgroundGradient => LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [pageGradientBottom, pageGradientBottom],
      );

  Color accentForCategory(String categoryKey) {
    return switch (categoryKey) {
      'greetings' => royalBlue,
      'appointments' => teal,
      'workplace' => violet,
      'followups' => coral,
      'interview' => darkChocolate,
      'office' => royalBlue,
      'telephone' => violet,
      'shopping' => coral,
      'college' => teal,
      'daily' => milkChocolate,
      _ => royalBlue,
    };
  }

  Color containerForCategory(String categoryKey) {
    return switch (categoryKey) {
      'greetings' => infoContainer,
      'appointments' => successContainer,
      'workplace' => violetContainer,
      'followups' => coralContainer,
      'interview' => infoContainer,
      'office' => violetContainer,
      'telephone' => infoContainer,
      'shopping' => coralContainer,
      'college' => successContainer,
      'daily' => warningContainer,
      _ => infoContainer,
    };
  }

  Color accentForDifficulty(String difficulty) {
    return switch (difficulty.toLowerCase()) {
      'beginner' => teal,
      'intermediate' => royalBlue,
      'advanced' => coral,
      _ => violet,
    };
  }

  Color containerForDifficulty(String difficulty) {
    return switch (difficulty.toLowerCase()) {
      'beginner' => successContainer,
      'intermediate' => infoContainer,
      'advanced' => coralContainer,
      _ => violetContainer,
    };
  }

  Color accentForScore(double score) {
    if (score >= 0.8) return teal;
    if (score >= 0.5) return royalBlue;
    return coral;
  }

  /// Milk Chocolate & Warm Cream palette (Light Mode).
  static const AppSemanticColors light = AppSemanticColors(
    deepPurple: Color(0xFF3A2013), // Deep Dark Chocolate
    royalBlue: Color(0xFF5C3420), // Rich Milk Chocolate
    violet: Color(0xFF9C6644), // Warm Caramel
    teal: Color(0xFF2E6F52), // Crisp Sage Green (positive feedback)
    coral: Color(0xFFB34B3E), // Soft Terracotta / Error & bookmark
    success: Color(0xFF2E6F52),
    onSuccess: Color(0xFFFFFFFF),
    successContainer: Color(0xFFE4F1EA),
    warning: Color(0xFF995B27),
    warningContainer: Color(0xFFF6E8DA),
    infoContainer: Color(0xFFF2E6DA),
    coralContainer: Color(0xFFF9E5E1),
    violetContainer: Color(0xFFF4E9DE),
    callerBubble: Color(0xFFF4ECE4),
    callerBubbleBorder: Color(0xFFE3D6C8),
    learnerBubble: Color(0xFFE7F2EC),
    learnerBubbleBorder: Color(0xFFC5DDD0),
    cardBorder: Color(0xFFE6DBD0),
    shadowColor: Color(0xFF2B1810),
    subtleSurface: Color(0xFFF6F0E9),
    textMuted: Color(0xFF6E5849),
    pageGradientTop: Color(0xFFFAF7F3),
    pageGradientBottom: Color(0xFFFAF7F3),
    heroGradientStart: Color(0xFF3A2013),
    heroGradientMid: Color(0xFF4D2B1A),
    heroGradientEnd: Color(0xFF5C3420),
    practiceGradientStart: Color(0xFF3A2013),
    practiceGradientMid: Color(0xFF4D2B1A),
    practiceGradientEnd: Color(0xFF6B3E26),
  );

  /// Velvet Dark Chocolate & Espresso palette (Dark Mode).
  static const AppSemanticColors dark = AppSemanticColors(
    deepPurple: Color(0xFF4E3020),
    royalBlue: Color(0xFFE4B992), // Warm Milk Chocolate Cream
    violet: Color(0xFFCC986E), // Caramel Bronze
    teal: Color(0xFF7BC098), // Soft Sage
    coral: Color(0xFFE69181), // Warm Terracotta
    success: Color(0xFF7BC098),
    onSuccess: Color(0xFF102A1C),
    successContainer: Color(0xFF1B3325),
    warning: Color(0xFFE3B17B),
    warningContainer: Color(0xFF3D2818),
    infoContainer: Color(0xFF352419),
    coralContainer: Color(0xFF42231D),
    violetContainer: Color(0xFF322217),
    callerBubble: Color(0xFF2B1E16),
    callerBubbleBorder: Color(0xFF463327),
    learnerBubble: Color(0xFF1E2F24),
    learnerBubbleBorder: Color(0xFF324D3C),
    cardBorder: Color(0xFF3A2B22),
    shadowColor: Color(0xFF0A0503),
    subtleSurface: Color(0xFF281D16),
    textMuted: Color(0xFFC4AC99),
    pageGradientTop: Color(0xFF16100C),
    pageGradientBottom: Color(0xFF16100C),
    heroGradientStart: Color(0xFF2B1910),
    heroGradientMid: Color(0xFF3A2317),
    heroGradientEnd: Color(0xFF4C2E1E),
    practiceGradientStart: Color(0xFF2B1910),
    practiceGradientMid: Color(0xFF3A2317),
    practiceGradientEnd: Color(0xFF4C2E1E),
  );

  @override
  AppSemanticColors copyWith({
    Color? deepPurple,
    Color? royalBlue,
    Color? violet,
    Color? teal,
    Color? coral,
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
    Color? infoContainer,
    Color? coralContainer,
    Color? violetContainer,
    Color? callerBubble,
    Color? callerBubbleBorder,
    Color? learnerBubble,
    Color? learnerBubbleBorder,
    Color? cardBorder,
    Color? shadowColor,
    Color? subtleSurface,
    Color? textMuted,
    Color? pageGradientTop,
    Color? pageGradientBottom,
    Color? heroGradientStart,
    Color? heroGradientMid,
    Color? heroGradientEnd,
    Color? practiceGradientStart,
    Color? practiceGradientMid,
    Color? practiceGradientEnd,
  }) {
    return AppSemanticColors(
      deepPurple: deepPurple ?? this.deepPurple,
      royalBlue: royalBlue ?? this.royalBlue,
      violet: violet ?? this.violet,
      teal: teal ?? this.teal,
      coral: coral ?? this.coral,
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      infoContainer: infoContainer ?? this.infoContainer,
      coralContainer: coralContainer ?? this.coralContainer,
      violetContainer: violetContainer ?? this.violetContainer,
      callerBubble: callerBubble ?? this.callerBubble,
      callerBubbleBorder: callerBubbleBorder ?? this.callerBubbleBorder,
      learnerBubble: learnerBubble ?? this.learnerBubble,
      learnerBubbleBorder: learnerBubbleBorder ?? this.learnerBubbleBorder,
      cardBorder: cardBorder ?? this.cardBorder,
      shadowColor: shadowColor ?? this.shadowColor,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      textMuted: textMuted ?? this.textMuted,
      pageGradientTop: pageGradientTop ?? this.pageGradientTop,
      pageGradientBottom: pageGradientBottom ?? this.pageGradientBottom,
      heroGradientStart: heroGradientStart ?? this.heroGradientStart,
      heroGradientMid: heroGradientMid ?? this.heroGradientMid,
      heroGradientEnd: heroGradientEnd ?? this.heroGradientEnd,
      practiceGradientStart:
          practiceGradientStart ?? this.practiceGradientStart,
      practiceGradientMid: practiceGradientMid ?? this.practiceGradientMid,
      practiceGradientEnd: practiceGradientEnd ?? this.practiceGradientEnd,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      deepPurple: Color.lerp(deepPurple, other.deepPurple, t)!,
      royalBlue: Color.lerp(royalBlue, other.royalBlue, t)!,
      violet: Color.lerp(violet, other.violet, t)!,
      teal: Color.lerp(teal, other.teal, t)!,
      coral: Color.lerp(coral, other.coral, t)!,
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      coralContainer: Color.lerp(coralContainer, other.coralContainer, t)!,
      violetContainer: Color.lerp(violetContainer, other.violetContainer, t)!,
      callerBubble: Color.lerp(callerBubble, other.callerBubble, t)!,
      callerBubbleBorder:
          Color.lerp(callerBubbleBorder, other.callerBubbleBorder, t)!,
      learnerBubble: Color.lerp(learnerBubble, other.learnerBubble, t)!,
      learnerBubbleBorder:
          Color.lerp(learnerBubbleBorder, other.learnerBubbleBorder, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      pageGradientTop: Color.lerp(pageGradientTop, other.pageGradientTop, t)!,
      pageGradientBottom:
          Color.lerp(pageGradientBottom, other.pageGradientBottom, t)!,
      heroGradientStart:
          Color.lerp(heroGradientStart, other.heroGradientStart, t)!,
      heroGradientMid: Color.lerp(heroGradientMid, other.heroGradientMid, t)!,
      heroGradientEnd: Color.lerp(heroGradientEnd, other.heroGradientEnd, t)!,
      practiceGradientStart:
          Color.lerp(practiceGradientStart, other.practiceGradientStart, t)!,
      practiceGradientMid:
          Color.lerp(practiceGradientMid, other.practiceGradientMid, t)!,
      practiceGradientEnd:
          Color.lerp(practiceGradientEnd, other.practiceGradientEnd, t)!,
    );
  }
}

/// Material 3 Milk Chocolate (light) and Dark Chocolate (dark) themes.
abstract final class AppTheme {
  static const Color seedColor = Color(0xFF6B3E26);

  static ThemeData get lightTheme => _buildTheme(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.light,
          primary: const Color(0xFF5A321D),
          onPrimary: Colors.white,
          primaryContainer: const Color(0xFFEFE0D1),
          onPrimaryContainer: const Color(0xFF2D160B),
          secondary: const Color(0xFF8C5A3B),
          onSecondary: Colors.white,
          secondaryContainer: const Color(0xFFF3E4D5),
          onSecondaryContainer: const Color(0xFF3E2212),
          tertiary: const Color(0xFF3C6E52),
          onTertiary: Colors.white,
          tertiaryContainer: const Color(0xFFE3EFE7),
          onTertiaryContainer: const Color(0xFF173625),
          error: const Color(0xFFA84A3A),
          errorContainer: const Color(0xFFF8E3DE),
          onErrorContainer: const Color(0xFF5D1D14),
          surface: const Color(0xFFFFFFFF),
          onSurface: const Color(0xFF26160D),
          onSurfaceVariant: const Color(0xFF6D5545),
          outline: const Color(0xFFCBB6A3),
          outlineVariant: const Color(0xFFE4D5C6),
        ),
        semanticColors: AppSemanticColors.light,
      );

  static ThemeData get darkTheme => _buildTheme(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
          primary: const Color(0xFFE0B48C),
          onPrimary: const Color(0xFF2B160B),
          primaryContainer: const Color(0xFF472A1A),
          onPrimaryContainer: const Color(0xFFF6E6D6),
          secondary: const Color(0xFFC99368),
          onSecondary: const Color(0xFF26140A),
          secondaryContainer: const Color(0xFF3D2517),
          onSecondaryContainer: const Color(0xFFF0D7C0),
          tertiary: const Color(0xFF78B793),
          onTertiary: const Color(0xFF102B1C),
          tertiaryContainer: const Color(0xFF1C3527),
          onTertiaryContainer: const Color(0xFFD7EEE0),
          error: const Color(0xFFE48C7C),
          errorContainer: const Color(0xFF45221C),
          onErrorContainer: const Color(0xFFFFDAD3),
          surface: const Color(0xFF23160F),
          onSurface: const Color(0xFFF7EFE7),
          onSurfaceVariant: const Color(0xFFC7AD99),
          outline: const Color(0xFF5E4332),
          outlineVariant: const Color(0xFF3F2B1E),
        ),
        semanticColors: AppSemanticColors.dark,
      );

  static TextTheme _buildTextTheme(Color onSurface, Color muted) {
    return TextTheme(
      displaySmall: TextStyle(
        fontSize: 36,
        fontWeight: FontWeight.w800,
        letterSpacing: -1.0,
        height: 1.08,
        color: onSurface,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.55,
        height: 1.16,
        color: onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: 22.5,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.4,
        height: 1.2,
        color: onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 19.5,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.26,
        color: onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.18,
        height: 1.32,
        color: onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.08,
        height: 1.35,
        color: onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: 13.75,
        fontWeight: FontWeight.w400,
        height: 1.48,
        color: onSurface,
      ),
      bodySmall: TextStyle(
        fontSize: 12.25,
        fontWeight: FontWeight.w400,
        height: 1.42,
        color: muted,
      ),
      labelLarge: TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.05,
        color: onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.12,
        color: muted,
      ),
      labelSmall: TextStyle(
        fontSize: 10.5,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.85,
        color: muted,
      ),
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required AppSemanticColors semanticColors,
  }) {
    final isLight = colorScheme.brightness == Brightness.light;
    final scaffoldBackground = semanticColors.pageGradientBottom;
    final cardBackground = colorScheme.surface;
    final textTheme = _buildTextTheme(
      colorScheme.onSurface,
      semanticColors.textMuted,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: scaffoldBackground,
      extensions: [semanticColors],
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _NoTransitionsBuilder(),
          TargetPlatform.iOS: _NoTransitionsBuilder(),
          TargetPlatform.linux: _NoTransitionsBuilder(),
          TargetPlatform.macOS: _NoTransitionsBuilder(),
          TargetPlatform.windows: _NoTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: cardBackground,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          letterSpacing: -0.28,
          fontWeight: FontWeight.w800,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: cardBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: semanticColors.cardBorder),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: semanticColors.cardBorder,
        thickness: 1,
        space: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 74,
        elevation: 0,
        backgroundColor: cardBackground,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colorScheme.primaryContainer,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: selected ? colorScheme.primary : semanticColors.textMuted,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            letterSpacing: 0.1,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? colorScheme.primary : semanticColors.textMuted,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: semanticColors.subtleSurface,
        selectedColor: colorScheme.primaryContainer,
        labelStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: semanticColors.cardBorder),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          side: WidgetStatePropertyAll(
            BorderSide(color: semanticColors.cardBorder),
          ),
          textStyle: WidgetStatePropertyAll(
            textTheme.labelLarge?.copyWith(fontSize: 13),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          ),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return colorScheme.primaryContainer;
            }
            return semanticColors.subtleSurface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return colorScheme.primary;
            }
            return colorScheme.onSurfaceVariant;
          }),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14.5,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
          side: BorderSide(color: semanticColors.cardBorder, width: 1.25),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14.5,
            letterSpacing: 0.05,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: cardBackground,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: semanticColors.textMuted.withValues(alpha: 0.78),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: semanticColors.cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: semanticColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: semanticColors.cardBorder),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isLight
            ? const Color(0xFF341C10)
            : const Color(0xFFEBD6C2),
        contentTextStyle: TextStyle(
          color: isLight ? Colors.white : const Color(0xFF23130A),
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

class _NoTransitionsBuilder extends PageTransitionsBuilder {
  const _NoTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}

extension AppThemeContext on BuildContext {
  AppSemanticColors get semanticColors =>
      Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.light;
}
