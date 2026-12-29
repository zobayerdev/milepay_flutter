import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/features/meetings/model/meeting_model.dart';
import 'package:milepay_flutter/features/projects/model/project_model.dart';
import 'package:milepay_flutter/helpers/app_lang.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';

class DashboardCardShell extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;

  const DashboardCardShell({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.cFFFFFF,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: const Color(0xFFE6ECEA)),
        boxShadow: [
          BoxShadow(
            color: AppColors.c0F172A.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class DashboardUpNextCard extends StatelessWidget {
  final MeetingModel? nextMeeting;
  final List<ProjectModel> upcomingMilestones;
  final VoidCallback onAllMeetingsTap;
  final VoidCallback onScheduleTap;
  final ValueChanged<ProjectModel>? onMilestoneTap;

  const DashboardUpNextCard({
    super.key,
    required this.nextMeeting,
    required this.upcomingMilestones,
    required this.onAllMeetingsTap,
    required this.onScheduleTap,
    this.onMilestoneTap,
  });

  String _formatMilestoneDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'No due date';
    final parsed = DateTime.tryParse(raw.trim().replaceFirst(' ', 'T'));
    if (parsed == null) return raw;
    return DateFormat('d MMM, EEE').format(parsed);
  }

  @override
  Widget build(BuildContext context) {
    final hasMeeting = nextMeeting != null;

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
                      tr('Up next', 'পরবর্তী সূচি'),
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.c0F172A,
                        height: 1.15,
                      ),
                    ),
                    Text(
                      tr(
                        'Upcoming client meetings & deadlines',
                        'পরবর্তী ক্লায়েন্ট মিটিং ও ডেডলাইন ভিউ',
                      ),
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w400,
                        color: AppColors.c6B7280,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: onAllMeetingsTap,
                borderRadius: BorderRadius.circular(20.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cF7F9FB,
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(color: const Color(0xFFE5E9EE)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        tr('All meetings', 'সব মিটিং'),
                        style: GoogleFonts.hindSiliguri(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.c0F172A,
                        ),
                      ),
                      UIHelper.horizontalSpace(3.w),
                      Icon(
                        Icons.north_east_rounded,
                        size: 12.sp,
                        color: AppColors.c0F172A,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(12.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(15.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18.r),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF0A1624),
                  Color(0xFF0B2922),
                  Color(0xFF0D3A2F),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 3.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cFFFFFF.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            hasMeeting
                                ? Icons.event_available_rounded
                                : Icons.auto_awesome_rounded,
                            size: 11.sp,
                            color: AppColors.cFABC1D,
                          ),
                          UIHelper.horizontalSpace(4.w),
                          Text(
                            hasMeeting
                                ? tr('Next meeting', 'পরবর্তী মিটিং')
                                : tr('All clear', 'ফাঁকা আছে'),
                            style: GoogleFonts.hindSiliguri(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.cFFFFFF,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    if (hasMeeting && nextMeeting!.meetingDate != null)
                      Text(
                        _formatMilestoneDate(nextMeeting!.meetingDate),
                        style: GoogleFonts.hindSiliguri(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.cD1FAE5,
                        ),
                      ),
                  ],
                ),
                UIHelper.verticalSpace(10.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hasMeeting
                                ? nextMeeting!.title
                                : tr(
                                    'No upcoming meeting scheduled',
                                    'কোনো আসন্ন মিটিং নির্ধারিত নেই',
                                  ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.hindSiliguri(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.cFFFFFF,
                              height: 1.2,
                            ),
                          ),
                          UIHelper.verticalSpace(3.h),
                          Text(
                            hasMeeting
                                ? [
                                    if (nextMeeting!.clientName != null)
                                      nextMeeting!.clientName!,
                                    if (nextMeeting!.meetingTime != null &&
                                        nextMeeting!.meetingTime!
                                            .trim()
                                            .isNotEmpty)
                                      formatDisplayTime(
                                        nextMeeting!.meetingTime,
                                      ),
                                  ].join(' • ')
                                : tr(
                                    'Tap schedule to book a new client meeting.',
                                    'চাইলে নতুন একটি মিটিং শিডিউল করুন।',
                                  ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.hindSiliguri(
                              fontSize: 11.sp,
                              color: AppColors.c94A3B8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    UIHelper.horizontalSpace(10.w),
                    InkWell(
                      onTap: onScheduleTap,
                      borderRadius: BorderRadius.circular(12.r),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cFABC1D,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.calendar_today_rounded,
                              size: 13.sp,
                              color: AppColors.c0B1220,
                            ),
                            UIHelper.horizontalSpace(5.w),
                            Text(
                              tr('Schedule', 'শিডিউল'),
                              style: GoogleFonts.hindSiliguri(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.c0B1220,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (upcomingMilestones.isNotEmpty) ...[
            UIHelper.verticalSpace(12.h),
            Row(
              children: [
                Text(
                  tr('COMING UP', 'আসন্ন মাইলস্টোন'),
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                    color: AppColors.c6B7280,
                  ),
                ),
                const Spacer(),
                Text(
                  tr(
                    '${upcomingMilestones.length} items',
                    '${upcomingMilestones.length}টি আইটেম',
                  ),
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 10.5.sp,
                    color: AppColors.c94A3B8,
                  ),
                ),
              ],
            ),
            UIHelper.verticalSpace(8.h),
            ...upcomingMilestones.map(
              (project) => Padding(
                padding: EdgeInsets.only(bottom: 6.h),
                child: InkWell(
                  onTap: () => onMilestoneTap?.call(project),
                  borderRadius: BorderRadius.circular(14.r),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.cF9FAFB,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: const Color(0xFFEDF1F4)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                project.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.hindSiliguri(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.c0F172A,
                                ),
                              ),
                              Text(
                                project.clientName ?? 'Client project',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.hindSiliguri(
                                  fontSize: 11.sp,
                                  color: AppColors.c6B7280,
                                ),
                              ),
                              UIHelper.verticalSpace(4.h),
                              Row(
                                children: [
                                  Icon(
                                    Icons.flag_outlined,
                                    size: 12.sp,
                                    color: AppColors.c94A3B8,
                                  ),
                                  UIHelper.horizontalSpace(4.w),
                                  Text(
                                    _formatMilestoneDate(project.endDate),
                                    style: GoogleFonts.hindSiliguri(
                                      fontSize: 10.5.sp,
                                      color: AppColors.c6B7280,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.cECFDF5,
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: Text(
                            tr('Milestone', 'মাইলস্টোন'),
                            style: GoogleFonts.hindSiliguri(
                              fontSize: 10.sp,
                              fontWeight: FontWeight.w600,
                              color: AppColors.c0F766E,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class DashboardTopProjectCard extends StatelessWidget {
  final ProjectModel project;
  final VoidCallback onOpenProject;

  const DashboardTopProjectCard({
    super.key,
    required this.project,
    required this.onOpenProject,
  });

  @override
  Widget build(BuildContext context) {
    final workPct = project.workProgress.clamp(0.0, 100.0);
    final payPct = project.paymentProgress.clamp(0.0, 100.0);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0A1F1B),
            Color(0xFF091413),
            Color(0xFF0D2E25),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF091413).withValues(alpha: 0.22),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.cFABC1D.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(
                    color: AppColors.cFABC1D.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.emoji_events_outlined,
                      size: 13.sp,
                      color: AppColors.cFABC1D,
                    ),
                    UIHelper.horizontalSpace(4.w),
                    Text(
                      tr('Top project this month', 'এই মাসের সেরা প্রজেক্ট'),
                      style: GoogleFonts.hindSiliguri(
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.cFABC1D,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.c10B981.withValues(alpha: 0.22),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Text(
                  project.isCompleted
                      ? tr('Completed', 'সম্পন্ন')
                      : tr('Active', 'চলমান'),
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.c00E676,
                  ),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(14.h),
          Text(
            project.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.hindSiliguri(
              fontSize: 19.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.cFFFFFF,
              height: 1.2,
            ),
          ),
          UIHelper.verticalSpace(4.h),
          Row(
            children: [
              Icon(
                Icons.business_rounded,
                size: 13.sp,
                color: AppColors.c94A3B8,
              ),
              UIHelper.horizontalSpace(5.w),
              Expanded(
                child: Text(
                  project.clientName ?? 'Direct client',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 12.sp,
                    color: AppColors.c94A3B8,
                  ),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(14.h),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: AppColors.cFFFFFF.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: AppColors.cFFFFFF.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('TOTAL VALUE', 'মোট মূল্য'),
                        style: GoogleFonts.hindSiliguri(
                          fontSize: 9.5.sp,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                          color: AppColors.c94A3B8,
                        ),
                      ),
                      UIHelper.verticalSpace(2.h),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          formatCurrency(project.totalValue),
                          style: GoogleFonts.hindSiliguri(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.cFFFFFF,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              UIHelper.horizontalSpace(10.w),
              Expanded(
                child: Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: AppColors.cFFFFFF.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: AppColors.cFFFFFF.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tr('REMAINING DUE', 'বাকি টাকা'),
                        style: GoogleFonts.hindSiliguri(
                          fontSize: 9.5.sp,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                          color: AppColors.c94A3B8,
                        ),
                      ),
                      UIHelper.verticalSpace(2.h),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          formatCurrency(project.dueAmount),
                          style: GoogleFonts.hindSiliguri(
                            fontSize: 17.sp,
                            fontWeight: FontWeight.w700,
                            color: project.dueAmount > 0
                                ? AppColors.cFABC1D
                                : AppColors.c00E676,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          UIHelper.verticalSpace(14.h),
          _DarkProgressRow(
            label: tr(
              'Work Progress (${project.doneTasks}/${project.totalTasks} tasks)',
              'কাজের অগ্রগতি (${project.doneTasks}/${project.totalTasks} টাস্ক)',
            ),
            percent: workPct,
            barColor: const Color(0xFF3B82F6),
          ),
          UIHelper.verticalSpace(10.h),
          _DarkProgressRow(
            label: tr(
              'Payment Progress (${formatCurrency(project.paidAmount)})',
              'পেমেন্ট অগ্রগতি (${formatCurrency(project.paidAmount)})',
            ),
            percent: payPct,
            barColor: AppColors.c00BC7D,
          ),
          UIHelper.verticalSpace(16.h),
          Row(
            children: [
              Text(
                project.endDate != null
                    ? '${tr('Due', 'ডেডলাইন')} ${formatDisplayDate(project.endDate)}'
                    : tr('Ongoing project', 'চলমান প্রজেক্ট'),
                style: GoogleFonts.hindSiliguri(
                  fontSize: 11.5.sp,
                  color: AppColors.c94A3B8,
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: onOpenProject,
                borderRadius: BorderRadius.circular(24.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cFFFFFF,
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        tr('Open Project', 'প্রজেক্ট খুলুন'),
                        style: GoogleFonts.hindSiliguri(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.c0B1220,
                        ),
                      ),
                      UIHelper.horizontalSpace(4.w),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 14.sp,
                        color: AppColors.c0B1220,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DarkProgressRow extends StatelessWidget {
  final String label;
  final double percent;
  final Color barColor;

  const _DarkProgressRow({
    required this.label,
    required this.percent,
    required this.barColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.hindSiliguri(
                  fontSize: 11.sp,
                  color: AppColors.cCBD5E1,
                ),
              ),
            ),
            Text(
              '${percent.round()}%',
              style: GoogleFonts.hindSiliguri(
                fontSize: 11.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.cFFFFFF,
              ),
            ),
          ],
        ),
        UIHelper.verticalSpace(5.h),
        ClipRRect(
          borderRadius: BorderRadius.circular(8.r),
          child: LinearProgressIndicator(
            value: (percent / 100.0).clamp(0.0, 1.0),
            minHeight: 6.h,
            backgroundColor: AppColors.cFFFFFF.withValues(alpha: 0.12),
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ],
    );
  }
}
