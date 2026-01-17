import 'package:flutter/material.dart';
import 'package:aezakmi/core/widget/app_colors.dart';

class AppTextStyles {
  static TextStyle regular({Color? color, double? fontSize, FontWeight? fontWeight}) => TextStyle(
    fontSize: fontSize ?? 12,
    color: color ?? AppColors.inputBorder,
    fontWeight: fontWeight ?? FontWeight.w400,
  );

  static TextStyle bold({Color? color, double? fontSize, FontWeight? fontWeight}) => TextStyle(
    fontSize: fontSize ?? 14,
    fontWeight: fontWeight ?? FontWeight.w400,
    color: color ?? AppColors.inputBorder,
  );

  static TextStyle inputHint({Color? color, double? fontSize, FontWeight? fontWeight}) => TextStyle(
    color: color ?? AppColors.inputBorder,
    fontSize: fontSize ?? 14,
    fontWeight: fontWeight ?? FontWeight.w400,
  );
}