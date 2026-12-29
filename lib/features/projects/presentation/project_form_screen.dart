import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/common_widgets/custom_button.dart';
import 'package:milepay_flutter/common_widgets/custom_textform_field.dart';
import 'package:milepay_flutter/common_widgets/milepay_app_bar.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/features/clients/model/client_model.dart';
import 'package:milepay_flutter/features/projects/model/project_model.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/helpers/loading_helper.dart';
import 'package:milepay_flutter/helpers/navigation_service.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';
import 'package:milepay_flutter/networks/api_acess.dart';

class ProjectFormScreen extends StatefulWidget {
  final ProjectModel? project;
  final int? preselectedClientId;

  const ProjectFormScreen({super.key, this.project, this.preselectedClientId});

  @override
  State<ProjectFormScreen> createState() => _ProjectFormScreenState();
}

class _ProjectFormScreenState extends State<ProjectFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _totalValueController;
  late final TextEditingController _startDateController;
  late final TextEditingController _endDateController;
  late final TextEditingController _notesController;
  int? _selectedClientId;

  bool get _isEditing => widget.project != null;

  @override
  void initState() {
    super.initState();
    final p = widget.project;
    _titleController = TextEditingController(text: p?.title ?? '');
    _totalValueController = TextEditingController(
      text: p != null ? p.totalValue.toStringAsFixed(0) : '',
    );
    _startDateController = TextEditingController(text: p?.startDate ?? '');
    _endDateController = TextEditingController(text: p?.endDate ?? '');
    _notesController = TextEditingController(text: p?.credentialsNotes ?? '');
    _selectedClientId = p?.clientId ?? widget.preselectedClientId;
    final cachedClients = getClientsRxObj.dataFetcher.valueOrNull;
    if (cachedClients is! Map || cachedClients.isEmpty) {
      getClientsRxObj.fetchClients(silent: true);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _totalValueController.dispose();
    _startDateController.dispose();
    _endDateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(TextEditingController controller) async {
    final initial = DateTime.tryParse(controller.text.trim());
    final picked = await pickAppDate(context, initialDate: initial);
    if (picked != null) {
      setState(() => controller.text = formatApiDate(picked));
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final totalValue = double.tryParse(_totalValueController.text.trim()) ?? 0;

    final future = _isEditing
        ? putProjectRxObj.put(
            id: widget.project!.id,
            clientId: _selectedClientId,
            title: _titleController.text.trim(),
            totalValue: totalValue,
            startDate: _startDateController.text.trim(),
            endDate: _endDateController.text.trim(),
            credentialsNotes: _notesController.text.trim(),
          )
        : postProjectRxObj.post(
            clientId: _selectedClientId,
            title: _titleController.text.trim(),
            totalValue: totalValue,
            startDate: _startDateController.text.trim(),
            endDate: _endDateController.text.trim(),
            credentialsNotes: _notesController.text.trim(),
          );

    future.waitingForFutureWithoutBg().then((isSuccess) {
      if (isSuccess == true) {
        getProjectsRxObj.fetchProjects();
        getDashboardRxObj.fetchDashboard();
        if (_isEditing) {
          getProjectDetailsRxObj.fetchProjectDetails(id: widget.project!.id);
        }
        NavigationService.goBackCall();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cF9FAFB,
      body: SafeArea(
        child: Column(
          children: [
            MilePayAppBar(title: _isEditing ? 'Edit Project' : 'New Project'),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Client', style: TextFontStyle.sfpro14w400Secondary),
                      UIHelper.verticalSpace(8.h),
                      StreamBuilder(
                        stream: getClientsRxObj.fillData,
                        builder: (context, snapshot) {
                          final raw = snapshot.data;
                          final clients = raw is Map
                              ? ClientModel.listFromResponse(raw)
                              : <ClientModel>[];
                          final validIds = clients.map((c) => c.id).toSet();
                          final selected = validIds.contains(_selectedClientId)
                              ? _selectedClientId
                              : null;

                          return DropdownButtonFormField<int?>(
                            initialValue: selected,
                            decoration: InputDecoration(
                              filled: true,
                              fillColor: AppColors.cFFFFFF,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 14.h,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                                borderSide: const BorderSide(
                                  color: AppColors.cE5E7EB,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                                borderSide: const BorderSide(
                                  color: AppColors.cE5E7EB,
                                ),
                              ),
                            ),
                            hint: Text(
                              'Select client',
                              style:
                                  TextFontStyle.textStyle14cA7A7A7Urbanist400,
                            ),
                            items: clients
                                .map(
                                  (c) => DropdownMenuItem<int?>(
                                    value: c.id,
                                    child: Text(
                                      c.name,
                                      style: TextFontStyle
                                          .textStyle14c141A37Urbanist500,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) =>
                                setState(() => _selectedClientId = value),
                          );
                        },
                      ),
                      UIHelper.verticalSpace(16.h),
                      CustomTextFormField(
                        title: 'Project Title *',
                        hintText: 'e.g. MilePay Mobile App',
                        controller: _titleController,
                        borderColor: AppColors.cE5E7EB,
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      UIHelper.verticalSpace(16.h),
                      CustomTextFormField(
                        title: 'Total Value (৳) *',
                        hintText: 'e.g. 50000',
                        controller: _totalValueController,
                        inputType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        borderColor: AppColors.cE5E7EB,
                        validator: (v) {
                          final amount = double.tryParse(v?.trim() ?? '');
                          if (amount == null || amount <= 0) {
                            return 'Enter a valid amount';
                          }
                          return null;
                        },
                      ),
                      UIHelper.verticalSpace(16.h),
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextFormField(
                              title: 'Start Date',
                              hintText: 'YYYY-MM-DD',
                              controller: _startDateController,
                              isRead: true,
                              borderColor: AppColors.cE5E7EB,
                              suffixIcon: Icon(
                                Icons.calendar_today_outlined,
                                size: 18.sp,
                                color: AppColors.c6B7280,
                              ),
                              ontap: () => _selectDate(_startDateController),
                            ),
                          ),
                          UIHelper.horizontalSpace(12.w),
                          Expanded(
                            child: CustomTextFormField(
                              title: 'End Date',
                              hintText: 'YYYY-MM-DD',
                              controller: _endDateController,
                              isRead: true,
                              borderColor: AppColors.cE5E7EB,
                              suffixIcon: Icon(
                                Icons.calendar_today_outlined,
                                size: 18.sp,
                                color: AppColors.c6B7280,
                              ),
                              ontap: () => _selectDate(_endDateController),
                            ),
                          ),
                        ],
                      ),
                      UIHelper.verticalSpace(16.h),
                      CustomTextFormField(
                        title: 'Credentials / Notes',
                        hintText: 'Hosting details, repo links, notes...',
                        controller: _notesController,
                        minLine: 4,
                        maxline: 6,
                        textInputAction: TextInputAction.newline,
                        borderColor: AppColors.cE5E7EB,
                      ),
                      UIHelper.verticalSpace(24.h),
                      CustomButton(
                        name: _isEditing ? 'Update Project' : 'Create Project',
                        isPlainButton: true,
                        color: AppColors.c10B981,
                        borderColor: AppColors.c10B981,
                        borderRadius: 14.r,
                        height: 52.h,
                        textStyle: TextFontStyle.textStyle16cFFFFFFUrbanist600,
                        onCallBack: _save,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
