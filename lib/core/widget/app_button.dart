import 'package:aezakmi/core/widget/app_colors.dart';
import 'package:aezakmi/core/widget/text_styles.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class AppButton extends StatefulWidget {
  const AppButton({super.key, required this.title, required this.onTap, this.color, this.textColor});
  final String title;
  final VoidCallback onTap;
  final Color? color;
  final Color? textColor;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onTap,
      child: Container(
        width: double.infinity,
        height: 50,
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 5),
        decoration: BoxDecoration(
          gradient: widget.color == null ? LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.pinkTop,
              AppColors.pinkBottom,
            ],
          ) : LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              widget.color!,
              widget.color!,
            ],
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Text(widget.title, style: AppTextStyles.bold(color: widget.textColor ?? AppColors.white, fontSize: 17, fontWeight: FontWeight.w500)),
        ),
      ),
    );
  }
}