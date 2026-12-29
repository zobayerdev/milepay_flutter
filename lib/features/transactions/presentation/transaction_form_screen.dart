import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/common_widgets/custom_button.dart';
import 'package:milepay_flutter/common_widgets/custom_textform_field.dart';
import 'package:milepay_flutter/common_widgets/filter_chip_row.dart';
import 'package:milepay_flutter/common_widgets/milepay_app_bar.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/features/projects/model/project_model.dart';
import 'package:milepay_flutter/features/transactions/model/transaction_model.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/helpers/loading_helper.dart';
import 'package:milepay_flutter/helpers/navigation_service.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';
import 'package:milepay_flutter/networks/api_acess.dart';

class TransactionFormScreen extends StatefulWidget {
  final TransactionModel? transaction;
  final int? preselectedProjectId;
  final String? preselectedType;

  const TransactionFormScreen({
    super.key,
    this.transaction,
    this.preselectedProjectId,
    this.preselectedType,
  });

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late final TextEditingController _methodController;
  late final TextEditingController _dueDateController;
  late final TextEditingController _paidDateController;
  late String _type;
  late String _status;
  int? _selectedProjectId;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    final tx = widget.transaction;
    _titleController = TextEditingController(text: tx?.title ?? '');
    _amountController = TextEditingController(
      text: tx != null ? tx.amount.toStringAsFixed(0) : '',
    );
    _methodController = TextEditingController(
      text: tx?.paymentMethod ?? 'bKash',
    );
    _dueDateController = TextEditingController(text: tx?.dueDate ?? '');
    _paidDateController = TextEditingController(
      text: tx?.paidDate ?? formatApiDate(DateTime.now()),
    );
    _type = tx?.type ?? widget.preselectedType ?? 'income';
    _status = tx?.status ?? 'paid';
    _selectedProjectId = tx?.projectId ?? widget.preselectedProjectId;
    final cachedProjects = getProjectsRxObj.dataFetcher.valueOrNull;
    if (cachedProjects is! Map || cachedProjects.isEmpty) {
      getProjectsRxObj.fetchProjects(silent: true);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _methodController.dispose();
    _dueDateController.dispose();
    _paidDateController.dispose();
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
    final amount = double.tryParse(_amountController.text.trim()) ?? 0;

    final future = _isEditing
        ? putTransactionRxObj.put(
            id: widget.transaction!.id,
            title: _titleController.text.trim(),
            amount: amount,
            paymentMethod: _methodController.text.trim(),
            status: _status,
            dueDate: _dueDateController.text.trim(),
            paidDate: _status == 'paid' ? _paidDateController.text.trim() : '',
          )
        : postTransactionRxObj.post(
            title: _titleController.text.trim(),
            amount: amount,
            type: _type,
            projectId: _type == 'income' ? _selectedProjectId : null,
            paymentMethod: _methodController.text.trim(),
            status: _status,
            dueDate: _dueDateController.text.trim(),
            paidDate: _status == 'paid' ? _paidDateController.text.trim() : '',
          );

    future.waitingForFutureWithoutBg().then((isSuccess) {
      if (isSuccess == true) {
        getTransactionsRxObj.fetchTransactions();
        getDashboardRxObj.fetchDashboard();
        getProjectsRxObj.fetchProjects();
        if (_selectedProjectId != null) {
          getProjectDetailsRxObj.fetchProjectDetails(id: _selectedProjectId!);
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
            MilePayAppBar(
              title: _isEditing ? 'Edit Transaction' : 'New Transaction',
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 32.h),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!_isEditing) ...[
                        Text(
                          'Transaction Type',
                          style: TextFontStyle.sfpro14w400Secondary,
                        ),
                        UIHelper.verticalSpace(8.h),
                        FilterChipRow(
                          selectedValue: _type,
                          options: const [
                            FilterOption(value: 'income', label: 'Income'),
                            FilterOption(value: 'expense', label: 'Expense'),
                          ],
                          onSelected: (value) => setState(() => _type = value),
                        ),
                        UIHelper.verticalSpace(16.h),
                      ],
                      if (_type == 'income' && !_isEditing) ...[
                        Text(
                          'Linked Project (Optional)',
                          style: TextFontStyle.sfpro14w400Secondary,
                        ),
                        UIHelper.verticalSpace(8.h),
                        StreamBuilder(
                          stream: getProjectsRxObj.fillData,
                          builder: (context, snapshot) {
                            final raw = snapshot.data;
                            final projects = raw is Map
                                ? ProjectModel.listFromResponse(raw)
                                : <ProjectModel>[];
                            final validIds = projects.map((p) => p.id).toSet();
                            final selected =
                                validIds.contains(_selectedProjectId)
                                ? _selectedProjectId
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
                                'Select project',
                                style:
                                    TextFontStyle.textStyle14cA7A7A7Urbanist400,
                              ),
                              items: projects
                                  .map(
                                    (p) => DropdownMenuItem<int?>(
                                      value: p.id,
                                      child: Text(
                                        p.title,
                                        style: TextFontStyle
                                            .textStyle14c141A37Urbanist500,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) =>
                                  setState(() => _selectedProjectId = value),
                            );
                          },
                        ),
                        UIHelper.verticalSpace(16.h),
                      ],
                      CustomTextFormField(
                        title: 'Title *',
                        hintText: _type == 'income'
                            ? 'e.g. Advance Payment'
                            : 'e.g. Hosting Renewal',
                        controller: _titleController,
                        borderColor: AppColors.cE5E7EB,
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                      UIHelper.verticalSpace(16.h),
                      CustomTextFormField(
                        title: 'Amount (৳) *',
                        hintText: 'e.g. 15000',
                        controller: _amountController,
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
                      CustomTextFormField(
                        title: 'Payment Method',
                        hintText: 'bKash, Nagad, Bank, Cash...',
                        controller: _methodController,
                        borderColor: AppColors.cE5E7EB,
                      ),
                      UIHelper.verticalSpace(16.h),
                      Text(
                        'Payment Status',
                        style: TextFontStyle.sfpro14w400Secondary,
                      ),
                      UIHelper.verticalSpace(8.h),
                      FilterChipRow(
                        selectedValue: _status,
                        options: const [
                          FilterOption(value: 'paid', label: 'Paid'),
                          FilterOption(value: 'pending', label: 'Pending'),
                        ],
                        onSelected: (value) => setState(() => _status = value),
                      ),
                      UIHelper.verticalSpace(16.h),
                      Row(
                        children: [
                          Expanded(
                            child: CustomTextFormField(
                              title: 'Due Date',
                              hintText: 'YYYY-MM-DD',
                              controller: _dueDateController,
                              isRead: true,
                              borderColor: AppColors.cE5E7EB,
                              suffixIcon: Icon(
                                Icons.calendar_today_outlined,
                                size: 18.sp,
                                color: AppColors.c6B7280,
                              ),
                              ontap: () => _selectDate(_dueDateController),
                            ),
                          ),
                          if (_status == 'paid') ...[
                            UIHelper.horizontalSpace(12.w),
                            Expanded(
                              child: CustomTextFormField(
                                title: 'Paid Date',
                                hintText: 'YYYY-MM-DD',
                                controller: _paidDateController,
                                isRead: true,
                                borderColor: AppColors.cE5E7EB,
                                suffixIcon: Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18.sp,
                                  color: AppColors.c6B7280,
                                ),
                                ontap: () => _selectDate(_paidDateController),
                              ),
                            ),
                          ],
                        ],
                      ),
                      UIHelper.verticalSpace(24.h),
                      CustomButton(
                        name: _isEditing
                            ? 'Update Transaction'
                            : 'Save Transaction',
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
