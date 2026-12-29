import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/common_widgets/custom_button.dart';
import 'package:milepay_flutter/common_widgets/custom_textform_field.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/features/clients/model/client_model.dart';
import 'package:milepay_flutter/helpers/loading_helper.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';
import 'package:milepay_flutter/networks/api_acess.dart';

Future<void> showClientFormSheet(BuildContext context, {ClientModel? client}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
      child: ClientFormSheet(client: client),
    ),
  );
}

class ClientFormSheet extends StatefulWidget {
  final ClientModel? client;

  const ClientFormSheet({super.key, this.client});

  @override
  State<ClientFormSheet> createState() => _ClientFormSheetState();
}

class _ClientFormSheetState extends State<ClientFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _companyController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;

  bool get _isEditing => widget.client != null;

  @override
  void initState() {
    super.initState();
    final c = widget.client;
    _nameController = TextEditingController(text: c?.name ?? '');
    _phoneController = TextEditingController(text: c?.phone ?? '');
    _companyController = TextEditingController(text: c?.company ?? '');
    _emailController = TextEditingController(text: c?.email ?? '');
    _addressController = TextEditingController(text: c?.address ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _companyController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final navigator = Navigator.of(context);
    final future = _isEditing
        ? putClientRxObj.put(
            id: widget.client!.id,
            name: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
            company: _companyController.text.trim(),
            email: _emailController.text.trim(),
            address: _addressController.text.trim(),
          )
        : postClientRxObj.post(
            name: _nameController.text.trim(),
            phone: _phoneController.text.trim(),
            company: _companyController.text.trim(),
            email: _emailController.text.trim(),
            address: _addressController.text.trim(),
          );

    future.waitingForFutureWithoutBg().then((isSuccess) {
      if (isSuccess == true) {
        getClientsRxObj.fetchClients();
        if (_isEditing) {
          getClientDetailsRxObj.fetchClientDetails(id: widget.client!.id);
        }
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
                _isEditing ? 'Edit Client' : 'Add Client',
                style: TextFontStyle.textStyle18c141A37Urbanist600,
              ),
              UIHelper.verticalSpace(14.h),
              CustomTextFormField(
                title: 'Name *',
                hintText: 'Client full name',
                controller: _nameController,
                fillColor: AppColors.cF9FAFB,
                borderColor: AppColors.cE5E7EB,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              UIHelper.verticalSpace(12.h),
              CustomTextFormField(
                title: 'Phone *',
                hintText: '01XXXXXXXXX',
                controller: _phoneController,
                inputType: TextInputType.phone,
                fillColor: AppColors.cF9FAFB,
                borderColor: AppColors.cE5E7EB,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              UIHelper.verticalSpace(12.h),
              CustomTextFormField(
                title: 'Company',
                hintText: 'Company or brand name',
                controller: _companyController,
                fillColor: AppColors.cF9FAFB,
                borderColor: AppColors.cE5E7EB,
              ),
              UIHelper.verticalSpace(12.h),
              CustomTextFormField(
                title: 'Email',
                hintText: 'client@example.com',
                controller: _emailController,
                inputType: TextInputType.emailAddress,
                fillColor: AppColors.cF9FAFB,
                borderColor: AppColors.cE5E7EB,
              ),
              UIHelper.verticalSpace(12.h),
              CustomTextFormField(
                title: 'Address',
                hintText: 'City, area or full address',
                controller: _addressController,
                minLine: 2,
                maxline: 3,
                fillColor: AppColors.cF9FAFB,
                borderColor: AppColors.cE5E7EB,
              ),
              UIHelper.verticalSpace(20.h),
              CustomButton(
                name: _isEditing ? 'Update Client' : 'Save Client',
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
