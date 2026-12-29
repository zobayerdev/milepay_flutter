import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/common_widgets/custom_button.dart';
import 'package:milepay_flutter/common_widgets/custom_toast.dart';
import 'package:milepay_flutter/common_widgets/milepay_app_bar.dart';
import 'package:milepay_flutter/constants/app_constants.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/helpers/all_routes.dart';
import 'package:milepay_flutter/helpers/app_lang.dart';
import 'package:milepay_flutter/helpers/di.dart';
import 'package:milepay_flutter/helpers/navigation_service.dart';
import 'package:milepay_flutter/helpers/offline_sync_service.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';
import 'package:milepay_flutter/networks/dio/dio.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  void _handleLogout() {
    appData.erase();
    OfflineSyncService.clearAll();
    AppLang.setLang(AppLang.en);
    DioSingleton.instance.create();
    customToastMessage(
      tr('Success', 'সফল'),
      tr('Logged out successfully.', 'সফলভাবে লগআউট হয়েছে।'),
    );
    NavigationService.navigateToUntilReplacement(Routes.logInScreen);
  }

  @override
  Widget build(BuildContext context) {
    final userName = appData.read(kKeyUserName)?.toString() ?? 'MilePay User';
    final userEmail = appData.read(kKeyUserEmail)?.toString() ?? '—';
    final userRole = appData.read(kKeyUserRole)?.toString() ?? 'Admin';
    final initial = userName.isNotEmpty ? userName[0].toUpperCase() : 'M';

    return ValueListenableBuilder<String>(
      valueListenable: AppLang.notifier,
      builder: (context, _, _) {
        return Scaffold(
          backgroundColor: AppColors.cF9FAFB,
          body: SafeArea(
            child: Column(
              children: [
                MilePayAppBar(
                  title: tr('Settings', 'সেটিংস'),
                  subtitle: tr(
                    'Account & app preferences',
                    'অ্যাকাউন্ট ও অ্যাপ পছন্দসমূহ',
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 8.h,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: EdgeInsets.all(18.w),
                          decoration: BoxDecoration(
                            color: AppColors.cFFFFFF,
                            borderRadius: BorderRadius.circular(18.r),
                            border: Border.all(color: AppColors.cE5E7EB),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 28.r,
                                backgroundColor: AppColors.cDCFCE7,
                                child: Text(
                                  initial,
                                  style: TextFontStyle
                                      .textStyle22c141A37Urbanist700
                                      .copyWith(color: AppColors.c10B981),
                                ),
                              ),
                              UIHelper.horizontalSpace(14.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      userName,
                                      style: TextFontStyle
                                          .textStyle16c141A37Urbanist800,
                                    ),
                                    UIHelper.verticalSpace(2.h),
                                    Text(
                                      userEmail,
                                      style: TextFontStyle
                                          .textStyle13c4B5563Urbanist500,
                                    ),
                                    UIHelper.verticalSpace(4.h),
                                    Text(
                                      userRole,
                                      style: TextFontStyle
                                          .textStyle12c00BC7DUrbanist500,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        UIHelper.verticalSpace(16.h),
                        Container(
                          decoration: BoxDecoration(
                            color: AppColors.cFFFFFF,
                            borderRadius: BorderRadius.circular(18.r),
                            border: Border.all(color: AppColors.cE5E7EB),
                          ),
                          child: Column(
                            children: [
                              ListTile(
                                leading: Icon(
                                  Icons.translate_rounded,
                                  color: AppColors.c0F766E,
                                  size: 22.sp,
                                ),
                                title: Text(
                                  tr('Language', 'ভাষা'),
                                  style: TextFontStyle
                                      .textStyle14c141A37Urbanist700,
                                ),
                                subtitle: Text(
                                  tr(
                                    'Switch between English & Bangla',
                                    'বাংলা ও ইংরেজির মধ্যে পরিবর্তন করুন',
                                  ),
                                  style: TextFontStyle
                                      .textStyle12c6B7280Urbanist400,
                                ),
                                trailing: const LanguageTogglePill(),
                              ),
                              const Divider(
                                height: 1,
                                color: AppColors.cE5E7EB,
                              ),
                              ValueListenableBuilder<int>(
                                valueListenable:
                                    OfflineSyncService.pendingCount,
                                builder: (context, pending, _) {
                                  return ValueListenableBuilder<bool>(
                                    valueListenable:
                                        OfflineSyncService.isOnline,
                                    builder: (context, online, _) {
                                      return ListTile(
                                        leading: Icon(
                                          online
                                              ? Icons.cloud_done_outlined
                                              : Icons.cloud_off_rounded,
                                          color: pending > 0
                                              ? AppColors.cF59E0B
                                              : (online
                                                    ? AppColors.c10B981
                                                    : AppColors.cDC2626),
                                          size: 22.sp,
                                        ),
                                        title: Text(
                                          tr(
                                            'Offline Sync',
                                            'অফলাইন সিঙ্ক',
                                          ),
                                          style: TextFontStyle
                                              .textStyle14c141A37Urbanist700,
                                        ),
                                        subtitle: Text(
                                          pending > 0
                                              ? tr(
                                                  '$pending changes waiting to sync',
                                                  '$pendingটি পরিবর্তন সিঙ্কের অপেক্ষায়',
                                                )
                                              : (online
                                                    ? tr(
                                                        'All data is synced',
                                                        'সব ডাটা সিঙ্ক করা আছে',
                                                      )
                                                    : tr(
                                                        'Offline mode active',
                                                        'অফলাইন মোড চালু আছে',
                                                      )),
                                          style: TextFontStyle
                                              .textStyle12c6B7280Urbanist400,
                                        ),
                                        trailing: Icon(
                                          Icons.sync_rounded,
                                          color: AppColors.c0F766E,
                                          size: 20.sp,
                                        ),
                                        onTap: () =>
                                            OfflineSyncService.checkAndSync(
                                              showFeedback: true,
                                            ),
                                      );
                                    },
                                  );
                                },
                              ),
                              const Divider(
                                height: 1,
                                color: AppColors.cE5E7EB,
                              ),
                              ListTile(
                                leading: Icon(
                                  Icons.dns_outlined,
                                  color: AppColors.c10B981,
                                  size: 22.sp,
                                ),
                                title: Text(
                                  tr('API Environment', 'API সার্ভার'),
                                  style: TextFontStyle
                                      .textStyle14c141A37Urbanist700,
                                ),
                                subtitle: Text(
                                  'milepay.zobayer.dev/api/v1',
                                  style: TextFontStyle
                                      .textStyle12c6B7280Urbanist400,
                                ),
                              ),
                              const Divider(
                                height: 1,
                                color: AppColors.cE5E7EB,
                              ),
                              ListTile(
                                leading: Icon(
                                  Icons.info_outline_rounded,
                                  color: AppColors.c1E90FF,
                                  size: 22.sp,
                                ),
                                title: Text(
                                  tr('App Version', 'অ্যাপ ভার্সন'),
                                  style: TextFontStyle
                                      .textStyle14c141A37Urbanist700,
                                ),
                                subtitle: Text(
                                  '1.0.0',
                                  style: TextFontStyle
                                      .textStyle12c6B7280Urbanist400,
                                ),
                              ),
                            ],
                          ),
                        ),
                        UIHelper.verticalSpace(28.h),
                        CustomButton(
                          name: tr('Logout', 'লগআউট'),
                          isPlainButton: true,
                          color: AppColors.cFEF2F2,
                          borderColor: AppColors.cFECACA,
                          borderRadius: 14.r,
                          height: 52.h,
                          iconPrefix: Icon(
                            Icons.logout_rounded,
                            color: AppColors.cDC2626,
                            size: 20.sp,
                          ),
                          textStyle: TextFontStyle.textStyle16cFFFFFFUrbanist600
                              .copyWith(color: AppColors.cDC2626),
                          onCallBack: _handleLogout,
                        ),
                      ],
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
