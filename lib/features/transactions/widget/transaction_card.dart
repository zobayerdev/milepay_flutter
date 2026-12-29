import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/common_widgets/status_badge.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/features/transactions/model/transaction_model.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';

class TransactionCard extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback? onMarkPaid;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const TransactionCard({
    super.key,
    required this.transaction,
    this.onMarkPaid,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.isIncome;
    final isPaid = transaction.isPaid;

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.cFFFFFF,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.cE5E7EB),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40.w,
                height: 40.w,
                decoration: BoxDecoration(
                  color: isIncome ? AppColors.cDCFCE7 : AppColors.cFEF2F2,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  isIncome
                      ? Icons.south_west_rounded
                      : Icons.north_east_rounded,
                  color: isIncome ? AppColors.c10B981 : AppColors.cDC2626,
                  size: 20.sp,
                ),
              ),
              UIHelper.horizontalSpace(12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextFontStyle.textStyle15c141A37Urbanist700,
                    ),
                    Text(
                      [
                        if (transaction.projectTitle != null)
                          transaction.projectTitle!,
                        if (transaction.paymentMethod != null)
                          transaction.paymentMethod!,
                      ].join(' • '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextFontStyle.textStyle12c6B7280Urbanist400,
                    ),
                  ],
                ),
              ),
              UIHelper.horizontalSpace(8.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${isIncome ? '+' : '-'}${formatCurrency(transaction.amount)}',
                    style: TextFontStyle.textStyle15c141A37Urbanist700.copyWith(
                      color: isIncome ? AppColors.c10B981 : AppColors.cDC2626,
                    ),
                  ),
                  UIHelper.verticalSpace(4.h),
                  StatusBadge(
                    label: isPaid ? 'Paid' : 'Pending',
                    textColor: isPaid ? AppColors.c2D874E : AppColors.cF59E0B,
                    backgroundColor: isPaid
                        ? AppColors.cDCFCE7
                        : AppColors.cFEFCE8,
                  ),
                ],
              ),
            ],
          ),
          if (transaction.dueDate != null || transaction.paidDate != null) ...[
            UIHelper.verticalSpace(8.h),
            Text(
              isPaid
                  ? 'Paid: ${formatDisplayDate(transaction.paidDate)}'
                  : 'Due: ${formatDisplayDate(transaction.dueDate)}',
              style: TextFontStyle.textStyle12c6B7280Urbanist400,
            ),
          ],
          if ((onMarkPaid != null && !isPaid) ||
              onEdit != null ||
              onDelete != null) ...[
            UIHelper.verticalSpace(8.h),
            const Divider(height: 1, color: AppColors.cE5E7EB),
            UIHelper.verticalSpace(6.h),
            Row(
              children: [
                if (onMarkPaid != null && !isPaid)
                  Expanded(
                    child: InkWell(
                      onTap: onMarkPaid,
                      borderRadius: BorderRadius.circular(8.r),
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 4.h),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle_outline_rounded,
                              size: 17.sp,
                              color: AppColors.c10B981,
                            ),
                            UIHelper.horizontalSpace(6.w),
                            Text(
                              'Mark as Paid',
                              style:
                                  TextFontStyle.textStyle12c00BC7DUrbanist500,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  const Spacer(),
                if (onEdit != null)
                  IconButton(
                    onPressed: onEdit,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 19.sp,
                      color: AppColors.c4A5565,
                    ),
                  ),
                if (onDelete != null)
                  IconButton(
                    onPressed: onDelete,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 19.sp,
                      color: AppColors.cDC2626,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
