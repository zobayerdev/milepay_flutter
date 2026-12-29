import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/common_widgets/status_badge.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/features/meetings/model/meeting_model.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';

class MeetingCard extends StatelessWidget {
  final MeetingModel meeting;
  final VoidCallback? onToggleStatus;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const MeetingCard({
    super.key,
    required this.meeting,
    this.onToggleStatus,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = meeting.isCompleted;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.cFFFFFF,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.cE5E7EB),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: isCompleted ? AppColors.cDCFCE7 : AppColors.cEFF6FF,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  isCompleted
                      ? Icons.event_available_rounded
                      : Icons.event_outlined,
                  color: isCompleted ? AppColors.c10B981 : AppColors.c1E90FF,
                  size: 20.sp,
                ),
              ),
              UIHelper.horizontalSpace(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      meeting.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextFontStyle.textStyle15c141A37Urbanist700,
                    ),
                    if (meeting.clientName != null)
                      Text(
                        meeting.clientName!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextFontStyle.textStyle12c6B7280Urbanist400,
                      ),
                  ],
                ),
              ),
              StatusBadge(
                label: isCompleted ? 'Completed' : 'Scheduled',
                textColor: isCompleted ? AppColors.c2D874E : AppColors.c1360CA,
                backgroundColor: isCompleted
                    ? AppColors.cDCFCE7
                    : AppColors.cEFF6FF,
              ),
            ],
          ),
          if (meeting.meetingDate != null || meeting.meetingTime != null) ...[
            UIHelper.verticalSpace(10.h),
            Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 15.sp,
                  color: AppColors.c6B7280,
                ),
                UIHelper.horizontalSpace(6.w),
                Text(
                  [
                    if (meeting.meetingDate != null)
                      formatDisplayDate(meeting.meetingDate),
                    if (meeting.meetingTime != null &&
                        meeting.meetingTime!.trim().isNotEmpty)
                      formatDisplayTime(meeting.meetingTime),
                  ].join(' • '),
                  style: TextFontStyle.textStyle12c4B5563Urbanist400,
                ),
              ],
            ),
          ],
          if (meeting.location != null) ...[
            UIHelper.verticalSpace(6.h),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 15.sp,
                  color: AppColors.c6B7280,
                ),
                UIHelper.horizontalSpace(6.w),
                Expanded(
                  child: Text(
                    meeting.location!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextFontStyle.textStyle12c4B5563Urbanist400,
                  ),
                ),
              ],
            ),
          ],
          if (onToggleStatus != null || onEdit != null || onDelete != null) ...[
            UIHelper.verticalSpace(10.h),
            const Divider(height: 1, color: AppColors.cE5E7EB),
            UIHelper.verticalSpace(8.h),
            Row(
              children: [
                if (onToggleStatus != null)
                  Expanded(
                    child: InkWell(
                      onTap: onToggleStatus,
                      borderRadius: BorderRadius.circular(8.r),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 4.h),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isCompleted
                                  ? Icons.undo_rounded
                                  : Icons.check_circle_outline_rounded,
                              size: 17.sp,
                              color: AppColors.c10B981,
                            ),
                            UIHelper.horizontalSpace(6.w),
                            Text(
                              isCompleted ? 'Mark Scheduled' : 'Mark Completed',
                              style:
                                  TextFontStyle.textStyle12c00BC7DUrbanist500,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (onEdit != null)
                  IconButton(
                    onPressed: onEdit,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 19.sp,
                      color: AppColors.c4A5565,
                    ),
                  ),
                if (onDelete != null)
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
          ],
        ],
      ),
    );
  }
}
