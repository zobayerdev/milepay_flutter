import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/common_widgets/filter_chip_row.dart';
import 'package:milepay_flutter/common_widgets/no_data_widget.dart';
import 'package:milepay_flutter/common_widgets/waiting_widget.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/features/meetings/model/meeting_model.dart';
import 'package:milepay_flutter/features/meetings/widget/meeting_card.dart';
import 'package:milepay_flutter/features/meetings/widget/meeting_form_sheet.dart';
import 'package:milepay_flutter/helpers/app_lang.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/helpers/loading_helper.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';
import 'package:milepay_flutter/networks/api_acess.dart';

class MeetingsScreen extends StatefulWidget {
  const MeetingsScreen({super.key});

  @override
  State<MeetingsScreen> createState() => _MeetingsScreenState();
}

class _MeetingsScreenState extends State<MeetingsScreen> {
  String _statusFilter = 'all';

  @override
  void initState() {
    super.initState();
    final cached = getMeetingsRxObj.dataFetcher.valueOrNull;
    if (cached is! Map || cached.isEmpty) {
      getMeetingsRxObj.fetchMeetings(silent: true);
    }
  }

  void _toggleStatus(MeetingModel meeting) {
    final nextStatus = meeting.isCompleted ? 'scheduled' : 'completed';
    putMeetingRxObj
        .put(id: meeting.id, status: nextStatus)
        .waitingForFutureWithoutBg()
        .then((isSuccess) {
          if (isSuccess == true) {
            getMeetingsRxObj.fetchMeetings();
            getDashboardRxObj.fetchDashboard();
          }
        });
  }

  Future<void> _deleteMeeting(MeetingModel meeting) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: 'Delete Meeting',
      message: 'Remove "${meeting.title}"?',
    );
    if (!confirmed) return;
    deleteMeetingRxObj
        .deleteMeeting(id: meeting.id)
        .waitingForFutureWithoutBg()
        .then((isSuccess) {
          if (isSuccess == true) {
            getMeetingsRxObj.fetchMeetings();
            getDashboardRxObj.fetchDashboard();
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLang.notifier,
      builder: (context, _, _) {
        return Scaffold(
          backgroundColor: AppColors.cF9FAFB,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Meetings', 'মিটিংসমূহ'),
                        style: TextFontStyle.textStyle22c141A37Urbanist700,
                      ),
                      InkWell(
                        onTap: () => showMeetingFormSheet(context),
                        borderRadius: BorderRadius.circular(12.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 8.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.c10B981,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.add_rounded,
                                color: AppColors.cFFFFFF,
                                size: 18.sp,
                              ),
                              UIHelper.horizontalSpace(4.w),
                              Text(
                                tr('New', 'নতুন'),
                                style: TextFontStyle
                                    .textStyle14cFFFFFFUrbanist600,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 6.h,
                  ),
                  child: FilterChipRow(
                    selectedValue: _statusFilter,
                    options: [
                      FilterOption(value: 'all', label: tr('All', 'সব')),
                      FilterOption(
                        value: 'scheduled',
                        label: tr('Scheduled', 'নির্ধারিত'),
                      ),
                      FilterOption(
                        value: 'completed',
                        label: tr('Completed', 'সম্পন্ন'),
                      ),
                    ],
                    onSelected: (value) =>
                        setState(() => _statusFilter = value),
                  ),
                ),
                UIHelper.verticalSpace(6.h),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.c10B981,
                    onRefresh: () =>
                        getMeetingsRxObj.fetchMeetings(force: true),
                    child: StreamBuilder(
                      stream: getMeetingsRxObj.fillData,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                                ConnectionState.waiting &&
                            !snapshot.hasData) {
                          return const WaitingWidget();
                        }

                        final raw = snapshot.data;
                        final all = raw is Map
                            ? MeetingModel.listFromResponse(raw)
                            : <MeetingModel>[];
                        final filtered = all.where((m) {
                          if (_statusFilter == 'scheduled') {
                            return !m.isCompleted;
                          }
                          if (_statusFilter == 'completed') {
                            return m.isCompleted;
                          }
                          return true;
                        }).toList();

                        if (filtered.isEmpty) {
                          return ListView(
                            children: [
                              UIHelper.verticalSpace(90.h),
                              NoDataWidget(
                                title: tr(
                                  'No Meetings Found',
                                  'কোনো মিটিং পাওয়া যায়নি',
                                ),
                                subtitle: tr(
                                  'Schedule a client call or review meeting.',
                                  'নতুন ক্লায়েন্ট মিটিং শিডিউল করুন।',
                                ),
                                icon: Icon(
                                  Icons.event_outlined,
                                  size: 48.sp,
                                  color: AppColors.c9CA3AF,
                                ),
                              ),
                            ],
                          );
                        }

                        return ListView.separated(
                          padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 100.h),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              UIHelper.verticalSpace(12.h),
                          itemBuilder: (context, index) {
                            final meeting = filtered[index];
                            return MeetingCard(
                              meeting: meeting,
                              onToggleStatus: () => _toggleStatus(meeting),
                              onEdit: () => showMeetingFormSheet(
                                context,
                                meeting: meeting,
                              ),
                              onDelete: () => _deleteMeeting(meeting),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
