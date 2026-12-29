import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';

class LoginBrandPanel extends StatelessWidget {
  final bool compact;

  const LoginBrandPanel({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(compact ? 22.w : 28.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20.r),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.c0B2420, AppColors.c0F172A, AppColors.c0B1220],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36.w,
                    height: 36.w,
                    decoration: BoxDecoration(
                      color: AppColors.c1E293B.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(
                        color: AppColors.cFFFFFF.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Icon(
                      Icons.layers_outlined,
                      color: AppColors.cFFFFFF,
                      size: 19.sp,
                    ),
                  ),
                  UIHelper.horizontalSpace(10.w),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: 'Mile',
                          style: TextFontStyle.textStyle18cFFFFFFUrbanist700,
                        ),
                        TextSpan(
                          text: 'Pay',
                          style: TextFontStyle.textStyle18cFFFFFFUrbanist700
                              .copyWith(color: AppColors.c10B981),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              UIHelper.verticalSpace(compact ? 18.h : 28.h),
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: 'Track projects,\npayments & dues\n',
                      style: compact
                          ? TextFontStyle.textStyle26c0F172AAnekBangla700
                                .copyWith(color: AppColors.cFFFFFF)
                          : TextFontStyle.textStyle28cFFFFFFAnekBangla700,
                    ),
                    TextSpan(
                      text: 'effortlessly.',
                      style: compact
                          ? TextFontStyle.textStyle26c0F766EAnekBangla700
                                .copyWith(color: AppColors.c10B981)
                          : TextFontStyle.textStyle28c10B981AnekBangla700,
                    ),
                  ],
                ),
              ),
              UIHelper.verticalSpace(12.h),
              Text(
                'প্রজেক্টের অগ্রগতি, কিস্তির হিসাব, ক্লায়েন্ট ফলো-আপ ও মিটিং শিডিউল — সবকিছু একদম গোছানো এক জায়গায়।',
                style: TextFontStyle.textStyle13c94A3B8AnekBangla400,
              ),
            ],
          ),
          UIHelper.verticalSpace(compact ? 18.h : 28.h),
          Column(
            children: [
              const LoginFeaturePill(
                icon: Icons.bar_chart_rounded,
                iconColor: AppColors.c10B981,
                label: 'Projects & Task Progress',
              ),
              UIHelper.verticalSpace(10.h),
              const LoginFeaturePill(
                icon: Icons.account_balance_wallet_outlined,
                iconColor: AppColors.cF59E0B,
                label: 'Installments & Expense Log',
              ),
              UIHelper.verticalSpace(10.h),
              const LoginFeaturePill(
                icon: Icons.event_outlined,
                iconColor: AppColors.c1E90FF,
                label: 'Meetings & WhatsApp Alerts',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LoginFeaturePill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;

  const LoginFeaturePill({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.cFFFFFF.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.cFFFFFF.withValues(alpha: 0.12)),
      ),
      child: Row(
        children: [
          Container(
            width: 30.w,
            height: 30.w,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(9.r),
            ),
            child: Icon(icon, color: iconColor, size: 16.sp),
          ),
          UIHelper.horizontalSpace(12.w),
          Expanded(
            child: Text(
              label,
              style: TextFontStyle.textStyle13cFFFFFFAnekBangla500,
            ),
          ),
        ],
      ),
    );
  }
}
