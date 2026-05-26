import 'package:flutter/material.dart';

class AppTheme {

  static final ColorScheme colorScheme = ColorScheme.fromSeed(
    seedColor: Colors.green[800]!,
    brightness: Brightness.light,
    primary: Colors.green,
  );

  static ThemeData get mainTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: 'Quicksand',
      textTheme: mainTextTheme,
      inputDecorationTheme: mainInputDecorationTheme,
      bottomNavigationBarTheme: mainBottomNavigationBarTheme,
      iconTheme: IconThemeData(color: colorScheme.primary),
      snackBarTheme: mainSnackBarTheme,
      cardTheme: mainCardTheme

    );
  }

  static TextTheme get mainTextTheme {
    return TextTheme(
      bodyLarge: TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.w600),
      bodyMedium: TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.w500),
      bodySmall: TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.w400),

      titleLarge: TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.w700),
      titleMedium: TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.w600),
      titleSmall: TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.w500),

      labelLarge: TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.w700),
      labelMedium: TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.w600),
      labelSmall: TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.w500),

      displayLarge: TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.w700),
      displayMedium: TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.w600),
      displaySmall: TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.w500),

      headlineLarge: TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.w700),
      headlineMedium: TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.w600),
      headlineSmall: TextStyle(color: colorScheme.onSurface, fontWeight: FontWeight.w500),

    );

  }

  static InputDecorationTheme get mainInputDecorationTheme {
    return InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: Colors.grey[300]!),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(color: colorScheme.primary, width: 2),
      ),

      floatingLabelStyle: MaterialStateTextStyle.resolveWith((Set<MaterialState> states) {
        Color labelColor;

        if (states.contains(MaterialState.error)) {
          labelColor = colorScheme.error;
        } else if (states.contains(MaterialState.focused)) {
          labelColor = colorScheme.primary;
        } else {
          labelColor = Colors.grey[600]!;
        }

        return TextStyle(
          color: labelColor,
          fontWeight: FontWeight.w600,
        );
      }),

      labelStyle: MaterialStateTextStyle.resolveWith((Set<MaterialState> states) {
        if (states.contains(MaterialState.error)) {
          return TextStyle(
              color: colorScheme.error,
              fontWeight: FontWeight.w600
          );
        }
        return TextStyle(
          color: Colors.grey[600],
          fontWeight: FontWeight.w600,
        );
      }),

      errorStyle: TextStyle(
        fontWeight: FontWeight.w600,
        color: colorScheme.error,
        fontSize: 12,
      ),

      prefixIconColor: MaterialStateColor.resolveWith((Set<MaterialState> states) {
        if (states.contains(MaterialState.error)) return colorScheme.error;
        if (states.contains(MaterialState.focused)) return colorScheme.primary;
        return Colors.grey;
      }),
    );
  }

  static CardThemeData get mainCardTheme {
    return CardThemeData(
      clipBehavior: Clip.antiAlias,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  static BottomNavigationBarThemeData get mainBottomNavigationBarTheme {
    return BottomNavigationBarThemeData(

    backgroundColor: Colors.transparent,
    elevation: 0,
    selectedItemColor: Colors.white,
    unselectedItemColor: Colors.white70,

    selectedLabelStyle: const TextStyle(
    fontWeight: FontWeight.w800,
    fontSize: 14,
    ),

    unselectedLabelStyle: const TextStyle(
    fontWeight: FontWeight.w600,
    fontSize: 12,
    ),

    type: BottomNavigationBarType.fixed,
    );
  }

  static SnackBarThemeData get mainSnackBarTheme {
    return SnackBarThemeData(
      backgroundColor: colorScheme.primary,
      contentTextStyle: TextStyle(
        fontFamily: 'Quicksand',
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: colorScheme.onPrimary
      ),
    );
  }

}