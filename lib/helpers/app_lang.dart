import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/constants/app_constants.dart';
import 'package:milepay_flutter/helpers/di.dart';

/// App-wide BN / EN language state backed by GetStorage (`appData`).
final class AppLang {
  AppLang._();

  static const String en = 'en';
  static const String bn = 'bn';

  static final ValueNotifier<String> notifier = ValueNotifier<String>(en);

  static String get code => notifier.value;
  static bool get isBn => notifier.value == bn;

  static void init() {
    final saved = appData.read(kKeyLanguageCode)?.toString().toLowerCase();
    notifier.value = saved == bn ? bn : en;
  }

  static void setLang(String langCode) {
    final normalized = langCode.toLowerCase() == bn ? bn : en;
    if (notifier.value == normalized) return;
    notifier.value = normalized;
    appData.write(kKeyLanguageCode, normalized);
  }

  static void toggle() {
    setLang(isBn ? en : bn);
  }
}

/// Returns Bangla text when `AppLang.isBn` is true, otherwise English text.
String tr(String enText, String bnText) => AppLang.isBn ? bnText : enText;

/// Compact segmented `EN | বাংলা` pill toggle widget.
class LanguageTogglePill extends StatelessWidget {
  final bool compact;

  const LanguageTogglePill({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLang.notifier,
      builder: (context, lang, _) {
        final isBn = lang == AppLang.bn;
        return Container(
          padding: EdgeInsets.all(compact ? 2.w : 3.w),
          decoration: BoxDecoration(
            color: AppColors.cFFFFFF,
            borderRadius: BorderRadius.circular(20.r),
            border: Border.all(color: const Color(0xFFDDE4E2)),
            boxShadow: [
              BoxShadow(
                color: AppColors.c0F172A.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _LangChip(
                label: 'EN',
                selected: !isBn,
                compact: compact,
                onTap: () => AppLang.setLang(AppLang.en),
              ),
              _LangChip(
                label: compact ? 'বাং' : 'বাংলা',
                selected: isBn,
                compact: compact,
                onTap: () => AppLang.setLang(AppLang.bn),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LangChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  const _LangChip({
    required this.label,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8.w : 12.w,
          vertical: compact ? 4.h : 5.h,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.c0B1220 : Colors.transparent,
          borderRadius: BorderRadius.circular(18.r),
        ),
        child: Text(
          label,
          style: GoogleFonts.hindSiliguri(
            fontSize: compact ? 10.5.sp : 11.5.sp,
            fontWeight: FontWeight.w700,
            color: selected ? AppColors.cFFFFFF : AppColors.c6B7280,
            height: 1.15,
          ),
        ),
      ),
    );
  }
}
