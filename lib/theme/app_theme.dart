import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// FixIt design tokens — Ghana-rooted, vibrant, modern.
class FxColors {
  // Kente + flag family
  static const gold = Color(0xFFF6A800); // kente gold — primary
  static const goldDeep = Color(0xFFD98A00);
  static const forest = Color(0xFF0B6E4F); // deep green — secondary
  static const forestBright = Color(0xFF14936B);
  static const flagRed = Color(0xFFCE2029); // accent / alerts
  static const ink = Color(0xFF17130E); // near-black star
  static const cream = Color(0xFFFDF6E9); // light surface
  static const creamCard = Color(0xFFFFFDF7);
  static const clay = Color(0xFFB4532A); // earthy adinkra clay
  static const nightBase = Color(0xFF141009); // dark surface
  static const nightCard = Color(0xFF1F1910);
  static const success = Color(0xFF1E9E63);
}

class AppTheme {
  static TextTheme _text(Color body, Color display) {
    final base = GoogleFonts.manropeTextTheme();
    TextStyle d(double size, FontWeight w, {double? ls}) =>
        GoogleFonts.spaceGrotesk(fontSize: size, fontWeight: w, color: display, letterSpacing: ls);
    return base
        .apply(bodyColor: body, displayColor: body)
        .copyWith(
          displayLarge: d(34, FontWeight.w700),
          displayMedium: d(26, FontWeight.w700),
          displaySmall: d(20, FontWeight.w600),
          headlineMedium: d(17, FontWeight.w600),
          titleLarge: GoogleFonts.manrope(fontSize: 17, fontWeight: FontWeight.w700, color: body),
          labelLarge: GoogleFonts.manrope(fontSize: 14, fontWeight: FontWeight.w700, letterSpacing: .3),
        );
  }

  static ThemeData light() => _build(
        brightness: Brightness.light,
        scaffold: FxColors.cream,
        card: FxColors.creamCard,
        onSurface: FxColors.ink,
        outline: FxColors.ink.withOpacity(.10),
      );

  static ThemeData dark() => _build(
        brightness: Brightness.dark,
        scaffold: FxColors.nightBase,
        card: FxColors.nightCard,
        onSurface: const Color(0xFFF4EDE0),
        outline: Colors.white.withOpacity(.10),
      );

  static ThemeData _build({
    required Brightness brightness,
    required Color scaffold,
    required Color card,
    required Color onSurface,
    required Color outline,
  }) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: FxColors.gold,
      onPrimary: FxColors.ink,
      secondary: FxColors.forest,
      onSecondary: Colors.white,
      tertiary: FxColors.flagRed,
      onTertiary: Colors.white,
      error: FxColors.flagRed,
      onError: Colors.white,
      surface: card,
      onSurface: onSurface,
      outline: outline,
    );
    final text = _text(onSurface, onSurface);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffold,
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffold,
        foregroundColor: onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: text.displaySmall,
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: outline),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: FxColors.gold, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: FxColors.gold,
          foregroundColor: FxColors.ink,
          minimumSize: const Size.fromHeight(54),
          textStyle: text.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: onSurface,
          minimumSize: const Size.fromHeight(54),
          side: BorderSide(color: onSurface.withOpacity(.25), width: 1.4),
          textStyle: text.labelLarge,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: card,
        selectedColor: FxColors.gold,
        secondarySelectedColor: FxColors.gold,
        checkmarkColor: FxColors.ink,
        side: BorderSide(color: outline),
        labelStyle: text.bodyMedium,
        secondaryLabelStyle: text.bodyMedium?.copyWith(
            color: FxColors.ink, fontWeight: FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: card,
        indicatorColor: FxColors.gold,
        iconTheme: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? const IconThemeData(color: FxColors.ink)
                : IconThemeData(color: onSurface.withOpacity(.6))),
        labelTextStyle: WidgetStateProperty.resolveWith((states) =>
            states.contains(WidgetState.selected)
                ? text.bodySmall?.copyWith(fontWeight: FontWeight.w800)
                : text.bodySmall),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? FxColors.ink : null),
        trackColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? FxColors.gold : null),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) =>
            s.contains(WidgetState.selected) ? FxColors.forest : null),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: FxColors.forest),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: FxColors.ink,
        contentTextStyle: text.bodyMedium?.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
