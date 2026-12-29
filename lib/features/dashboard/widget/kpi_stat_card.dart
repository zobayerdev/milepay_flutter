import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';

class KpiStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String? badgeText;
  final Color? badgeColor;
  final Color? badgeBgColor;
  final Color? borderColor;
  final Color? surfaceColor;

  const KpiStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    this.badgeText,
    this.badgeColor,
    this.badgeBgColor,
    this.borderColor,
    this.surfaceColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
      decoration: BoxDecoration(
        color: surfaceColor ?? AppColors.cFFFFFF,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(
          color: borderColor ?? const Color(0xFFE6ECEA),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.c0F172A.withValues(alpha: 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 34.w,
            height: 34.w,
            decoration: BoxDecoration(
              color: iconBgColor,
              borderRadius: BorderRadius.circular(11.r),
            ),
            child: Icon(icon, size: 17.sp, color: iconColor),
          ),
          UIHelper.horizontalSpace(10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.c6B7280,
                    height: 1.15,
                  ),
                ),
                UIHelper.verticalSpace(1.h),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    maxLines: 1,
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.c0F172A,
                      height: 1.15,
                    ),
                  ),
                ),
                if (badgeText != null && badgeText!.isNotEmpty) ...[
                  UIHelper.verticalSpace(3.h),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.w,
                      vertical: 1.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: badgeBgColor ?? AppColors.cECFDF5,
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      badgeText!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 9.5.sp,
                        fontWeight: FontWeight.w600,
                        color: badgeColor ?? AppColors.c0F766E,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
