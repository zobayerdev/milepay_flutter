import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/common_widgets/filter_chip_row.dart';
import 'package:milepay_flutter/common_widgets/no_data_widget.dart';
import 'package:milepay_flutter/common_widgets/waiting_widget.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/features/projects/model/project_model.dart';
import 'package:milepay_flutter/features/projects/widget/project_card.dart';
import 'package:milepay_flutter/helpers/all_routes.dart';
import 'package:milepay_flutter/helpers/app_lang.dart';
import 'package:milepay_flutter/helpers/navigation_service.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';
import 'package:milepay_flutter/networks/api_acess.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  String _statusFilter = 'all';

  @override
  void initState() {
    super.initState();
    final cached = getProjectsRxObj.dataFetcher.valueOrNull;
    if (cached is! Map || cached.isEmpty) {
      getProjectsRxObj.fetchProjects(silent: true);
    }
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
                        tr('Projects', 'প্রজেক্টসমূহ'),
                        style: TextFontStyle.textStyle22c141A37Urbanist700,
                      ),
                      InkWell(
                        onTap: () => NavigationService.navigateTo(
                          Routes.projectFormScreen,
                        ),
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
                        value: 'running',
                        label: tr('Running', 'চলমান'),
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
                    onRefresh: () => getProjectsRxObj.fetchProjects(force: true),
                    child: StreamBuilder(
                      stream: getProjectsRxObj.fillData,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                                ConnectionState.waiting &&
                            !snapshot.hasData) {
                          return const WaitingWidget();
                        }

                        final raw = snapshot.data;
                        final allProjects = raw is Map
                            ? ProjectModel.listFromResponse(raw)
                            : <ProjectModel>[];
                        final filtered = allProjects.where((p) {
                          if (_statusFilter == 'running') return !p.isCompleted;
                          if (_statusFilter == 'completed') {
                            return p.isCompleted;
                          }
                          return true;
                        }).toList();

                        if (filtered.isEmpty) {
                          return ListView(
                            children: [
                              UIHelper.verticalSpace(90.h),
                              NoDataWidget(
                                title: tr(
                                  'No Projects Found',
                                  'কোনো প্রজেক্ট পাওয়া যায়নি',
                                ),
                                subtitle: tr(
                                  'Create a new project to track tasks and payments.',
                                  'টাস্ক ও পেমেন্ট ট্র্যাক করতে নতুন প্রজেক্ট তৈরি করুন।',
                                ),
                                icon: Icon(
                                  Icons.work_outline_rounded,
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
                            final project = filtered[index];
                            return ProjectCard(
                              project: project,
                              onTap: () => NavigationService.navigateToWithArgs(
                                Routes.projectDetailsScreen,
                                {'id': project.id},
                              ),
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
