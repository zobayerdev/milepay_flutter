import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/helpers/app_lang.dart';
import 'package:milepay_flutter/helpers/offline_sync_service.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';

/// Sleek status pill showing offline state, pending sync count, or active sync.
class OfflineSyncBanner extends StatelessWidget {
  const OfflineSyncBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: OfflineSyncService.isOnline,
      builder: (context, online, _) {
        return ValueListenableBuilder<int>(
          valueListenable: OfflineSyncService.pendingCount,
          builder: (context, pending, _) {
            return ValueListenableBuilder<bool>(
              valueListenable: OfflineSyncService.isSyncing,
              builder: (context, syncing, _) {
                if (online && pending == 0 && !syncing) {
                  return const SizedBox.shrink();
                }

                final bgColor = syncing
                    ? AppColors.cEFF6FF
                    : (online ? AppColors.cFEFCE8 : AppColors.cFEF2F2);
                final borderColor = syncing
                    ? AppColors.cC7DDFB
                    : (online
                          ? AppColors.cF59E0B.withValues(alpha: 0.35)
                          : AppColors.cFECACA);
                final fgColor = syncing
                    ? AppColors.c1360CA
                    : (online ? const Color(0xFFB45309) : AppColors.cDC2626);

                final message = syncing
                    ? tr(
                        'Syncing offline changes...',
                        'অফলাইন ডাটা সিঙ্ক হচ্ছে...',
                      )
                    : !online
                    ? (pending > 0
                          ? tr(
                              'Offline • $pending changes queued to sync',
                              'অফলাইন • $pendingটি পরিবর্তন সিঙ্কের অপেক্ষায়',
                            )
                          : tr(
                              'Offline • Showing saved data',
                              'অফলাইন • সংরক্ষিত ডাটা দেখাচ্ছেন',
                            ))
                    : tr(
                        '$pending offline changes waiting to sync',
                        '$pendingটি অফলাইন পরিবর্তন সিঙ্কের অপেক্ষায়',
                      );

                return Padding(
                  padding: EdgeInsets.only(bottom: 12.h),
                  child: InkWell(
                    onTap: syncing
                        ? null
                        : () => OfflineSyncService.checkAndSync(
                            showFeedback: true,
                          ),
                    borderRadius: BorderRadius.circular(14.r),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 9.h,
                      ),
                      decoration: BoxDecoration(
                        color: bgColor,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(color: borderColor),
                      ),
                      child: Row(
                        children: [
                          if (syncing)
                            SizedBox(
                              width: 14.w,
                              height: 14.w,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  fgColor,
                                ),
                              ),
                            )
                          else
                            Icon(
                              online
                                  ? Icons.cloud_upload_outlined
                                  : Icons.cloud_off_rounded,
                              size: 16.sp,
                              color: fgColor,
                            ),
                          UIHelper.horizontalSpace(8.w),
                          Expanded(
                            child: Text(
                              message,
                              style: GoogleFonts.hindSiliguri(
                                fontSize: 11.5.sp,
                                fontWeight: FontWeight.w600,
                                color: fgColor,
                              ),
                            ),
                          ),
                          if (!syncing && pending > 0)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 3.h,
                              ),
                              decoration: BoxDecoration(
                                color: fgColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                              child: Text(
                                tr('Sync', 'সিঙ্ক'),
                                style: GoogleFonts.hindSiliguri(
                                  fontSize: 10.5.sp,
                                  fontWeight: FontWeight.w700,
                                  color: fgColor,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
