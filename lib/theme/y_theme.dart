import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class YTheme {
  // ── Brand Palette ─────────────────────────────────────
  static const Color red       = Color(0xFFE30613);
  static const Color redDark   = Color(0xFF9E0009);
  static const Color redLight  = Color(0xFFFF4D56);

  // ── Neutrals ──────────────────────────────────────────
  static const Color ink       = Color(0xFF111318); // headings
  static const Color inkMid    = Color(0xFF44474F); // body
  static const Color inkSoft   = Color(0xFF74777F); // captions
  static const Color inkFaint  = Color(0xFFABADB5); // placeholders

  // ── Surfaces ──────────────────────────────────────────
  static const Color white     = Color(0xFFFFFFFF);
  static const Color surface   = Color(0xFFF8F9FC); // page bg
  static const Color card      = Color(0xFFFFFFFF);
  static const Color divider   = Color(0xFFE4E6EE);

  // ── Semantic ──────────────────────────────────────────
  static const Color success   = Color(0xFF1DB954);
  static const Color warning   = Color(0xFFFF8C00);
  static const Color danger    = Color(0xFFE30613);
  static const Color info      = Color(0xFF0D6EFD);

  // ── Legacy aliases (keep backward compat) ─────────────
  static const Color textPrimary   = ink;
  static const Color textSecondary = inkMid;
  static const Color textTertiary  = inkSoft;
  static const Color border        = divider;
  static const Color lightGrey     = surface;
  static const Color pageBg        = surface;
  static const Color cardBg        = card;
  static const Color black         = ink;

  // ── Typography Scale ──────────────────────────────────
  // Display: Inter for headings (clean, professional, modern)
  // Body: Inter for body text
  static TextStyle display(double size, {FontWeight w = FontWeight.w700, Color? color}) =>
      GoogleFonts.inter(fontSize: size, fontWeight: w, color: color ?? ink,
          letterSpacing: size > 20 ? -0.5 : -0.2, height: 1.2);

  static TextStyle body(double size, {FontWeight w = FontWeight.w400, Color? color}) =>
      GoogleFonts.inter(fontSize: size, fontWeight: w, color: color ?? inkMid,
          letterSpacing: 0, height: 1.5);

  static TextStyle label(double size, {FontWeight w = FontWeight.w500, Color? color}) =>
      GoogleFonts.inter(fontSize: size, fontWeight: w, color: color ?? inkSoft,
          letterSpacing: 0.1);

  static TextStyle mono(double size, {Color? color}) =>
      GoogleFonts.jetBrainsMono(fontSize: size, color: color ?? ink,
          letterSpacing: 0.5);

  // ── Theme ─────────────────────────────────────────────
  static ThemeData get theme {
    final base = ThemeData(useMaterial3: true);
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: red, primary: red, surface: white,
      ),
      scaffoldBackgroundColor: surface,
      textTheme: GoogleFonts.interTextTheme(base.textTheme).copyWith(
        displayLarge:  GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w800, color: ink, letterSpacing: -0.8),
        displayMedium: GoogleFonts.inter(fontSize: 26, fontWeight: FontWeight.w700, color: ink, letterSpacing: -0.5),
        displaySmall:  GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w700, color: ink, letterSpacing: -0.3),
        headlineLarge: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w700, color: ink, letterSpacing: -0.3),
        headlineMedium:GoogleFonts.inter(fontSize: 17, fontWeight: FontWeight.w600, color: ink, letterSpacing: -0.2),
        headlineSmall: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: ink),
        titleLarge:    GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: ink),
        titleMedium:   GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: ink),
        titleSmall:    GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: inkMid),
        bodyLarge:     GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400, color: inkMid),
        bodyMedium:    GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, color: inkMid),
        bodySmall:     GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: inkSoft),
        labelLarge:    GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: ink),
        labelMedium:   GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, color: inkSoft, letterSpacing: 0.4),
        labelSmall:    GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600, color: inkFaint, letterSpacing: 0.5),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: white,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
        centerTitle: false,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
        ),
        titleTextStyle: GoogleFonts.inter(
          fontSize: 17, fontWeight: FontWeight.w600, color: ink, letterSpacing: -0.2),
        iconTheme: IconThemeData(color: ink, size: 22),
        actionsIconTheme: IconThemeData(color: ink, size: 22),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: divider, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: red,
          foregroundColor: white,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          side: BorderSide(color: divider, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: red,
          textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: divider, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: divider, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: red, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: danger, width: 1),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        labelStyle: GoogleFonts.inter(color: inkSoft, fontSize: 13, fontWeight: FontWeight.w400),
        hintStyle: GoogleFonts.inter(color: inkFaint, fontSize: 13),
        floatingLabelStyle: GoogleFonts.inter(color: red, fontSize: 12, fontWeight: FontWeight.w500),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? red : null),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        side: BorderSide(color: divider, width: 1.5),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: red.withOpacity(0.1),
        labelStyle: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500),
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: divider),
        ),
      ),
      dividerTheme: DividerThemeData(color: divider, thickness: 1, space: 1),
      listTileTheme: ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        titleTextStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: ink),
        subtitleTextStyle: GoogleFonts.inter(fontSize: 12, color: inkSoft),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: white,
        indicatorColor: red.withOpacity(0.1),
        labelTextStyle: WidgetStateProperty.all(
            GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w500)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: white,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        contentTextStyle: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: white),
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────
Color statusColor(String? s) {
  switch (s) {
    case 'Conforme': return YTheme.success;
    case 'Sous réserve': return YTheme.warning;
    case 'Non conforme': return YTheme.danger;
    default: return YTheme.inkFaint;
  }
}
String statusLabel(String? s) => s ?? 'Non inspecté';
