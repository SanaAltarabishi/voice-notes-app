import 'package:flutter/material.dart';

class AppTextStyles {
  AppTextStyles._();

  static String appFont = 'Tajawal';
  static TextStyle regular({
    double fontSize = 16,
    Color color = Colors.black,
    TextDecoration? textDecoration,
  }) {
    return TextStyle(
      fontFamily: appFont,
      fontSize: fontSize,
      color: color,
      fontWeight: FontWeight.w400,
      decoration: textDecoration,
    );
  }
  //______________________

  static TextStyle medium({
    double fontSize = 16,
    double? height,
    Color color = Colors.black,
    TextDecoration? textDecoration,
  }) {
    return TextStyle(
      fontFamily: appFont,
      fontSize: fontSize,
      color: color,
      fontWeight: FontWeight.w500,
      decoration: textDecoration,
      height: height,
    );
  }

  //______________________
  static TextStyle bold({
    double fontSize = 16,
    Color color = Colors.black,
    TextDecoration? textDecoration,
  }) {
    return TextStyle(
      fontFamily: appFont,
      fontSize: fontSize,
      color: color,
      fontWeight: FontWeight.w700,
      decoration: textDecoration,
    );
  }
}
