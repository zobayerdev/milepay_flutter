import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/common_widgets/custom_button.dart';
import 'package:milepay_flutter/common_widgets/custom_textform_field.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/features/clients/model/client_model.dart';
import 'package:milepay_flutter/features/meetings/model/meeting_model.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/helpers/loading_helper.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';
import 'package:milepay_flutter/networks/api_acess.dart';

Future<void> showMeetingFormSheet(
  BuildContext context, {
  MeetingModel? meeting,
  int? preselectedClientId,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: MeetingFormSheet(
        meeting: meeting,
        preselectedClientId: preselectedClientId,
      ),
    ),
  );
}

class MeetingFormSheet extends StatefulWidget {
  final MeetingModel? meeting;
  final int? preselectedClientId;

  const MeetingFormSheet({super.key, this.meeting, this.preselectedClientId});

  @override
  State<MeetingFormSheet> createState() => _MeetingFormSheetState();
}

class _MeetingFormSheetState extends State<MeetingFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _topicController;
  late final TextEditingController _dateController;
  late final TextEditingController _timeController;
  late String _apiTime;
  int? _selectedClientId;

  bool get _isEditing => widget.meeting != null;

  @override
  void initState() {
    super.initState();
    final m = widget.meeting;
    _topicController = TextEditingController(text: m?.title ?? '');
    _dateController = TextEditingController(
      text: m?.meetingDate ?? formatApiDate(DateTime.now()),
    );
    final rawTime = m?.meetingTime?.trim();
    _apiTime = (rawTime != null && rawTime.isNotEmpty) ? rawTime : '10:00:00';
    _timeController = TextEditingController(text: formatDisplayTime(_apiTime));
    _selectedClientId = m?.clientId ?? widget.preselectedClientId;
    final cachedClients = getClientsRxObj.dataFetcher.valueOrNull;
    if (cachedClients is! Map || cachedClients.isEmpty) {
      getClientsRxObj.fetchClients(silent: true);
    }
  }

  @override
  void dispose() {
    _topicController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await pickAppDate(
      context,
      initialDate: DateTime.tryParse(_dateController.text.trim()),
    );
    if (picked != null) {
      setState(() => _dateController.text = formatApiDate(picked));
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: parseTimeOfDay(_apiTime) ?? TimeOfDay.now(),
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: false),
        child: child ?? const SizedBox.shrink(),
      ),
    );
    if (picked != null) {
      _apiTime = formatApiTime(picked);
      setState(() => _timeController.text = formatDisplayTime(_apiTime));
    }
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final navigator = Navigator.of(context);
    final future = _isEditing
        ? putMeetingRxObj.put(
            id: widget.meeting!.id,
            clientId: _selectedClientId,
            topic: _topicController.text.trim(),
            meetingDate: _dateController.text.trim(),
            meetingTime: _apiTime,
          )
        : postMeetingRxObj.post(
            clientId: _selectedClientId,
            topic: _topicController.text.trim(),
            meetingDate: _dateController.text.trim(),
            meetingTime: _apiTime,
            status: 'scheduled',
          );

    future.waitingForFutureWithoutBg().then((isSuccess) {
      if (isSuccess == true) {
        getMeetingsRxObj.fetchMeetings();
        getDashboardRxObj.fetchDashboard();
        navigator.pop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: 0.85.sh),
      padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
      decoration: BoxDecoration(
        color: AppColors.cFFFFFF,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                _isEditing ? 'Edit Meeting' : 'Schedule Meeting',
                style: TextFontStyle.textStyle18c141A37Urbanist600,
              ),
              UIHelper.verticalSpace(14.h),
              CustomTextFormField(
                title: 'Meeting Topic *',
                hintText: 'e.g. CRM Project Kickoff',
                controller: _topicController,
                fillColor: AppColors.cF9FAFB,
                borderColor: AppColors.cE5E7EB,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              UIHelper.verticalSpace(12.h),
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
                      fillColor: AppColors.cF9FAFB,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 12.h,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: const BorderSide(color: AppColors.cE5E7EB),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12.r),
                        borderSide: const BorderSide(color: AppColors.cE5E7EB),
                      ),
                    ),
                    hint: Text(
                      'Select client',
                      style: TextFontStyle.textStyle14cA7A7A7Urbanist400,
                    ),
                    items: clients
                        .map(
                          (c) => DropdownMenuItem<int?>(
                            value: c.id,
                            child: Text(
                              c.name,
                              style:
                                  TextFontStyle.textStyle14c141A37Urbanist500,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _selectedClientId = value),
                  );
                },
              ),
              UIHelper.verticalSpace(12.h),
              Row(
                children: [
                  Expanded(
                    child: CustomTextFormField(
                      title: 'Date',
                      hintText: 'YYYY-MM-DD',
                      controller: _dateController,
                      isRead: true,
                      fillColor: AppColors.cF9FAFB,
                      borderColor: AppColors.cE5E7EB,
                      suffixIcon: Icon(
                        Icons.calendar_today_outlined,
                        size: 18.sp,
                        color: AppColors.c6B7280,
                      ),
                      ontap: _pickDate,
                    ),
                  ),
                  UIHelper.horizontalSpace(12.w),
                  Expanded(
                    child: CustomTextFormField(
                      title: 'Time',
                      hintText: '10:00 AM',
                      controller: _timeController,
                      isRead: true,
                      fillColor: AppColors.cF9FAFB,
                      borderColor: AppColors.cE5E7EB,
                      suffixIcon: Icon(
                        Icons.schedule_rounded,
                        size: 18.sp,
                        color: AppColors.c6B7280,
                      ),
                      ontap: _pickTime,
                    ),
                  ),
                ],
              ),
              UIHelper.verticalSpace(20.h),
              CustomButton(
                name: _isEditing ? 'Update Meeting' : 'Save Meeting',
                isPlainButton: true,
                color: AppColors.c10B981,
                borderColor: AppColors.c10B981,
                borderRadius: 14.r,
                height: 50.h,
                textStyle: TextFontStyle.textStyle16cFFFFFFUrbanist600,
                onCallBack: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
