import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/common_widgets/custom_button.dart';
import 'package:milepay_flutter/common_widgets/custom_textform_field.dart';
import 'package:milepay_flutter/common_widgets/filter_chip_row.dart';
import 'package:milepay_flutter/common_widgets/milepay_app_bar.dart';
import 'package:milepay_flutter/common_widgets/status_badge.dart';
import 'package:milepay_flutter/common_widgets/waiting_widget.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/features/projects/model/project_model.dart';
import 'package:milepay_flutter/features/projects/model/task_model.dart';
import 'package:milepay_flutter/features/projects/widget/task_item_tile.dart';
import 'package:milepay_flutter/features/transactions/model/transaction_model.dart';
import 'package:milepay_flutter/features/transactions/widget/transaction_card.dart';
import 'package:milepay_flutter/helpers/all_routes.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/helpers/loading_helper.dart';
import 'package:milepay_flutter/helpers/navigation_service.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';
import 'package:milepay_flutter/networks/api_acess.dart';

class ProjectDetailsScreen extends StatefulWidget {
  final int projectId;

  const ProjectDetailsScreen({super.key, required this.projectId});

  @override
  State<ProjectDetailsScreen> createState() => _ProjectDetailsScreenState();
}

class _ProjectDetailsScreenState extends State<ProjectDetailsScreen> {
  final _taskController = TextEditingController();
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _taskController.dispose();
    super.dispose();
  }

  Future<void> _refresh({bool force = false}) async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    final results = await Future.wait([
      getProjectDetailsRxObj.fetchProjectDetails(id: widget.projectId),
      getTasksRxObj.fetchTasks(projectId: widget.projectId),
      getTransactionsRxObj.fetchTransactions(silent: true, force: force),
    ]);

    if (!mounted) return;
    final detailsOk = results[0];
    setState(() {
      _isLoading = false;
      if (!detailsOk && _findCachedProject() == null) {
        _errorMessage = getProjectDetailsRxObj.message.isNotEmpty
            ? getProjectDetailsRxObj.message
            : 'Could not load project details.';
      }
    });
  }

  ProjectModel? _findCachedProject() {
    final listRaw = getProjectsRxObj.dataFetcher.valueOrNull;
    if (listRaw is Map) {
      for (final p in ProjectModel.listFromResponse(listRaw)) {
        if (p.id == widget.projectId) return p;
      }
    }
    return null;
  }

  void _addTask() {
    final title = _taskController.text.trim();
    if (title.isEmpty) return;
    postTaskRxObj
        .post(projectId: widget.projectId, title: title)
        .waitingForFutureWithoutBg()
        .then((isSuccess) {
          if (isSuccess == true) {
            _taskController.clear();
            Future.wait([
              getTasksRxObj.fetchTasks(projectId: widget.projectId),
              getProjectDetailsRxObj.fetchProjectDetails(id: widget.projectId),
              getProjectsRxObj.fetchProjects(silent: true, force: true),
            ]);
          }
        });
  }

  void _toggleTask(TaskModel task) {
    putTaskRxObj
        .toggle(id: task.id, isDone: !task.isDone)
        .waitingForFutureWithoutBg()
        .then((isSuccess) {
          if (isSuccess == true) {
            Future.wait([
              getTasksRxObj.fetchTasks(projectId: widget.projectId),
              getProjectDetailsRxObj.fetchProjectDetails(id: widget.projectId),
              getProjectsRxObj.fetchProjects(silent: true, force: true),
            ]);
          }
        });
  }

  Future<void> _deleteTask(TaskModel task) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: 'Delete Task',
      message: 'Remove "${task.title}" from this project?',
    );
    if (!confirmed) return;
    deleteTaskRxObj.deleteTask(id: task.id).waitingForFutureWithoutBg().then((
      isSuccess,
    ) {
      if (isSuccess == true) {
        Future.wait([
          getTasksRxObj.fetchTasks(projectId: widget.projectId),
          getProjectDetailsRxObj.fetchProjectDetails(id: widget.projectId),
          getProjectsRxObj.fetchProjects(silent: true, force: true),
        ]);
      }
    });
  }

  void _toggleProjectStatus(ProjectModel project) {
    final nextStatus = project.isCompleted ? 'running' : 'completed';
    putProjectRxObj
        .put(id: project.id, status: nextStatus)
        .waitingForFutureWithoutBg()
        .then((isSuccess) {
          if (isSuccess == true) {
            _refresh();
            getProjectsRxObj.fetchProjects();
            getDashboardRxObj.fetchDashboard();
          }
        });
  }

  Future<void> _deleteProject(ProjectModel project) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: 'Delete Project',
      message: 'Permanently delete "${project.title}"?',
    );
    if (!confirmed) return;
    deleteProjectRxObj
        .deleteProject(id: project.id)
        .waitingForFutureWithoutBg()
        .then((isSuccess) {
          if (isSuccess == true) {
            getProjectsRxObj.fetchProjects();
            getDashboardRxObj.fetchDashboard();
            NavigationService.goBackCall();
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cF9FAFB,
      body: SafeArea(
        child: StreamBuilder(
          stream: getProjectDetailsRxObj.fillData,
          builder: (context, snapshot) {
            final raw = snapshot.data;
            final detailProject = raw is Map
                ? ProjectModel.singleFromResponse(
                    raw,
                    expectedId: widget.projectId,
                  )
                : null;
            final matchedDetail =
                detailProject != null && detailProject.id == widget.projectId
                ? detailProject
                : null;
            final project = matchedDetail ?? _findCachedProject();

            if (project == null) {
              if (_isLoading) {
                return Column(
                  children: const [
                    MilePayAppBar(title: 'Project Details'),
                    Expanded(child: WaitingWidget()),
                  ],
                );
              }
              return Column(
                children: [
                  const MilePayAppBar(title: 'Project Details'),
                  Expanded(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.w),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              size: 46.sp,
                              color: AppColors.c9CA3AF,
                            ),
                            UIHelper.verticalSpace(12.h),
                            Text(
                              _errorMessage ?? 'Project details not found.',
                              textAlign: TextAlign.center,
                              style: TextFontStyle
                                  .textStyle14c141A37Urbanist700,
                            ),
                            UIHelper.verticalSpace(6.h),
                            Text(
                              'Project ID: ${widget.projectId}',
                              style: TextFontStyle
                                  .textStyle12c6B7280Urbanist400,
                            ),
                            UIHelper.verticalSpace(16.h),
                            ElevatedButton.icon(
                              onPressed: _refresh,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.c10B981,
                                foregroundColor: AppColors.cFFFFFF,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                              icon: Icon(Icons.refresh_rounded, size: 18.sp),
                              label: Text(
                                'Retry',
                                style: TextFontStyle
                                    .textStyle14cFFFFFFUrbanist600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }

            final embeddedTasks = matchedDetail != null && raw is Map
                ? ProjectModel.embeddedTasksFromResponse(
                    raw,
                    projectId: project.id,
                  )
                : const <TaskModel>[];
            final embeddedTransactions = matchedDetail != null && raw is Map
                ? ProjectModel.embeddedTransactionsFromResponse(
                    raw,
                    projectId: project.id,
                  )
                : const <TransactionModel>[];

            return Column(
              children: [
                MilePayAppBar(
                  title: project.title,
                  subtitle: project.clientName,
                  actions: [
                    IconButton(
                      onPressed: () => NavigationService.navigateToWithArgs(
                        Routes.projectFormScreen,
                        {'project': project},
                      ),
                      icon: Icon(
                        Icons.edit_outlined,
                        color: AppColors.c141A37,
                        size: 20.sp,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _deleteProject(project),
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.cDC2626,
                        size: 20.sp,
                      ),
                    ),
                  ],
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.c10B981,
                    onRefresh: _refresh,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 32.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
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
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    StatusBadge(
                                      label: project.isCompleted
                                          ? 'Completed'
                                          : 'Running',
                                      textColor: project.isCompleted
                                          ? AppColors.c2D874E
                                          : AppColors.c1360CA,
                                      backgroundColor: project.isCompleted
                                          ? AppColors.cDCFCE7
                                          : AppColors.cEFF6FF,
                                    ),
                                    Text(
                                      '${formatDisplayDate(project.startDate)} → ${formatDisplayDate(project.endDate)}',
                                      style: TextFontStyle
                                          .textStyle12c6B7280Urbanist400,
                                    ),
                                  ],
                                ),
                                UIHelper.verticalSpace(14.h),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Total',
                                            style: TextFontStyle
                                                .textStyle12c6B7280Urbanist400,
                                          ),
                                          Text(
                                            formatCurrency(project.totalValue),
                                            style: TextFontStyle
                                                .textStyle16c141A37Urbanist800,
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Paid',
                                            style: TextFontStyle
                                                .textStyle12c6B7280Urbanist400,
                                          ),
                                          Text(
                                            formatCurrency(project.paidAmount),
                                            style: TextFontStyle
                                                .textStyle16c141A37Urbanist800
                                                .copyWith(
                                                  color: AppColors.c10B981,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Due',
                                            style: TextFontStyle
                                                .textStyle12c6B7280Urbanist400,
                                          ),
                                          Text(
                                            formatCurrency(project.dueAmount),
                                            style: TextFontStyle
                                                .textStyle16c141A37Urbanist800
                                                .copyWith(
                                                  color: AppColors.cF59E0B,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                UIHelper.verticalSpace(14.h),
                                Text(
                                  'Work Progress (${project.workProgress.round()}%)',
                                  style: TextFontStyle
                                      .textStyle12c4B5563Urbanist400,
                                ),
                                UIHelper.verticalSpace(5.h),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8.r),
                                  child: LinearProgressIndicator(
                                    value: (project.workProgress / 100).clamp(
                                      0.0,
                                      1.0,
                                    ),
                                    minHeight: 8.h,
                                    backgroundColor: AppColors.cF3F4F6,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          AppColors.c1E90FF,
                                        ),
                                  ),
                                ),
                                UIHelper.verticalSpace(10.h),
                                Text(
                                  'Payment Progress (${project.paymentProgress.round()}%)',
                                  style: TextFontStyle
                                      .textStyle12c4B5563Urbanist400,
                                ),
                                UIHelper.verticalSpace(5.h),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8.r),
                                  child: LinearProgressIndicator(
                                    value: (project.paymentProgress / 100)
                                        .clamp(0.0, 1.0),
                                    minHeight: 8.h,
                                    backgroundColor: AppColors.cF3F4F6,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          AppColors.c10B981,
                                        ),
                                  ),
                                ),
                                UIHelper.verticalSpace(14.h),
                                CustomButton(
                                  name: project.isCompleted
                                      ? 'Reopen Project'
                                      : 'Mark as Completed',
                                  isPlainButton: true,
                                  color: project.isCompleted
                                      ? AppColors.cEFF6FF
                                      : AppColors.cDCFCE7,
                                  borderColor: project.isCompleted
                                      ? AppColors.cC7DDFB
                                      : AppColors.c80D997,
                                  borderRadius: 12.r,
                                  height: 44.h,
                                  textStyle: TextFontStyle
                                      .textStyle14c141A37Urbanist700
                                      .copyWith(
                                        color: project.isCompleted
                                            ? AppColors.c1360CA
                                            : AppColors.c2D874E,
                                      ),
                                  onCallBack: () =>
                                      _toggleProjectStatus(project),
                                ),
                              ],
                            ),
                          ),
                          if (project.credentialsNotes != null &&
                              project.credentialsNotes!.isNotEmpty) ...[
                            UIHelper.verticalSpace(18.h),
                            const SectionHeader(title: 'Credentials & Notes'),
                            UIHelper.verticalSpace(8.h),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(14.w),
                              decoration: BoxDecoration(
                                color: AppColors.cFFFFFF,
                                borderRadius: BorderRadius.circular(14.r),
                                border: Border.all(color: AppColors.cE5E7EB),
                              ),
                              child: SelectableText(
                                project.credentialsNotes!,
                                style:
                                    TextFontStyle.textStyle13c141A37Urbanist400,
                              ),
                            ),
                          ],
                          UIHelper.verticalSpace(20.h),
                          const SectionHeader(title: 'Task Checklist'),
                          UIHelper.verticalSpace(10.h),
                          Row(
                            children: [
                              Expanded(
                                child: CustomTextFormField(
                                  hintText: 'Add a new task...',
                                  controller: _taskController,
                                  borderColor: AppColors.cE5E7EB,
                                  fillColor: AppColors.cFFFFFF,
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _addTask(),
                                ),
                              ),
                              UIHelper.horizontalSpace(8.w),
                              InkWell(
                                onTap: _addTask,
                                borderRadius: BorderRadius.circular(12.r),
                                child: Container(
                                  width: 48.h,
                                  height: 48.h,
                                  decoration: BoxDecoration(
                                    color: AppColors.c10B981,
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  child: Icon(
                                    Icons.add_rounded,
                                    color: AppColors.cFFFFFF,
                                    size: 24.sp,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          UIHelper.verticalSpace(12.h),
                          StreamBuilder(
                            stream: getTasksRxObj.fillData,
                            builder: (context, taskSnap) {
                              final tRaw = taskSnap.data;
                              final apiTasks = tRaw is Map
                                  ? TaskModel.listFromResponse(tRaw)
                                        .where((t) => t.projectId == project.id)
                                        .toList()
                                  : <TaskModel>[];
                              final tasks = apiTasks.isNotEmpty
                                  ? apiTasks
                                  : embeddedTasks;

                              if (tasks.isEmpty) {
                                return Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.cFFFFFF,
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(
                                      color: AppColors.cE5E7EB,
                                    ),
                                  ),
                                  child: Text(
                                    'No tasks added yet.',
                                    textAlign: TextAlign.center,
                                    style: TextFontStyle
                                        .textStyle13c4B5563Urbanist500,
                                  ),
                                );
                              }

                              return ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: tasks.length,
                                separatorBuilder: (_, _) =>
                                    UIHelper.verticalSpace(8.h),
                                itemBuilder: (context, index) {
                                  final task = tasks[index];
                                  return TaskItemTile(
                                    task: task,
                                    onToggle: () => _toggleTask(task),
                                    onDelete: () => _deleteTask(task),
                                  );
                                },
                              );
                            },
                          ),
                          UIHelper.verticalSpace(22.h),
                          SectionHeader(
                            title: 'Linked Installments',
                            actionLabel: '+ Add',
                            onAction: () =>
                                NavigationService.navigateToWithArgs(
                                  Routes.transactionFormScreen,
                                  {'projectId': project.id, 'type': 'income'},
                                ),
                          ),
                          UIHelper.verticalSpace(10.h),
                          StreamBuilder(
                            stream: getTransactionsRxObj.fillData,
                            builder: (context, txSnap) {
                              final txRaw = txSnap.data;
                              final apiLinked = txRaw is Map
                                  ? TransactionModel.listFromResponse(txRaw)
                                        .where((t) => t.projectId == project.id)
                                        .toList()
                                  : <TransactionModel>[];
                              final linked = apiLinked.isNotEmpty
                                  ? apiLinked
                                  : embeddedTransactions;

                              if (linked.isEmpty) {
                                return Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(16.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.cFFFFFF,
                                    borderRadius: BorderRadius.circular(12.r),
                                    border: Border.all(
                                      color: AppColors.cE5E7EB,
                                    ),
                                  ),
                                  child: Text(
                                    'No installments linked to this project.',
                                    textAlign: TextAlign.center,
                                    style: TextFontStyle
                                        .textStyle13c4B5563Urbanist500,
                                  ),
                                );
                              }

                              return ListView.separated(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: linked.length,
                                separatorBuilder: (_, _) =>
                                    UIHelper.verticalSpace(10.h),
                                itemBuilder: (context, index) =>
                                    TransactionCard(
                                      transaction: linked[index],
                                      onEdit: () =>
                                          NavigationService.navigateToWithArgs(
                                            Routes.transactionFormScreen,
                                            {'transaction': linked[index]},
                                          ),
                                    ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
