import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/features/meetings/model/meeting_model.dart';
import 'package:milepay_flutter/features/transactions/model/transaction_model.dart';
import 'package:milepay_flutter/helpers/app_lang.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';

Future<void> showNotificationsSheet(
  BuildContext context, {
  required List<TransactionModel> pendingDues,
  required List<MeetingModel> todaysMeetings,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => NotificationsSheet(
      pendingDues: pendingDues,
      todaysMeetings: todaysMeetings,
    ),
  );
}

class NotificationsSheet extends StatelessWidget {
  final List<TransactionModel> pendingDues;
  final List<MeetingModel> todaysMeetings;

  const NotificationsSheet({
    super.key,
    required this.pendingDues,
    required this.todaysMeetings,
  });

  @override
  Widget build(BuildContext context) {
    final isEmpty = pendingDues.isEmpty && todaysMeetings.isEmpty;

    return Container(
      constraints: BoxConstraints(maxHeight: 0.72.sh),
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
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
            tr('Notifications', 'নোটিফিকেশন'),
            style: TextFontStyle.textStyle18c141A37Urbanist600,
          ),
          UIHelper.verticalSpace(12.h),
          if (isEmpty)
            Padding(
              padding: EdgeInsets.symmetric(vertical: 28.h),
              child: Center(
                child: Text(
                  tr(
                    'No pending dues or meetings for today.',
                    'আজ কোনো বকেয়া বা মিটিং নেই।',
                  ),
                  style: TextFontStyle.textStyle14c6B7280Urbanist400,
                ),
              ),
            )
          else
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  if (todaysMeetings.isNotEmpty) ...[
                    Text(
                      "${tr("Today's Meetings", 'আজকের মিটিং')} (${todaysMeetings.length})",
                      style: TextFontStyle.textStyle14c141A37Urbanist700,
                    ),
                    UIHelper.verticalSpace(8.h),
                    ...todaysMeetings.map(
                      (meeting) => Container(
                        margin: EdgeInsets.only(bottom: 8.h),
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: AppColors.cEFF6FF,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.event_outlined,
                              color: AppColors.c1E90FF,
                              size: 20.sp,
                            ),
                            UIHelper.horizontalSpace(10.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    meeting.title,
                                    style: TextFontStyle
                                        .textStyle14c141A37Urbanist700,
                                  ),
                                  Text(
                                    [
                                      if (meeting.clientName != null)
                                        meeting.clientName!,
                                      if (meeting.meetingTime != null &&
                                          meeting.meetingTime!
                                              .trim()
                                              .isNotEmpty)
                                        formatDisplayTime(meeting.meetingTime),
                                    ].join(' • '),
                                    style: TextFontStyle
                                        .textStyle12c6B7280Urbanist400,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    UIHelper.verticalSpace(12.h),
                  ],
                  if (pendingDues.isNotEmpty) ...[
                    Text(
                      '${tr('Pending Dues', 'বকেয়া কিস্তি')} (${pendingDues.length})',
                      style: TextFontStyle.textStyle14c141A37Urbanist700,
                    ),
                    UIHelper.verticalSpace(8.h),
                    ...pendingDues.map(
                      (tx) => Container(
                        margin: EdgeInsets.only(bottom: 8.h),
                        padding: EdgeInsets.all(12.w),
                        decoration: BoxDecoration(
                          color: AppColors.cFEFCE8,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.schedule_rounded,
                              color: AppColors.cF59E0B,
                              size: 20.sp,
                            ),
                            UIHelper.horizontalSpace(10.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tx.title,
                                    style: TextFontStyle
                                        .textStyle14c141A37Urbanist700,
                                  ),
                                  Text(
                                    'Due: ${formatDisplayDate(tx.dueDate)}',
                                    style: TextFontStyle
                                        .textStyle12c6B7280Urbanist400,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              formatCurrency(tx.amount),
                              style: TextFontStyle.textStyle14c141A37Urbanist700
                                  .copyWith(color: AppColors.cF59E0B),
                            ),
                          ],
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
