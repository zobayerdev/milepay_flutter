import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/features/dashboard/widget/dashboard_data_helper.dart';
import 'package:milepay_flutter/features/dashboard/widget/dashboard_hero_cards.dart';
import 'package:milepay_flutter/helpers/app_lang.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';

class DashboardWeekAheadCard extends StatelessWidget {
  final String rangeLabel;
  final List<WeekDaySummary> weekDays;

  const DashboardWeekAheadCard({
    super.key,
    required this.rangeLabel,
    required this.weekDays,
  });

  @override
  Widget build(BuildContext context) {
    return DashboardCardShell(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 16.h),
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
                      tr('The week ahead', 'আগামী সপ্তাহ'),
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.c0F172A,
                        height: 1.15,
                      ),
                    ),
                    Text(
                      rangeLabel,
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 11.sp,
                        color: AppColors.c6B7280,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(8.h),
          Wrap(
            spacing: 12.w,
            runSpacing: 4.h,
            children: [
              _LegendDot(
                color: const Color(0xFF3B82F6),
                label: tr('Meeting', 'মিটিং'),
              ),
              _LegendDot(
                color: const Color(0xFFF59E0B),
                label: tr('Milestone', 'মাইলস্টোন'),
              ),
              _LegendDot(
                color: const Color(0xFFDC2626),
                label: tr('Due', 'বাকি'),
              ),
              _LegendDot(
                color: const Color(0xFF10B981),
                label: tr('Paid', 'প্রাপ্ত'),
              ),
            ],
          ),
          UIHelper.verticalSpace(12.h),
          SizedBox(
            height: 168.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: weekDays.length,
              separatorBuilder: (_, _) => UIHelper.horizontalSpace(8.w),
              itemBuilder: (context, index) =>
                  _WeekDayColumn(day: weekDays[index]),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7.w,
          height: 7.w,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        UIHelper.horizontalSpace(4.w),
        Text(
          label,
          style: GoogleFonts.hindSiliguri(
            fontSize: 10.5.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.c6B7280,
          ),
        ),
      ],
    );
  }
}

class _WeekDayColumn extends StatelessWidget {
  final WeekDaySummary day;

  const _WeekDayColumn({required this.day});

  @override
  Widget build(BuildContext context) {
    final dayName = DateFormat('EEE').format(day.date).toUpperCase();
    final dayNum = DateFormat('d').format(day.date);

    return Container(
      width: 112.w,
      decoration: BoxDecoration(
        color: AppColors.cF9FAFB,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: day.isToday ? AppColors.c0B1220 : const Color(0xFFEBEEF2),
          width: day.isToday ? 1.4 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
            color: day.isToday ? AppColors.c0B1220 : Colors.transparent,
            child: Row(
              children: [
                Text(
                  dayName,
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                    color: day.isToday ? AppColors.c94A3B8 : AppColors.c6B7280,
                  ),
                ),
                const Spacer(),
                Text(
                  dayNum,
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                    color: day.isToday ? AppColors.cFFFFFF : AppColors.c0F172A,
                  ),
                ),
                if (day.isToday) ...[
                  UIHelper.horizontalSpace(3.w),
                  Container(
                    width: 5.w,
                    height: 5.w,
                    decoration: const BoxDecoration(
                      color: AppColors.cFABC1D,
                      shape: BoxShape.circle,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (!day.isToday)
            Divider(color: const Color(0xFFEBEEF2), height: 1.h),
          Expanded(
            child: day.events.isEmpty
                ? Center(
                    child: Text(
                      '—',
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 14.sp,
                        color: AppColors.cCBD5E1,
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: EdgeInsets.all(6.w),
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: day.events.length.clamp(0, 3),
                    separatorBuilder: (_, _) => UIHelper.verticalSpace(4.h),
                    itemBuilder: (context, idx) {
                      final ev = day.events[idx];
                      final colors = _eventColors(ev.type);
                      return Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: colors.$1,
                          borderRadius: BorderRadius.circular(8.r),
                          border: Border.all(
                            color: colors.$2.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ev.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.hindSiliguri(
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w700,
                                color: colors.$2,
                                height: 1.15,
                              ),
                            ),
                            Text(
                              ev.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.hindSiliguri(
                                fontSize: 8.5.sp,
                                color: colors.$2.withValues(alpha: 0.8),
                                height: 1.15,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  (Color, Color) _eventColors(WeekEventType type) {
    switch (type) {
      case WeekEventType.payment:
        return (AppColors.cECFDF5, AppColors.c0F766E);
      case WeekEventType.meeting:
        return (AppColors.cEFF6FF, const Color(0xFF1D4ED8));
      case WeekEventType.milestone:
        return (AppColors.cFEFCE8, const Color(0xFFB45309));
      case WeekEventType.due:
        return (AppColors.cFEF2F2, AppColors.cDC2626);
    }
  }
}
