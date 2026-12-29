import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/helpers/app_lang.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';

Future<void> showQuickAddSheet(
  BuildContext context, {
  required VoidCallback onAddProject,
  required VoidCallback onAddTransaction,
  required VoidCallback onAddMeeting,
  required VoidCallback onAddClient,
}) {
  return showModalBottomSheet(
    context: context,
    backgroundColor: Colors.transparent,
    builder: (ctx) => QuickAddSheet(
      onAddProject: () {
        Navigator.of(ctx).pop();
        onAddProject();
      },
      onAddTransaction: () {
        Navigator.of(ctx).pop();
        onAddTransaction();
      },
      onAddMeeting: () {
        Navigator.of(ctx).pop();
        onAddMeeting();
      },
      onAddClient: () {
        Navigator.of(ctx).pop();
        onAddClient();
      },
    ),
  );
}

class QuickAddSheet extends StatelessWidget {
  final VoidCallback onAddProject;
  final VoidCallback onAddTransaction;
  final VoidCallback onAddMeeting;
  final VoidCallback onAddClient;

  const QuickAddSheet({
    super.key,
    required this.onAddProject,
    required this.onAddTransaction,
    required this.onAddMeeting,
    required this.onAddClient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 28.h),
      decoration: BoxDecoration(
        color: AppColors.cFFFFFF,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 42.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.cD0D5DD,
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
          ),
          UIHelper.verticalSpace(14.h),
          Text(
            tr('Quick Add', 'দ্রুত যোগ করুন'),
            style: TextFontStyle.textStyle18c141A37Urbanist600,
          ),
          UIHelper.verticalSpace(14.h),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12.h,
            crossAxisSpacing: 12.w,
            childAspectRatio: 2.1,
            children: [
              QuickAddTile(
                icon: Icons.work_outline_rounded,
                label: tr('Project', 'প্রজেক্ট'),
                color: AppColors.c1E90FF,
                bgColor: AppColors.cEFF6FF,
                onTap: onAddProject,
              ),
              QuickAddTile(
                icon: Icons.receipt_long_outlined,
                label: tr('Transaction', 'লেনদেন'),
                color: AppColors.c10B981,
                bgColor: AppColors.cDCFCE7,
                onTap: onAddTransaction,
              ),
              QuickAddTile(
                icon: Icons.event_outlined,
                label: tr('Meeting', 'মিটিং'),
                color: AppColors.cAD46FF,
                bgColor: AppColors.cFAF5FF,
                onTap: onAddMeeting,
              ),
              QuickAddTile(
                icon: Icons.person_add_alt_1_outlined,
                label: tr('Client', 'ক্লায়েন্ট'),
                color: AppColors.cF59E0B,
                bgColor: AppColors.cFEFCE8,
                onTap: onAddClient,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class QuickAddTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color bgColor;
  final VoidCallback onTap;

  const QuickAddTile({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14.w),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 22.sp),
            UIHelper.horizontalSpace(10.w),
            Text(label, style: TextFontStyle.textStyle14c141A37Urbanist700),
          ],
        ),
      ),
    );
  }
}
