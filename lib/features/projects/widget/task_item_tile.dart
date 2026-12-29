import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/features/projects/model/task_model.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';

class TaskItemTile extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const TaskItemTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.cFFFFFF,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.cE5E7EB),
      ),
      child: Row(
        children: [
          Checkbox(
            value: task.isDone,
            activeColor: AppColors.c10B981,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5.r),
            ),
            onChanged: (_) => onToggle(),
          ),
          UIHelper.horizontalSpace(4.w),
          Expanded(
            child: InkWell(
              onTap: onToggle,
              child: Text(
                task.title,
                style: task.isDone
                    ? TextFontStyle.textStyle14c6B7280Urbanist400.copyWith(
                        decoration: TextDecoration.lineThrough,
                      )
                    : TextFontStyle.textStyle14c141A37Urbanist500,
              ),
            ),
          ),
          IconButton(
            onPressed: onDelete,
            visualDensity: VisualDensity.compact,
            icon: Icon(
              Icons.delete_outline_rounded,
              size: 19.sp,
              color: AppColors.cDC2626,
            ),
          ),
        ],
      ),
    );
  }
}
