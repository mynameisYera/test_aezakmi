import 'package:aezakmi/core/widget/app_colors.dart';
import 'package:aezakmi/core/widget/text_styles.dart';
import 'package:flutter/material.dart';

class AppTextWidget extends StatelessWidget {
  final String title;
  final String hint;
  final TextEditingController? controller;
  final bool obscureText;
  final TextInputType keyboardType;
  final ValueChanged<String>? onChanged;

  const AppTextWidget({
    super.key,
    required this.title,
    required this.hint,
    this.controller,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: AppColors.inputBorder,
              width: 1,
            ),
            gradient: const LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                AppColors.inputGradientLeft,
                AppColors.inputGradientRight,
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.regular(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                obscureText: obscureText,
                keyboardType: keyboardType,
                onChanged: onChanged,
                style: AppTextStyles.bold(),
                cursorColor: AppColors.inputBorder,
                decoration: InputDecoration(
                  isDense: true,
                  hintText: hint,
                  hintStyle: AppTextStyles.inputHint(),
                  enabledBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: AppColors.inputBorder,
                    ),
                  ),
                  focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(
                      color: AppColors.inputBorder,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}