import 'package:flutter/material.dart';

class AppColors {
  static const navy  = Color(0xFF0E1627);
  static const mauve = Color(0xFFBD8E89);
  static const pink  = Color(0xFFE5C5C1);
  static const prune = Color(0xFF7F6269);
  static const blush = Color(0xFFE4E1E0);
}

final ThemeData appTheme = ThemeData(
  //base colors
  primaryColor: AppColors.navy,
  scaffoldBackgroundColor: AppColors.blush,
  colorScheme: ColorScheme.light(
    primary: AppColors.navy,
    secondary: AppColors.mauve,
    surface: Colors.white,
  ),
  //fonts
  fontFamily: 'Montserrat',
  textTheme: const TextTheme(
    titleLarge: TextStyle(
      fontFamily: 'PlayfairDisplay',
      fontSize: 20,
      color: AppColors.navy,
    ),
    titleMedium: TextStyle(
      fontFamily: 'Montserrat',
      fontSize: 16,
      color: AppColors.prune,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      color: AppColors.navy,
    ),
  ),

  //AppBar
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.navy,
    elevation: 0,
    titleTextStyle: TextStyle(
      fontFamily: 'PlayfairDisplay',
      fontSize: 22,
      color: Colors.white,
    ),
    iconTheme: IconThemeData(color: Colors.white),
  ),

  //buttons
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.mauve,
      foregroundColor: Colors.white,
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.navy,
      textStyle: const TextStyle(fontSize: 14),
    ),
  ),

  //inputs
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    border: OutlineInputBorder(
      borderSide: BorderSide(color: AppColors.prune),
      borderRadius: BorderRadius.circular(8),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: AppColors.mauve, width: 2),
      borderRadius: BorderRadius.circular(8),
    ),
    hintStyle: TextStyle(color: AppColors.prune.withOpacity(0.6)),
  ),

  //bottom navigation
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: Colors.white,
    selectedItemColor: AppColors.navy,
    unselectedItemColor: AppColors.prune,
    showUnselectedLabels: false,
    elevation: 8,
  ),

  //ripple
  splashFactory: InkRipple.splashFactory,
);
