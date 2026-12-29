import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/common_widgets/status_badge.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/features/projects/model/project_model.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';

class ProjectCard extends StatelessWidget {
  final ProjectModel project;
  final VoidCallback onTap;

  const ProjectCard({super.key, required this.project, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isCompleted = project.isCompleted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18.r),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: AppColors.cFFFFFF,
          borderRadius: BorderRadius.circular(18.r),
          border: Border.all(color: AppColors.cE5E7EB),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    project.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextFontStyle.textStyle16c141A37Urbanist800,
                  ),
                ),
                UIHelper.horizontalSpace(8.w),
                StatusBadge(
                  label: isCompleted ? 'Completed' : 'Running',
                  textColor: isCompleted
                      ? AppColors.c2D874E
                      : AppColors.c1360CA,
                  backgroundColor: isCompleted
                      ? AppColors.cDCFCE7
                      : AppColors.cEFF6FF,
                ),
              ],
            ),
            if (project.clientName != null) ...[
              UIHelper.verticalSpace(4.h),
              Text(
                project.clientName!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextFontStyle.textStyle13c4B5563Urbanist500,
              ),
            ],
            UIHelper.verticalSpace(12.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Work (${project.doneTasks}/${project.totalTasks})',
                  style: TextFontStyle.textStyle12c6B7280Urbanist400,
                ),
                Text(
                  '${project.workProgress.round()}%',
                  style: TextFontStyle.textStyle12c141A37Urbanist700,
                ),
              ],
            ),
            UIHelper.verticalSpace(5.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: LinearProgressIndicator(
                value: (project.workProgress / 100).clamp(0.0, 1.0),
                minHeight: 7.h,
                backgroundColor: AppColors.cF3F4F6,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.c1E90FF,
                ),
              ),
            ),
            UIHelper.verticalSpace(10.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Payment (${formatCurrency(project.paidAmount)} / ${formatCurrency(project.totalValue)})',
                  style: TextFontStyle.textStyle12c6B7280Urbanist400,
                ),
                Text(
                  '${project.paymentProgress.round()}%',
                  style: TextFontStyle.textStyle12c00BC7DUrbanist500,
                ),
              ],
            ),
            UIHelper.verticalSpace(5.h),
            ClipRRect(
              borderRadius: BorderRadius.circular(8.r),
              child: LinearProgressIndicator(
                value: (project.paymentProgress / 100).clamp(0.0, 1.0),
                minHeight: 7.h,
                backgroundColor: AppColors.cF3F4F6,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.c10B981,
                ),
              ),
            ),
            if (project.dueAmount > 0) ...[
              UIHelper.verticalSpace(10.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Due Amount',
                    style: TextFontStyle.textStyle12c6B7280Urbanist400,
                  ),
                  Text(
                    formatCurrency(project.dueAmount),
                    style: TextFontStyle.textStyle13c141A37Urbanist600.copyWith(
                      color: AppColors.cF59E0B,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
