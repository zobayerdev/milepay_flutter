import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/features/clients/model/client_model.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';

class ClientCard extends StatelessWidget {
  final ClientModel client;
  final VoidCallback onTap;

  const ClientCard({super.key, required this.client, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final initial = client.name.isNotEmpty ? client.name[0].toUpperCase() : 'C';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: AppColors.cFFFFFF,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.cE5E7EB),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 23.r,
              backgroundColor: AppColors.cDCFCE7,
              child: Text(
                initial,
                style: TextFontStyle.textStyle16c141A37Urbanist800.copyWith(
                  color: AppColors.c10B981,
                ),
              ),
            ),
            UIHelper.horizontalSpace(12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    client.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextFontStyle.textStyle15c141A37Urbanist700,
                  ),
                  if (client.company != null)
                    Text(
                      client.company!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextFontStyle.textStyle12c6B7280Urbanist400,
                    ),
                  if (client.phone.isNotEmpty)
                    Text(
                      client.phone,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextFontStyle.textStyle12c4B5563Urbanist400,
                    ),
                ],
              ),
            ),
            UIHelper.horizontalSpace(8.w),
            InkWell(
              onTap: () => openWhatsApp(
                whatsappUrl: client.whatsappUrl,
                phone: client.phone,
              ),
              borderRadius: BorderRadius.circular(12.r),
              child: Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: AppColors.c25D366.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.chat_rounded,
                  color: AppColors.c128C7E,
                  size: 20.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
