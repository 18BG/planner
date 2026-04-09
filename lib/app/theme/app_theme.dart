import 'package:flutter/material.dart';

final class AppTheme {
  AppTheme._();

  static const Color _black = Color(0xFF000000);
  static const Color _white = Color(0xFFFFFFFF);
  static const Color _gray950 = Color(0xFF0F0F0F);
  static const Color _gray900 = Color(0xFF171717);
  static const Color _gray800 = Color(0xFF262626);
  static const Color _gray700 = Color(0xFF404040);
  static const Color _gray600 = Color(0xFF525252);
  static const Color _gray500 = Color(0xFF737373);
  static const Color _gray300 = Color(0xFFD4D4D4);
  static const Color _gray200 = Color(0xFFE5E5E5);
  static const Color _gray100 = Color(0xFFF5F5F5);
  static const Color _gray50 = Color(0xFFFAFAFA);

  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: _black,
      onPrimary: _white,
      secondary: _gray800,
      onSecondary: _white,
      error: _black,
      onError: _white,
      surface: _white,
      onSurface: _black,
    );

    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: _gray50,
      canvasColor: _gray50,
      splashFactory: InkRipple.splashFactory,
      dividerColor: _gray200,
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        elevation: 0,
        centerTitle: false,
        backgroundColor: _gray50,
        foregroundColor: _black,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        titleTextStyle: TextStyle(
          color: _black,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
      ),
      cardTheme: CardThemeData(
        color: _white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: _gray200, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: _gray200,
        thickness: 1,
        space: 1,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: _white,
        selectedColor: _black,
        disabledColor: _gray100,
        secondarySelectedColor: _black,
        side: const BorderSide(color: _gray200),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        labelStyle: const TextStyle(color: _black, fontWeight: FontWeight.w600),
        secondaryLabelStyle: const TextStyle(
          color: _white,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _white,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        hintStyle: const TextStyle(
          color: _gray500,
          fontSize: 15,
          fontWeight: FontWeight.w400,
        ),
        labelStyle: const TextStyle(
          color: _gray700,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        helperStyle: const TextStyle(color: _gray500, fontSize: 12),
        errorStyle: const TextStyle(
          color: _black,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: _gray600,
        suffixIconColor: _gray600,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: _gray200, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: _gray200, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: _black, width: 1.3),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: _black, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: _black, width: 1.3),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          shadowColor: Colors.transparent,
          backgroundColor: _black,
          foregroundColor: _white,
          disabledBackgroundColor: _gray300,
          disabledForegroundColor: _gray600,
          minimumSize: const Size.fromHeight(54),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          elevation: 0,
          foregroundColor: _black,
          minimumSize: const Size.fromHeight(54),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          side: const BorderSide(color: _gray300, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: _black,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
      ),
      iconTheme: const IconThemeData(color: _black, size: 22),
      listTileTheme: const ListTileThemeData(
        iconColor: _black,
        textColor: _black,
        tileColor: Colors.transparent,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        minLeadingWidth: 24,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: _white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: _white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: _gray200),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: _gray950,
        contentTextStyle: const TextStyle(
          color: _white,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: _white,
        disabledActionTextColor: _gray300,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: _white,
        surfaceTintColor: Colors.transparent,
        indicatorColor: _gray100,
        iconTheme: WidgetStatePropertyAll(
          IconThemeData(color: _gray700, size: 22),
        ),
        labelTextStyle: WidgetStatePropertyAll(
          TextStyle(color: _black, fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: _black,
          fontSize: 48,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.4,
          height: 1.05,
        ),
        displayMedium: TextStyle(
          color: _black,
          fontSize: 40,
          fontWeight: FontWeight.w800,
          letterSpacing: -1.0,
          height: 1.08,
        ),
        displaySmall: TextStyle(
          color: _black,
          fontSize: 32,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
          height: 1.1,
        ),
        headlineLarge: TextStyle(
          color: _black,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
          height: 1.15,
        ),
        headlineMedium: TextStyle(
          color: _black,
          fontSize: 24,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.4,
          height: 1.2,
        ),
        headlineSmall: TextStyle(
          color: _black,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          height: 1.25,
        ),
        titleLarge: TextStyle(
          color: _black,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.3,
        ),
        titleMedium: TextStyle(
          color: _black,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          height: 1.35,
        ),
        titleSmall: TextStyle(
          color: _gray700,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 1.35,
        ),
        bodyLarge: TextStyle(
          color: _gray900,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          height: 1.45,
        ),
        bodyMedium: TextStyle(
          color: _gray900,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          height: 1.45,
        ),
        bodySmall: TextStyle(
          color: _gray600,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          height: 1.4,
        ),
        labelLarge: TextStyle(
          color: _black,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
        labelMedium: TextStyle(
          color: _gray700,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
        labelSmall: TextStyle(
          color: _gray500,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
      ),
    );
  }
}
