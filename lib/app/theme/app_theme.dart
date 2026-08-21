import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      fontFamily: 'Satoshi',
      textTheme: ThemeData.light().textTheme
          .apply(bodyColor: Colors.black, displayColor: Colors.black)
          .copyWith(bodyMedium: const TextStyle(fontWeight: FontWeight.w500)),
    );
  }
}
