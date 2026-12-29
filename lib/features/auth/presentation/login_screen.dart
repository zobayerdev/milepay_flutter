import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/common_widgets/custom_button.dart';
import 'package:milepay_flutter/common_widgets/custom_textform_field.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/constants/validator.dart';
import 'package:milepay_flutter/features/auth/widget/login_brand_panel.dart';
import 'package:milepay_flutter/features/auth/widget/login_grid_background.dart';
import 'package:milepay_flutter/helpers/all_routes.dart';
import 'package:milepay_flutter/helpers/loading_helper.dart';
import 'package:milepay_flutter/helpers/navigation_service.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';
import 'package:milepay_flutter/networks/api_acess.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitLogin() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    postLoginRxObj
        .post(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        )
        .waitingForFutureWithoutBg()
        .then((isSuccess) {
          if (isSuccess == true) {
            NavigationService.navigateToUntilReplacement(
              Routes.mainNavigationScreen,
            );
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LoginGridBackground(
        child: SafeArea(
          child: Stack(
            children: [
              Positioned(
                top: 12.h,
                left: 16.w,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cFFFFFF.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: AppColors.cFFFFFF.withValues(alpha: 0.9),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7.w,
                        height: 7.w,
                        decoration: const BoxDecoration(
                          color: AppColors.c10B981,
                          shape: BoxShape.circle,
                        ),
                      ),
                      UIHelper.horizontalSpace(6.w),
                      Text(
                        'MilePay Workspace',
                        style: TextFontStyle.textStyle12c344054Urbanist500,
                      ),
                    ],
                  ),
                ),
              ),
              Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(16.w, 56.h, 16.w, 56.h),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 880),
                    child: Container(
                      padding: EdgeInsets.all(14.w),
                      decoration: BoxDecoration(
                        color: AppColors.cFFFFFF,
                        borderRadius: BorderRadius.circular(26.r),
                        border: Border.all(
                          color: AppColors.cFFFFFF.withValues(alpha: 0.9),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.c0F172A.withValues(alpha: 0.10),
                            blurRadius: 34,
                            offset: const Offset(0, 14),
                          ),
                        ],
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth >= 680;
                          final formContent = Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: isWide ? 28.w : 10.w,
                              vertical: isWide ? 24.h : 18.h,
                            ),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 12.w,
                                        vertical: 5.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.cECFDF5,
                                        borderRadius: BorderRadius.circular(
                                          20.r,
                                        ),
                                        border: Border.all(
                                          color: AppColors.cD1FAE5,
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 6.w,
                                            height: 6.w,
                                            decoration: const BoxDecoration(
                                              color: AppColors.c10B981,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          UIHelper.horizontalSpace(6.w),
                                          Text(
                                            'Secure Workspace Access',
                                            style: TextFontStyle
                                                .textStyle12c0F766EAnekBangla600,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  UIHelper.verticalSpace(14.h),
                                  RichText(
                                    text: TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'Sign in to Mile',
                                          style: TextFontStyle
                                              .textStyle26c0F172AAnekBangla700,
                                        ),
                                        TextSpan(
                                          text: 'Pay',
                                          style: TextFontStyle
                                              .textStyle26c0F766EAnekBangla700,
                                        ),
                                      ],
                                    ),
                                  ),
                                  UIHelper.verticalSpace(4.h),
                                  Text(
                                    'আপনার ইমেইল এবং পাসওয়ার্ড দিয়ে লগইন করুন',
                                    style: TextFontStyle
                                        .textStyle13c4B5563Urbanist500,
                                  ),
                                  UIHelper.verticalSpace(22.h),
                                  CustomTextFormField(
                                    title: 'Email',
                                    hintText: 'you@example.com',
                                    controller: _emailController,
                                    inputType: TextInputType.emailAddress,
                                    borderColor: AppColors.cE5E7EB,
                                    fillColor: AppColors.cF9FAFB,
                                    prefixIcon: Icon(
                                      Icons.email_outlined,
                                      size: 19.sp,
                                      color: AppColors.c94A3B8,
                                    ),
                                    validator: Validator.validateEmail,
                                  ),
                                  UIHelper.verticalSpace(16.h),
                                  CustomTextFormField(
                                    title: 'Password',
                                    hintText: 'Enter your password',
                                    controller: _passwordController,
                                    isPass: true,
                                    isObsecure: true,
                                    textInputAction: TextInputAction.done,
                                    borderColor: AppColors.cE5E7EB,
                                    fillColor: AppColors.cF9FAFB,
                                    prefixIcon: Icon(
                                      Icons.lock_outline_rounded,
                                      size: 19.sp,
                                      color: AppColors.c94A3B8,
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return 'Password is required';
                                      }
                                      return null;
                                    },
                                    onFieldSubmitted: (_) => _submitLogin(),
                                  ),
                                  UIHelper.verticalSpace(22.h),
                                  CustomButton(
                                    name: 'Sign in',
                                    isPlainButton: true,
                                    color: AppColors.c0B1220,
                                    borderColor: AppColors.c0B1220,
                                    borderRadius: 100.r,
                                    height: 50.h,
                                    suffixImage: Icon(
                                      Icons.arrow_forward_rounded,
                                      color: AppColors.cFFFFFF,
                                      size: 18.sp,
                                    ),
                                    textStyle: TextFontStyle
                                        .textStyle15cFFFFFFUrbanist600,
                                    onCallBack: _submitLogin,
                                  ),
                                  UIHelper.verticalSpace(22.h),
                                  const Divider(
                                    height: 1,
                                    color: AppColors.cF3F4F6,
                                  ),
                                  UIHelper.verticalSpace(12.h),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.verified_user_outlined,
                                            size: 15.sp,
                                            color: AppColors.c10B981,
                                          ),
                                          UIHelper.horizontalSpace(5.w),
                                          Text(
                                            'Protected Session',
                                            style: TextFontStyle
                                                .textStyle12c6B7280Urbanist400,
                                          ),
                                        ],
                                      ),
                                      Text(
                                        '© 2026 MilePay',
                                        style: TextFontStyle
                                            .textStyle12c6B7280Urbanist400,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );

                          if (isWide) {
                            return IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Expanded(
                                    flex: 5,
                                    child: LoginBrandPanel(),
                                  ),
                                  Expanded(flex: 6, child: formContent),
                                ],
                              ),
                            );
                          }

                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const LoginBrandPanel(compact: true),
                              formContent,
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 12.h,
                right: 16.w,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cFFFFFF.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: AppColors.cFFFFFF.withValues(alpha: 0.9),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        size: 14.sp,
                        color: AppColors.c0F766E,
                      ),
                      UIHelper.horizontalSpace(5.w),
                      Text(
                        'Encrypted Workspace',
                        style: TextFontStyle.textStyle12c344054Urbanist500,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
