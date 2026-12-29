import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/common_widgets/filter_chip_row.dart';
import 'package:milepay_flutter/common_widgets/no_data_widget.dart';
import 'package:milepay_flutter/common_widgets/waiting_widget.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/features/transactions/model/transaction_model.dart';
import 'package:milepay_flutter/features/transactions/widget/transaction_card.dart';
import 'package:milepay_flutter/helpers/all_routes.dart';
import 'package:milepay_flutter/helpers/app_lang.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/helpers/loading_helper.dart';
import 'package:milepay_flutter/helpers/navigation_service.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';
import 'package:milepay_flutter/networks/api_acess.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  String _typeFilter = 'all';
  String _statusFilter = 'all';

  @override
  void initState() {
    super.initState();
    final cached = getTransactionsRxObj.dataFetcher.valueOrNull;
    if (cached is! Map || cached.isEmpty) {
      getTransactionsRxObj.fetchTransactions(silent: true);
    }
  }

  void _markAsPaid(TransactionModel tx) {
    putTransactionRxObj
        .put(id: tx.id, status: 'paid', paidDate: formatApiDate(DateTime.now()))
        .waitingForFutureWithoutBg()
        .then((isSuccess) {
          if (isSuccess == true) {
            getTransactionsRxObj.fetchTransactions();
            getDashboardRxObj.fetchDashboard();
            getProjectsRxObj.fetchProjects();
          }
        });
  }

  Future<void> _deleteTransaction(TransactionModel tx) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: 'Delete Transaction',
      message: 'Delete "${tx.title}"?',
    );
    if (!confirmed) return;
    deleteTransactionRxObj
        .deleteTransaction(id: tx.id)
        .waitingForFutureWithoutBg()
        .then((isSuccess) {
          if (isSuccess == true) {
            getTransactionsRxObj.fetchTransactions();
            getDashboardRxObj.fetchDashboard();
            getProjectsRxObj.fetchProjects();
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: AppLang.notifier,
      builder: (context, _, _) {
        return Scaffold(
          backgroundColor: AppColors.cF9FAFB,
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 8.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Transactions', 'লেনদেনসমূহ'),
                        style: TextFontStyle.textStyle22c141A37Urbanist700,
                      ),
                      InkWell(
                        onTap: () => NavigationService.navigateTo(
                          Routes.transactionFormScreen,
                        ),
                        borderRadius: BorderRadius.circular(12.r),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 8.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.c10B981,
                            borderRadius: BorderRadius.circular(12.r),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.add_rounded,
                                color: AppColors.cFFFFFF,
                                size: 18.sp,
                              ),
                              UIHelper.horizontalSpace(4.w),
                              Text(
                                tr('New', 'নতুন'),
                                style: TextFontStyle
                                    .textStyle14cFFFFFFUrbanist600,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 4.h,
                  ),
                  child: FilterChipRow(
                    selectedValue: _typeFilter,
                    options: [
                      FilterOption(
                        value: 'all',
                        label: tr('All Types', 'সব ধরন'),
                      ),
                      FilterOption(
                        value: 'income',
                        label: tr('Income', 'আয়'),
                      ),
                      FilterOption(
                        value: 'expense',
                        label: tr('Expense', 'খরচ'),
                      ),
                    ],
                    onSelected: (value) => setState(() => _typeFilter = value),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 4.h,
                  ),
                  child: FilterChipRow(
                    selectedValue: _statusFilter,
                    options: [
                      FilterOption(
                        value: 'all',
                        label: tr('All Status', 'সব স্ট্যাটাস'),
                      ),
                      FilterOption(value: 'paid', label: tr('Paid', 'পরিশোধিত')),
                      FilterOption(
                        value: 'pending',
                        label: tr('Pending', 'বাকি'),
                      ),
                    ],
                    onSelected: (value) =>
                        setState(() => _statusFilter = value),
                  ),
                ),
                UIHelper.verticalSpace(6.h),
                Expanded(
                  child: RefreshIndicator(
                    color: AppColors.c10B981,
                    onRefresh: () =>
                        getTransactionsRxObj.fetchTransactions(force: true),
                    child: StreamBuilder(
                      stream: getTransactionsRxObj.fillData,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                                ConnectionState.waiting &&
                            !snapshot.hasData) {
                          return const WaitingWidget();
                        }

                        final raw = snapshot.data;
                        final all = raw is Map
                            ? TransactionModel.listFromResponse(raw)
                            : <TransactionModel>[];
                        final filtered = all.where((tx) {
                          if (_typeFilter == 'income' && !tx.isIncome) {
                            return false;
                          }
                          if (_typeFilter == 'expense' && tx.isIncome) {
                            return false;
                          }
                          if (_statusFilter == 'paid' && !tx.isPaid) {
                            return false;
                          }
                          if (_statusFilter == 'pending' && tx.isPaid) {
                            return false;
                          }
                          return true;
                        }).toList();

                        if (filtered.isEmpty) {
                          return ListView(
                            children: [
                              UIHelper.verticalSpace(90.h),
                              NoDataWidget(
                                title: tr(
                                  'No Transactions',
                                  'কোনো লেনদেন পাওয়া যায়নি',
                                ),
                                subtitle: tr(
                                  'Record your income, installments or expenses.',
                                  'আপনার আয়, কিস্তি বা খরচ এখানে রেকর্ড করুন।',
                                ),
                                icon: Icon(
                                  Icons.receipt_long_outlined,
                                  size: 48.sp,
                                  color: AppColors.c9CA3AF,
                                ),
                              ),
                            ],
                          );
                        }

                        return ListView.separated(
                          padding: EdgeInsets.fromLTRB(16.w, 6.h, 16.w, 100.h),
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) =>
                              UIHelper.verticalSpace(12.h),
                          itemBuilder: (context, index) {
                            final tx = filtered[index];
                            return TransactionCard(
                              transaction: tx,
                              onMarkPaid: () => _markAsPaid(tx),
                              onEdit: () =>
                                  NavigationService.navigateToWithArgs(
                                    Routes.transactionFormScreen,
                                    {'transaction': tx},
                                  ),
                              onDelete: () => _deleteTransaction(tx),
                            );
                          },
                        );
                      },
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
