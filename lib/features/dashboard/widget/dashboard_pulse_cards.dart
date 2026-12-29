import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/features/dashboard/widget/dashboard_data_helper.dart';
import 'package:milepay_flutter/features/dashboard/widget/dashboard_hero_cards.dart';
import 'package:milepay_flutter/features/projects/model/project_model.dart';
import 'package:milepay_flutter/helpers/app_lang.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';

class DashboardProjectPulseCard extends StatelessWidget {
  final List<ProjectModel> projects;
  final VoidCallback onViewAll;
  final ValueChanged<ProjectModel> onProjectTap;

  const DashboardProjectPulseCard({
    super.key,
    required this.projects,
    required this.onViewAll,
    required this.onProjectTap,
  });

  @override
  Widget build(BuildContext context) {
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
                      tr('Project progress pulse', 'প্রজেক্টের অগ্রগতি'),
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.c0F172A,
                        height: 1.15,
                      ),
                    ),
                    Text(
                      tr(
                        'Work vs Payment progress',
                        'কাজ বনাম পেমেন্ট অগ্রগতি',
                      ),
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 11.sp,
                        color: AppColors.c6B7280,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onViewAll,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  tr('View all', 'সব দেখুন'),
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.c0F766E,
                  ),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(12.h),
          if (projects.isEmpty)
            Text(
              tr('No projects yet.', 'এখনও কোনো প্রজেক্ট নেই।'),
              style: GoogleFonts.hindSiliguri(
                fontSize: 12.5.sp,
                color: AppColors.c6B7280,
              ),
            )
          else
            ...projects.map((p) {
              final hasDue = p.dueAmount > 0;
              return Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: InkWell(
                  onTap: () => onProjectTap(p),
                  borderRadius: BorderRadius.circular(14.r),
                  child: Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: AppColors.cF9FAFB,
                      borderRadius: BorderRadius.circular(14.r),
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
                                  Text(
                                    p.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.hindSiliguri(
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.c0F172A,
                                    ),
                                  ),
                                  Text(
                                    p.clientName ?? 'Direct client',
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
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 3.h,
                              ),
                              decoration: BoxDecoration(
                                color: hasDue
                                    ? AppColors.cFEF2F2
                                    : AppColors.cECFDF5,
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Text(
                                hasDue
                                    ? '${tr('Due', 'বাকি')} ${formatCurrency(p.dueAmount)}'
                                    : tr('Paid', 'পরিশোধিত'),
                                style: GoogleFonts.hindSiliguri(
                                  fontSize: 10.sp,
                                  fontWeight: FontWeight.w700,
                                  color: hasDue
                                      ? AppColors.cBE364E
                                      : AppColors.c0F766E,
                                ),
                              ),
                            ),
                          ],
                        ),
                        UIHelper.verticalSpace(10.h),
                        _LightProgressBar(
                          label: tr('Work', 'কাজ'),
                          percent: p.workProgress,
                          color: const Color(0xFF2563EB),
                        ),
                        UIHelper.verticalSpace(7.h),
                        _LightProgressBar(
                          label: tr('Payment', 'পেমেন্ট'),
                          percent: p.paymentProgress,
                          color: AppColors.c0F766E,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _LightProgressBar extends StatelessWidget {
  final String label;
  final double percent;
  final Color color;

  const _LightProgressBar({
    required this.label,
    required this.percent,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pct = percent.clamp(0.0, 100.0);
    return Column(
      children: [
        Row(
          children: [
            Text(
              label,
              style: GoogleFonts.hindSiliguri(
                fontSize: 10.5.sp,
                color: AppColors.c6B7280,
              ),
            ),
            const Spacer(),
            Text(
              '${pct.round()}%',
              style: GoogleFonts.hindSiliguri(
                fontSize: 10.5.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.c0F172A,
              ),
            ),
          ],
        ),
        UIHelper.verticalSpace(3.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(8.r),
          child: LinearProgressIndicator(
            value: (pct / 100.0).clamp(0.0, 1.0),
            minHeight: 5.5.h,
            backgroundColor: const Color(0xFFE7ECEB),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class DashboardClientsPulseCard extends StatelessWidget {
  final int activeCount;
  final int dueCount;
  final int upcomingCount;
  final List<ClientPulseItem> items;
  final VoidCallback onDirectoryTap;
  final ValueChanged<ClientPulseItem> onClientTap;
  final ValueChanged<ClientPulseItem> onWhatsAppTap;

  const DashboardClientsPulseCard({
    super.key,
    required this.activeCount,
    required this.dueCount,
    required this.upcomingCount,
    required this.items,
    required this.onDirectoryTap,
    required this.onClientTap,
    required this.onWhatsAppTap,
  });

  @override
  Widget build(BuildContext context) {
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
                      tr('Clients pulse', 'ক্লায়েন্ট অবস্থা'),
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.c0F172A,
                        height: 1.15,
                      ),
                    ),
                    Text(
                      tr('Follow-ups & quick status', 'ফলো-আপ ও দ্রুত স্ট্যাটাস'),
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 11.sp,
                        color: AppColors.c6B7280,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onDirectoryTap,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  tr('Directory', 'তালিকা'),
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.c0F766E,
                  ),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(12.h),
          Row(
            children: [
              Expanded(
                child: _PulseCountBox(
                  count: '$activeCount',
                  label: tr('ACTIVE', 'সক্রিয়'),
                  bgColor: const Color(0xFFF3F4F6),
                  textColor: AppColors.c0F172A,
                ),
              ),
              UIHelper.horizontalSpace(8.w),
              Expanded(
                child: _PulseCountBox(
                  count: '$dueCount',
                  label: tr('DUE', 'বাকি'),
                  bgColor: AppColors.cFEFCE8,
                  textColor: const Color(0xFFB45309),
                ),
              ),
              UIHelper.horizontalSpace(8.w),
              Expanded(
                child: _PulseCountBox(
                  count: '$upcomingCount',
                  label: tr('UPCOMING', 'আসন্ন'),
                  bgColor: AppColors.cEFF6FF,
                  textColor: const Color(0xFF1D4ED8),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(12.h),
          if (items.isEmpty)
            Text(
              tr('No clients added yet.', 'এখনও কোনো ক্লায়েন্ট যোগ করা হয়নি।'),
              style: GoogleFonts.hindSiliguri(
                fontSize: 12.5.sp,
                color: AppColors.c6B7280,
              ),
            )
          else
            ...items.map((item) {
              final initial = item.client.name.trim().isNotEmpty
                  ? item.client.name.trim().characters.first
                  : 'C';
              final statusStyle = _statusStyle(item.status);
              return InkWell(
                onTap: () => onClientTap(item),
                borderRadius: BorderRadius.circular(12.r),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 7.h),
                  child: Row(
                    children: [
                      Container(
                        width: 34.w,
                        height: 34.w,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppColors.c0B1220,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          initial,
                          style: GoogleFonts.hindSiliguri(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.cFFFFFF,
                          ),
                        ),
                      ),
                      UIHelper.horizontalSpace(10.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.client.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.hindSiliguri(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.c0F172A,
                                height: 1.2,
                              ),
                            ),
                            Text(
                              item.subtitle,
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
                      UIHelper.horizontalSpace(6.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: statusStyle.$1,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 5.w,
                              height: 5.w,
                              decoration: BoxDecoration(
                                color: statusStyle.$2,
                                shape: BoxShape.circle,
                              ),
                            ),
                            UIHelper.horizontalSpace(4.w),
                            Text(
                              statusStyle.$3,
                              style: GoogleFonts.hindSiliguri(
                                fontSize: 10.sp,
                                fontWeight: FontWeight.w700,
                                color: statusStyle.$2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      UIHelper.horizontalSpace(6.w),
                      InkWell(
                        onTap: () => onWhatsAppTap(item),
                        borderRadius: BorderRadius.circular(18.r),
                        child: Container(
                          width: 30.w,
                          height: 30.w,
                          decoration: BoxDecoration(
                            color: AppColors.cECFDF5,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.c25D366.withValues(alpha: 0.25),
                            ),
                          ),
                          child: Icon(
                            Icons.chat_bubble_outline_rounded,
                            size: 14.sp,
                            color: AppColors.c25D366,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  (Color, Color, String) _statusStyle(ClientPulseStatus status) {
    switch (status) {
      case ClientPulseStatus.pending:
        return (
          AppColors.cFEFCE8,
          const Color(0xFFB45309),
          tr('Pending', 'বাকি'),
        );
      case ClientPulseStatus.upcoming:
        return (
          AppColors.cEFF6FF,
          const Color(0xFF1D4ED8),
          tr('Meeting', 'মিটিং'),
        );
      case ClientPulseStatus.paid:
        return (AppColors.cECFDF5, AppColors.c0F766E, tr('Paid', 'পরিশোধিত'));
    }
  }
}

class _PulseCountBox extends StatelessWidget {
  final String count;
  final String label;
  final Color bgColor;
  final Color textColor;

  const _PulseCountBox({
    required this.count,
    required this.label,
    required this.bgColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        children: [
          Text(
            count,
            style: GoogleFonts.hindSiliguri(
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: textColor,
              height: 1.15,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.hindSiliguri(
              fontSize: 9.5.sp,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: AppColors.c6B7280,
            ),
          ),
        ],
      ),
    );
  }
}

class DashboardRecentActivityCard extends StatelessWidget {
  final List<ActivityLogItem> items;
  final VoidCallback onLogTap;

  const DashboardRecentActivityCard({
    super.key,
    required this.items,
    required this.onLogTap,
  });

  @override
  Widget build(BuildContext context) {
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
                      tr('Recent activity', 'সাম্প্রতিক কার্যক্রম'),
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.c0F172A,
                        height: 1.15,
                      ),
                    ),
                    Text(
                      tr('Latest updates & logs', 'সর্বশেষ আপডেট ও লগ'),
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 11.sp,
                        color: AppColors.c6B7280,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onLogTap,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  tr('Log', 'লগ'),
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.c0F766E,
                  ),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(10.h),
          if (items.isEmpty)
            Text(
              tr('No recent activity yet.', 'এখনও কোনো সাম্প্রতিক কার্যক্রম নেই।'),
              style: GoogleFonts.hindSiliguri(
                fontSize: 12.5.sp,
                color: AppColors.c6B7280,
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, _) =>
                  Divider(color: const Color(0xFFF1F4F6), height: 14.h),
              itemBuilder: (context, index) {
                final item = items[index];
                final style = _activityStyle(item.kind);
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28.w,
                      height: 28.w,
                      decoration: BoxDecoration(
                        color: style.$1,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(style.$3, size: 14.sp, color: style.$2),
                    ),
                    UIHelper.horizontalSpace(10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.hindSiliguri(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.c0F172A,
                              height: 1.25,
                            ),
                          ),
                          Text(
                            item.subtitle,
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
                    if (item.dateLabel.isNotEmpty) ...[
                      UIHelper.horizontalSpace(8.w),
                      Text(
                        item.dateLabel,
                        style: GoogleFonts.hindSiliguri(
                          fontSize: 10.5.sp,
                          color: AppColors.c94A3B8,
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  (Color, Color, IconData) _activityStyle(ActivityKind kind) {
    switch (kind) {
      case ActivityKind.expense:
        return (AppColors.cFEF2F2, AppColors.cDC2626, Icons.trending_down_rounded);
      case ActivityKind.income:
        return (AppColors.cECFDF5, AppColors.c0F766E, Icons.trending_up_rounded);
      case ActivityKind.meeting:
        return (AppColors.cEFF6FF, const Color(0xFF2563EB), Icons.event_rounded);
      case ActivityKind.project:
        return (const Color(0xFFF3F4F6), AppColors.c344054, Icons.folder_outlined);
    }
  }
}
