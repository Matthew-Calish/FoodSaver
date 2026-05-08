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

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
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
            return TextStyle(color: colorScheme.error);
          }
          return TextStyle(color: Colors.grey[600]);
        }),

        prefixIconColor: MaterialStateColor.resolveWith((Set<MaterialState> states) {
          if (states.contains(MaterialState.error)) return colorScheme.error;
          if (states.contains(MaterialState.focused)) return colorScheme.primary;
          return Colors.grey;
        }),
      ),

      iconTheme: IconThemeData(color: colorScheme.primary),
      
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colorScheme.primary,
        contentTextStyle: TextStyle(
          fontSize: 18,
            fontWeight: FontWeight(800),
            color: colorScheme.onPrimary
        ),
      ),
    );
  }
}