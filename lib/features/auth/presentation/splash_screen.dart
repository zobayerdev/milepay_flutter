import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/constants/app_constants.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/helpers/all_routes.dart';
import 'package:milepay_flutter/helpers/di.dart';
import 'package:milepay_flutter/helpers/navigation_service.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<void> _checkSession() async {
    final bool isLoggedIn = appData.read(kKeyIsLoggedIn) ?? false;
    final String? token = appData.read(kKeyAccessToken);

    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (!mounted) return;

    if (isLoggedIn && token != null && token.isNotEmpty) {
      NavigationService.navigateToUntilReplacement(Routes.mainNavigationScreen);
    } else {
      NavigationService.navigateToUntilReplacement(Routes.logInScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.c141A37,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 78.w,
              height: 78.w,
              decoration: BoxDecoration(
                color: AppColors.c10B981,
                borderRadius: BorderRadius.circular(22.r),
              ),
              child: Icon(
                Icons.account_balance_wallet_rounded,
                color: AppColors.cFFFFFF,
                size: 40.sp,
              ),
            ),
            UIHelper.verticalSpace(18.h),
            Text(
              'MilePay',
              style: TextFontStyle.textStyle26c141A37Urbanist800.copyWith(
                color: AppColors.cFFFFFF,
              ),
            ),
            UIHelper.verticalSpace(6.h),
            Text(
              'Freelance Projects & Payments',
              style: TextFontStyle.textStyle14cFFFFFFUrbanist400.copyWith(
                color: AppColors.c9CA3AF,
              ),
            ),
            UIHelper.verticalSpace(32.h),
            SizedBox(
              width: 24.w,
              height: 24.w,
              child: const CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.c10B981),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
