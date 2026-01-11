import 'package:flutter/material.dart';

const primaryBlue = Color(0xFF0B3C91);
const accentBlue = Color(0xFF1E88E5);
const goldColor = Color(0xFFF5B400);
const lightBg = Color(0xFFF5F8FF);

final ThemeData appTheme = ThemeData(
  scaffoldBackgroundColor: lightBg,
  primaryColor: primaryBlue,
  appBarTheme: const AppBarTheme(
    backgroundColor: primaryBlue,
    foregroundColor: Colors.white,
    elevation: 0,
  ),
  textTheme: const TextTheme(
    titleLarge: TextStyle(fontWeight: FontWeight.bold),
  ),
  useMaterial3: true,
);
