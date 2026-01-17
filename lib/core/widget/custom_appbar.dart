import 'package:aezakmi/core/gen/assets.dart';
import 'package:aezakmi/core/widget/app_colors.dart';
import 'package:aezakmi/core/widget/text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    required this.title,
    this.onLeadingTap,
    this.leadingAsset,
    this.leadingColor = AppColors.red,
    this.height = 120,
    this.actionWidget,
    this.actionWidgetColor = AppColors.grey,
  });

  final String title;
  final VoidCallback? onLeadingTap;
  final String? leadingAsset;
  final Color leadingColor;
  final double height;
  final Widget? actionWidget;
  final Color? actionWidgetColor;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        height: preferredSize.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xff604490).withOpacity(0.5),
              Color(0xff604490).withOpacity(0.5),


            ],
          ),
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(8),
            bottomRight: Radius.circular(8),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (onLeadingTap != null || leadingAsset != null)
                Positioned(
                  left: 16,
                  child: GestureDetector(
                    onTap: onLeadingTap,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      child: SvgPicture.asset(
                        leadingAsset ?? AppAssets.imagesLogin2,
                        width: 24,
                        height: 24,
                        colorFilter: ColorFilter.mode(
                          leadingColor,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                ),
              Text(
                title,
                style: AppTextStyles.bold(
                  color: AppColors.grey,
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (actionWidget != null)
                Positioned(
                  right: 16,
                  child: actionWidget!,
                ),
              if (actionWidgetColor != null)
                Positioned(
                  right: 16,
                  child: Container(
                    color: actionWidgetColor!,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
