import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/features/dashboard/widget/dashboard_data_helper.dart';
import 'package:milepay_flutter/features/dashboard/widget/dashboard_hero_cards.dart';
import 'package:milepay_flutter/helpers/app_lang.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';

class DashboardNeedsYouCard extends StatelessWidget {
  final List<PendingDueItem> pendingDues;
  final ValueChanged<PendingDueItem> onMarkPaid;
  final ValueChanged<PendingDueItem> onWhatsAppTap;
  final VoidCallback onViewAllTap;

  const DashboardNeedsYouCard({
    super.key,
    required this.pendingDues,
    required this.onMarkPaid,
    required this.onWhatsAppTap,
    required this.onViewAllTap,
  });

  String _dueDateShort(String? raw) {
    if (raw == null || raw.trim().isEmpty) {
      return tr('No due date', 'ডেডলাইন নেই');
    }
    final parsed = DateTime.tryParse(raw.trim().replaceFirst(' ', 'T'));
    if (parsed == null) return raw;
    return '${tr('Due', 'বাকি')} ${DateFormat('d MMM').format(parsed)}';
  }

  @override
  Widget build(BuildContext context) {
    final visible = pendingDues.take(2).toList();

    return DashboardCardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('Needs you', 'জরুরি করণীয়'),
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.c0F172A,
                        height: 1.15,
                      ),
                    ),
                    Text(
                      tr(
                        'Pending installments & quick follow-ups',
                        'বকেয়া কিস্তি ও জরুরি অ্যাকশন আইটেম',
                      ),
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 11.sp,
                        color: AppColors.c6B7280,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                constraints: BoxConstraints(minWidth: 26.w),
                height: 26.w,
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: pendingDues.isNotEmpty
                      ? const Color(0xFFFEE2E2)
                      : AppColors.cECFDF5,
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  '${pendingDues.length}',
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: pendingDues.isNotEmpty
                        ? AppColors.cDC2626
                        : AppColors.c0F766E,
                  ),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(12.h),
          if (visible.isEmpty)
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 14.w),
              decoration: BoxDecoration(
                color: AppColors.cECFDF5,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.check_circle_outline_rounded,
                    color: AppColors.c0F766E,
                    size: 18.sp,
                  ),
                  UIHelper.horizontalSpace(8.w),
                  Text(
                    tr(
                      'All installments are paid up!',
                      'সব কিস্তি পরিশোধ হয়ে গেছে!',
                    ),
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 12.5.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.c0F766E,
                    ),
                  ),
                ],
              ),
            )
          else
            ...visible.map((item) {
              final tx = item.transaction;
              final clientName = item.project?.clientName ?? item.client?.name;

              return Container(
                width: double.infinity,
                margin: EdgeInsets.only(bottom: 10.h),
                padding: EdgeInsets.all(13.w),
                decoration: BoxDecoration(
                  color: AppColors.cF9FAFB,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: const Color(0xFFEDF1F4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 6.w,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    _dueDateShort(tx.dueDate),
                                    style: GoogleFonts.hindSiliguri(
                                      fontSize: 10.5.sp,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.cDC2626,
                                    ),
                                  ),
                                  if (clientName != null &&
                                      clientName.isNotEmpty)
                                    Text(
                                      clientName,
                                      style: GoogleFonts.hindSiliguri(
                                        fontSize: 10.5.sp,
                                        color: AppColors.c6B7280,
                                      ),
                                    ),
                                ],
                              ),
                              UIHelper.verticalSpace(3.h),
                              Text(
                                tx.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.hindSiliguri(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.c0F172A,
                                ),
                              ),
                              if (tx.projectTitle != null &&
                                  tx.projectTitle!.isNotEmpty)
                                Text(
                                  tx.projectTitle!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.hindSiliguri(
                                    fontSize: 11.sp,
                                    color: AppColors.c6B7280,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        UIHelper.horizontalSpace(8.w),
                        Text(
                          formatCurrency(tx.amount),
                          style: GoogleFonts.hindSiliguri(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.c0F172A,
                          ),
                        ),
                      ],
                    ),
                    UIHelper.verticalSpace(10.h),
                    Row(
                      children: [
                        InkWell(
                          onTap: () => onMarkPaid(item),
                          borderRadius: BorderRadius.circular(20.r),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 12.w,
                              vertical: 6.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.c0B1220,
                              borderRadius: BorderRadius.circular(20.r),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.check_rounded,
                                  size: 13.sp,
                                  color: AppColors.cFFFFFF,
                                ),
                                UIHelper.horizontalSpace(4.w),
                                Text(
                                  tr('Mark Paid', 'পরিশোধিত'),
                                  style: GoogleFonts.hindSiliguri(
                                    fontSize: 11.5.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.cFFFFFF,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (item.client != null) ...[
                          UIHelper.horizontalSpace(8.w),
                          InkWell(
                            onTap: () => onWhatsAppTap(item),
                            borderRadius: BorderRadius.circular(20.r),
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 6.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.cFFFFFF,
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: const Color(0xFFDDE4E2),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.chat_bubble_outline_rounded,
                                    size: 13.sp,
                                    color: AppColors.c25D366,
                                  ),
                                  UIHelper.horizontalSpace(4.w),
                                  Text(
                                    'WhatsApp',
                                    style: GoogleFonts.hindSiliguri(
                                      fontSize: 11.5.sp,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.c0F172A,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              );
            }),
          InkWell(
            onTap: onViewAllTap,
            borderRadius: BorderRadius.circular(10.r),
            child: Padding(
              padding: EdgeInsets.only(top: 4.h),
              child: Row(
                children: [
                  Text(
                    tr(
                      'View all pending installments',
                      'সব বকেয়া কিস্তি দেখুন',
                    ),
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.c0F172A,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 15.sp,
                    color: AppColors.c6B7280,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
