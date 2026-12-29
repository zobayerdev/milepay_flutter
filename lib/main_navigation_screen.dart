import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/common_widgets/quick_add_sheet.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:milepay_flutter/features/clients/presentation/clients_screen.dart';
import 'package:milepay_flutter/features/clients/widget/client_form_sheet.dart';
import 'package:milepay_flutter/features/dashboard/presentation/dashboard_screen.dart';
import 'package:milepay_flutter/features/meetings/presentation/meetings_screen.dart';
import 'package:milepay_flutter/features/meetings/widget/meeting_form_sheet.dart';
import 'package:milepay_flutter/features/projects/presentation/projects_screen.dart';
import 'package:milepay_flutter/features/transactions/presentation/transactions_screen.dart';
import 'package:milepay_flutter/helpers/all_routes.dart';
import 'package:milepay_flutter/helpers/app_lang.dart';
import 'package:milepay_flutter/helpers/navigation_service.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';
import 'package:milepay_flutter/networks/api_acess.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  void _openQuickAdd() {
    showQuickAddSheet(
      context,
      onAddProject: () =>
          NavigationService.navigateTo(Routes.projectFormScreen),
      onAddTransaction: () =>
          NavigationService.navigateTo(Routes.transactionFormScreen),
      onAddMeeting: () => showMeetingFormSheet(context),
      onAddClient: () => showClientFormSheet(context),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      DashboardScreen(
        onSwitchTab: (index) => setState(() => _currentIndex = index),
      ),
      const ProjectsScreen(),
      const TransactionsScreen(),
      const MeetingsScreen(),
      const ClientsScreen(),
    ];

    return ValueListenableBuilder<String>(
      valueListenable: AppLang.notifier,
      builder: (context, _, _) {
        final localizedNavItems = [
          NavItemData(
            activeIcon: Icons.dashboard_rounded,
            inactiveIcon: Icons.dashboard_outlined,
            label: tr('Overview', 'ওভারভিউ'),
          ),
          NavItemData(
            activeIcon: Icons.work_rounded,
            inactiveIcon: Icons.work_outline_rounded,
            label: tr('Projects', 'প্রজেক্ট'),
          ),
          NavItemData(
            activeIcon: Icons.receipt_long_rounded,
            inactiveIcon: Icons.receipt_long_outlined,
            label: tr('Ledger', 'লেনদেন'),
          ),
          NavItemData(
            activeIcon: Icons.event_rounded,
            inactiveIcon: Icons.event_outlined,
            label: tr('Meetings', 'মিটিং'),
          ),
          NavItemData(
            activeIcon: Icons.people_rounded,
            inactiveIcon: Icons.people_outline_rounded,
            label: tr('Clients', 'ক্লায়েন্ট'),
          ),
        ];

        return Scaffold(
          backgroundColor: const Color(0xFFF4F7F6),
          extendBody: true,
          body: IndexedStack(index: _currentIndex, children: screens),
          floatingActionButton: FloatingActionButton(
            onPressed: _openQuickAdd,
            backgroundColor: AppColors.c0B1220,
            foregroundColor: AppColors.cFFFFFF,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Icon(Icons.add_rounded, size: 28.sp),
          ),
          bottomNavigationBar: FloatingGlossyBottomBar(
            currentIndex: _currentIndex,
            items: localizedNavItems,
            onTap: (index) {
              if (_currentIndex != index) {
                setState(() => _currentIndex = index);
                if (index == 1) {
                  final raw = getProjectsRxObj.dataFetcher.valueOrNull;
                  if (raw is! Map || raw.isEmpty) {
                    getProjectsRxObj.fetchProjects(silent: true);
                  }
                } else if (index == 2) {
                  final raw = getTransactionsRxObj.dataFetcher.valueOrNull;
                  if (raw is! Map || raw.isEmpty) {
                    getTransactionsRxObj.fetchTransactions(silent: true);
                  }
                } else if (index == 3) {
                  final raw = getMeetingsRxObj.dataFetcher.valueOrNull;
                  if (raw is! Map || raw.isEmpty) {
                    getMeetingsRxObj.fetchMeetings(silent: true);
                  }
                } else if (index == 4) {
                  final raw = getClientsRxObj.dataFetcher.valueOrNull;
                  if (raw is! Map || raw.isEmpty) {
                    getClientsRxObj.fetchClients(silent: true);
                  }
                }
              }
            },
          ),
        );
      },
    );
  }
}

class NavItemData {
  final IconData activeIcon;
  final IconData inactiveIcon;
  final String label;

  const NavItemData({
    required this.activeIcon,
    required this.inactiveIcon,
    required this.label,
  });
}

class FloatingGlossyBottomBar extends StatelessWidget {
  final int currentIndex;
  final List<NavItemData> items;
  final ValueChanged<int> onTap;

  const FloatingGlossyBottomBar({
    super.key,
    required this.currentIndex,
    required this.items,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 10.h),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24.r),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: AppColors.cFFFFFF.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(24.r),
                border: Border.all(
                  color: AppColors.c10B981.withValues(alpha: 0.18),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.c10B981.withValues(alpha: 0.10),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(items.length, (index) {
                  final isSelected = currentIndex == index;
                  final item = items[index];

                  return Semantics(
                    label: item.label,
                    button: true,
                    selected: isSelected,
                    child: GestureDetector(
                      onTap: () => onTap(index),
                      behavior: HitTestBehavior.opaque,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                        constraints: BoxConstraints(
                          minWidth: 42.w,
                          minHeight: 44.h,
                        ),
                        padding: EdgeInsets.symmetric(
                          horizontal: isSelected ? 10.w : 8.w,
                          vertical: 8.h,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.c10B981
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isSelected ? item.activeIcon : item.inactiveIcon,
                              size: 20.sp,
                              color: isSelected
                                  ? AppColors.cFFFFFF
                                  : AppColors.c4A5565,
                            ),
                            if (isSelected) ...[
                              UIHelper.horizontalSpace(5.w),
                              Text(
                                item.label,
                                style:
                                    TextFontStyle.textStyle12cFFFFFFUrbanist600,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
