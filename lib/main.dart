// ignore_for_file: deprecated_member_use
import 'package:milepay_flutter/constants/app_constants.dart';
import 'package:milepay_flutter/features/auth/presentation/splash_screen.dart';
import 'package:milepay_flutter/helpers/all_routes.dart';
import 'package:milepay_flutter/helpers/app_lang.dart';
import 'package:milepay_flutter/helpers/di.dart';
import 'package:milepay_flutter/helpers/navigation_service.dart';
import 'package:milepay_flutter/helpers/offline_sync_service.dart';
import 'package:milepay_flutter/networks/dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize GetStorage & Hive in parallel for faster cold start
  await Future.wait([GetStorage.init(), Hive.initFlutter()]);

  // Setup Dependency Injection
  diSetup();

  // Restore saved BN/EN language preference
  AppLang.init();

  // Initialize Offline Hive cache & hydrate streams immediately before UI builds
  await OfflineSyncService.init();

  // Configure Dio client once (avoid redundant create + update on startup)
  final savedToken = appData.read(kKeyAccessToken)?.toString();
  if (savedToken != null && savedToken.isNotEmpty) {
    DioSingleton.instance.update(savedToken);
  } else {
    DioSingleton.instance.create();
  }

  // Configure Status Bar for light background
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        final baseTheme = ThemeData.light();
        return GetMaterialApp(
          title: 'MilePay',
          debugShowCheckedModeBanner: false,
          theme: baseTheme.copyWith(
            scaffoldBackgroundColor: const Color(0xFFF9FAFB),
            textTheme: GoogleFonts.hindSiliguriTextTheme(baseTheme.textTheme),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF10B981),
              brightness: Brightness.light,
            ),
          ),
          navigatorKey: NavigationService.navigatorKey,
          onGenerateRoute: RouteGenerator.generateRoute,
          builder: (context, widget) {
            final media = MediaQuery.of(context);
            final boostedScale = (media.textScaler.scale(1.0) * 1.12).clamp(
              1.0,
              1.35,
            );
            return MediaQuery(
              data: media.copyWith(
                textScaler: TextScaler.linear(boostedScale),
              ),
              child: widget ?? const SizedBox.shrink(),
            );
          },
          home: const SplashScreen(),
        );
      },
    );
  }
}
