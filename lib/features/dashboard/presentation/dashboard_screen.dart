import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/common_widgets/offline_sync_banner.dart';
import 'package:milepay_flutter/common_widgets/waiting_widget.dart';
import 'package:milepay_flutter/constants/app_constants.dart';
import 'package:milepay_flutter/features/clients/model/client_model.dart';
import 'package:milepay_flutter/features/dashboard/model/dashboard_model.dart';
import 'package:milepay_flutter/features/dashboard/widget/dashboard_data_helper.dart';
import 'package:milepay_flutter/features/dashboard/widget/dashboard_hero_cards.dart';
import 'package:milepay_flutter/features/dashboard/widget/dashboard_income_chart_card.dart';
import 'package:milepay_flutter/features/dashboard/widget/dashboard_needs_you_card.dart';
import 'package:milepay_flutter/features/dashboard/widget/dashboard_pulse_cards.dart';
import 'package:milepay_flutter/features/dashboard/widget/dashboard_week_ahead_card.dart';
import 'package:milepay_flutter/features/dashboard/widget/kpi_stat_card.dart';
import 'package:milepay_flutter/features/dashboard/widget/notifications_sheet.dart';
import 'package:milepay_flutter/features/meetings/model/meeting_model.dart';
import 'package:milepay_flutter/features/meetings/widget/meeting_form_sheet.dart';
import 'package:milepay_flutter/features/projects/model/project_model.dart';
import 'package:milepay_flutter/features/transactions/model/transaction_model.dart';
import 'package:milepay_flutter/helpers/all_routes.dart';
import 'package:milepay_flutter/helpers/app_lang.dart';
import 'package:milepay_flutter/helpers/di.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/helpers/loading_helper.dart';
import 'package:milepay_flutter/helpers/navigation_service.dart';
import 'package:milepay_flutter/helpers/offline_sync_service.dart';
import 'package:milepay_flutter/helpers/ui_helpers.dart';
import 'package:milepay_flutter/networks/api_acess.dart';
import 'package:rxdart/rxdart.dart';

class DashboardScreen extends StatefulWidget {
  final ValueChanged<int>? onSwitchTab;

  const DashboardScreen({super.key, this.onSwitchTab});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int? _selectedClientId;
  bool _initialLoaded = false;

  late final Stream<List<Map>> _combinedStream;

  Map<dynamic, dynamic> _asMap(dynamic value) =>
      value is Map ? value : const {};

  @override
  void initState() {
    super.initState();
    _combinedStream =
        Rx.combineLatest5<dynamic, dynamic, dynamic, dynamic, dynamic, List<Map>>(
          getDashboardRxObj.dataFetcher.stream.startWith(
            getDashboardRxObj.dataFetcher.valueOrNull ?? const {},
          ),
          getProjectsRxObj.dataFetcher.stream.startWith(
            getProjectsRxObj.dataFetcher.valueOrNull ?? const {},
          ),
          getTransactionsRxObj.dataFetcher.stream.startWith(
            getTransactionsRxObj.dataFetcher.valueOrNull ?? const {},
          ),
          getMeetingsRxObj.dataFetcher.stream.startWith(
            getMeetingsRxObj.dataFetcher.valueOrNull ?? const {},
          ),
          getClientsRxObj.dataFetcher.stream.startWith(
            getClientsRxObj.dataFetcher.valueOrNull ?? const {},
          ),
          (d, p, t, m, c) => [
            _asMap(d),
            _asMap(p),
            _asMap(t),
            _asMap(m),
            _asMap(c),
          ],
        ).debounceTime(const Duration(milliseconds: 120));
    _refresh(
      silent:
          (getDashboardRxObj.dataFetcher.valueOrNull is Map &&
          (getDashboardRxObj.dataFetcher.valueOrNull as Map).isNotEmpty),
    );
  }

  Future<void> _refresh({bool silent = false, bool force = false}) async {
    if (OfflineSyncService.pendingCount.value > 0) {
      await OfflineSyncService.checkAndSync();
    }
    await Future.wait([
      getDashboardRxObj.fetchDashboard(silent: silent, force: force),
      getProjectsRxObj.fetchProjects(silent: silent, force: force),
      getTransactionsRxObj.fetchTransactions(silent: silent, force: force),
      getMeetingsRxObj.fetchMeetings(silent: silent, force: force),
      getClientsRxObj.fetchClients(silent: silent, force: force),
    ]);
    if (mounted && !_initialLoaded) {
      setState(() => _initialLoaded = true);
    }
  }

  void _openNotifications(
    List<TransactionModel> pendingDues,
    List<MeetingModel> todaysMeetings,
  ) {
    showNotificationsSheet(
      context,
      pendingDues: pendingDues,
      todaysMeetings: todaysMeetings,
    );
  }

  void _markDuePaid(PendingDueItem item) {
    putTransactionRxObj
        .put(
          id: item.transaction.id,
          status: 'paid',
          paidDate: formatApiDate(DateTime.now()),
        )
        .waitingForFutureWithoutBg()
        .then((isSuccess) {
          if (isSuccess == true) {
            Future.wait([
              getTransactionsRxObj.fetchTransactions(
                silent: true,
                force: true,
              ),
              getDashboardRxObj.fetchDashboard(silent: true, force: true),
              getProjectsRxObj.fetchProjects(silent: true, force: true),
            ]);
          }
        });
  }

  Future<void> _pickClientFilter(List<ClientModel> clients) async {
    final chosen = await showModalBottomSheet<int?>(
      context: context,
      backgroundColor: AppColors.cFFFFFF,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 16.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColors.cD0D5DD,
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                  ),
                ),
                UIHelper.verticalSpace(14.h),
                Text(
                  tr('Filter by client', 'ক্লায়েন্ট অনুযায়ী ফিল্টার'),
                  style: GoogleFonts.hindSiliguri(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.c0F172A,
                  ),
                ),
                UIHelper.verticalSpace(8.h),
                ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.symmetric(horizontal: 6.w),
                  leading: Icon(
                    Icons.groups_rounded,
                    size: 20.sp,
                    color: _selectedClientId == null
                        ? AppColors.c0F766E
                        : AppColors.c6B7280,
                  ),
                  title: Text(
                    tr('All Clients', 'সব ক্লায়েন্ট'),
                    style: GoogleFonts.hindSiliguri(
                      fontSize: 14.sp,
                      fontWeight: _selectedClientId == null
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: AppColors.c0F172A,
                    ),
                  ),
                  trailing: _selectedClientId == null
                      ? Icon(
                          Icons.check_rounded,
                          color: AppColors.c0F766E,
                          size: 18.sp,
                        )
                      : null,
                  onTap: () => Navigator.of(ctx).pop(-1),
                ),
                if (clients.isNotEmpty)
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: clients.length,
                      itemBuilder: (_, idx) {
                        final client = clients[idx];
                        final selected = _selectedClientId == client.id;
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 6.w),
                          leading: Container(
                            width: 28.w,
                            height: 28.w,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.c0F766E
                                  : AppColors.cF3F4F6,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              client.name.trim().isNotEmpty
                                  ? client.name.trim().characters.first
                                  : 'C',
                              style: GoogleFonts.hindSiliguri(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? AppColors.cFFFFFF
                                    : AppColors.c0F172A,
                              ),
                            ),
                          ),
                          title: Text(
                            client.name,
                            style: GoogleFonts.hindSiliguri(
                              fontSize: 14.sp,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: AppColors.c0F172A,
                            ),
                          ),
                          trailing: selected
                              ? Icon(
                                  Icons.check_rounded,
                                  color: AppColors.c0F766E,
                                  size: 18.sp,
                                )
                              : null,
                          onTap: () => Navigator.of(ctx).pop(client.id),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (chosen != null && mounted) {
      setState(() => _selectedClientId = chosen == -1 ? null : chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName = appData.read(kKeyUserName)?.toString().trim();
    final displayName =
        (userName != null && userName.isNotEmpty) ? userName : 'Zobayer';
    final avatarInitial = displayName.characters.first.toUpperCase();

    return ValueListenableBuilder<String>(
      valueListenable: AppLang.notifier,
      builder: (context, _, _) => Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFEDF6F3),
              Color(0xFFF5F8F7),
              Color(0xFFF7F9FA),
            ],
            stops: [0.0, 0.28, 1.0],
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            color: AppColors.c0F766E,
            onRefresh: () => _refresh(force: true),
            child: StreamBuilder<List<Map>>(
              stream: _combinedStream,
              builder: (context, snapshot) {
                final data = snapshot.data;
                final dashRaw = data != null ? data[0] : const {};
                final projectsRaw = data != null ? data[1] : const {};
                final txRaw = data != null ? data[2] : const {};
                final meetingsRaw = data != null ? data[3] : const {};
                final clientsRaw = data != null ? data[4] : const {};

                if (!_initialLoaded && dashRaw.isEmpty) {
                  return const WaitingWidget();
                }

                final dashboard = dashRaw.isNotEmpty
                    ? DashboardModel.fromJson(dashRaw)
                    : const DashboardModel(
                        totalIncome: 0,
                        totalExpense: 0,
                        netProfit: 0,
                        totalDue: 0,
                        expectedThisMonth: 0,
                        runningProjects: 0,
                        completedProjects: 0,
                        todaysMeetings: [],
                      );

                final allProjects = ProjectModel.listFromResponse(projectsRaw);
                final allTransactions =
                    TransactionModel.listFromResponse(txRaw);
                final allMeetings = MeetingModel.listFromResponse(meetingsRaw);
                final allClients = ClientModel.listFromResponse(clientsRaw);

                final selectedClient = _selectedClientId == null
                    ? null
                    : allClients.where((c) => c.id == _selectedClientId).firstOrNull;

                final snap = buildDashboardSnapshot(
                  dashboard: dashboard,
                  allProjects: allProjects,
                  allTransactions: allTransactions,
                  allMeetings: allMeetings,
                  allClients: allClients,
                  selectedClientId: selectedClient?.id,
                );

                final allPendingTx = allTransactions
                    .where((t) => t.isIncome && !t.isPaid)
                    .toList();
                final alertCount =
                    allPendingTx.length + dashboard.todaysMeetings.length;

                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 112.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Compact top bar (Workspace + Client filter + Bell + Profile)
                      Row(
                        children: [
                          Container(
                            width: 34.w,
                            height: 34.w,
                            decoration: BoxDecoration(
                              color: AppColors.c0B1220,
                              borderRadius: BorderRadius.circular(11.r),
                            ),
                            child: Icon(
                              Icons.layers_rounded,
                              color: AppColors.cFFFFFF,
                              size: 18.sp,
                            ),
                          ),
                          UIHelper.horizontalSpace(8.w),
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: InkWell(
                                onTap: () => _pickClientFilter(allClients),
                                borderRadius: BorderRadius.circular(20.r),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10.w,
                                    vertical: 6.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.cFFFFFF,
                                    borderRadius: BorderRadius.circular(20.r),
                                    border: Border.all(
                                      color: const Color(0xFFE2E8E6),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.tune_rounded,
                                        size: 14.sp,
                                        color: AppColors.c6B7280,
                                      ),
                                      UIHelper.horizontalSpace(5.w),
                                      Flexible(
                                        child: Text(
                                          selectedClient?.name ??
                                              tr('All Clients', 'সব ক্লায়েন্ট'),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: GoogleFonts.hindSiliguri(
                                            fontSize: 11.5.sp,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.c0F172A,
                                          ),
                                        ),
                                      ),
                                      UIHelper.horizontalSpace(3.w),
                                      Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 15.sp,
                                        color: AppColors.c6B7280,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          UIHelper.horizontalSpace(8.w),
                          InkWell(
                            onTap: () => _openNotifications(
                              allPendingTx,
                              dashboard.todaysMeetings,
                            ),
                            borderRadius: BorderRadius.circular(18.r),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 36.w,
                                  height: 36.w,
                                  decoration: BoxDecoration(
                                    color: AppColors.cFFFFFF,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: const Color(0xFFE2E8E6),
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.notifications_none_rounded,
                                    size: 19.sp,
                                    color: AppColors.c0F172A,
                                  ),
                                ),
                                if (alertCount > 0)
                                  Positioned(
                                    right: 0,
                                    top: -2,
                                    child: Container(
                                      constraints: BoxConstraints(
                                        minWidth: 16.w,
                                        minHeight: 16.w,
                                      ),
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 4.w,
                                      ),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: AppColors.cDC2626,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.cFFFFFF,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Text(
                                        alertCount > 9 ? '9+' : '$alertCount',
                                        style: GoogleFonts.hindSiliguri(
                                          fontSize: 8.5.sp,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.cFFFFFF,
                                          height: 1.0,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          UIHelper.horizontalSpace(8.w),
                          InkWell(
                            onTap: () => NavigationService.navigateTo(
                              Routes.settingsScreen,
                            ),
                            borderRadius: BorderRadius.circular(20.r),
                            child: Container(
                              width: 36.w,
                              height: 36.w,
                              alignment: Alignment.center,
                              decoration: const BoxDecoration(
                                color: AppColors.c0B1220,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                avatarInitial,
                                style: GoogleFonts.hindSiliguri(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.cFFFFFF,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      UIHelper.verticalSpace(18.h),

                      // Greeting + BN/EN Switch
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Text(
                              '${getDashboardGreeting()},\n$displayName',
                              style: GoogleFonts.hindSiliguri(
                                fontSize: 26.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.c0F172A,
                                height: 1.12,
                              ),
                            ),
                          ),
                          const LanguageTogglePill(compact: true),
                        ],
                      ),
                      UIHelper.verticalSpace(14.h),

                      // Offline / Sync status banner
                      const OfflineSyncBanner(),

                      // 2x2 KPI Summary Cards
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: 10.h,
                        crossAxisSpacing: 10.w,
                        childAspectRatio: 1.76,
                        children: [
                          KpiStatCard(
                            label: tr('Net Profit', 'হাতে থাকলো'),
                            value: formatCurrency(snap.netProfit),
                            icon: Icons.account_balance_wallet_outlined,
                            iconColor: AppColors.c0F766E,
                            iconBgColor: AppColors.cECFDF5,
                            borderColor: AppColors.cA7E3C9.withValues(
                              alpha: 0.7,
                            ),
                            badgeText:
                                '${snap.netThisMonth >= 0 ? '+' : ''}${formatCurrency(snap.netThisMonth)} ${tr('this mo', 'এই মাসে')}',
                            badgeColor: AppColors.c0F766E,
                            badgeBgColor: AppColors.cECFDF5,
                          ),
                          KpiStatCard(
                            label: tr('Total Income', 'মোট আয়'),
                            value: formatCurrency(snap.totalIncome),
                            icon: Icons.payments_outlined,
                            iconColor: AppColors.c344054,
                            iconBgColor: const Color(0xFFF1F5F9),
                            badgeText:
                                '${formatCurrency(snap.incomeThisMonth)} ${tr('this mo', 'এই মাসে')}',
                            badgeColor: AppColors.c0F766E,
                            badgeBgColor: AppColors.cECFDF5,
                          ),
                          KpiStatCard(
                            label: tr('Total Expense', 'মোট খরচ'),
                            value: formatCurrency(snap.totalExpense),
                            icon: Icons.trending_down_rounded,
                            iconColor: AppColors.cDC2626,
                            iconBgColor: AppColors.cFEF2F2,
                            badgeText:
                                '${formatCurrency(snap.expenseThisMonth)} ${tr('this mo', 'এই মাসে')}',
                            badgeColor: AppColors.cDC2626,
                            badgeBgColor: AppColors.cFEF2F2,
                          ),
                          KpiStatCard(
                            label: tr('Total Due', 'মোট বাকি'),
                            value: formatCurrency(snap.totalDue),
                            icon: Icons.schedule_rounded,
                            iconColor: const Color(0xFFB45309),
                            iconBgColor: AppColors.cFEFCE8,
                            badgeText: tr(
                              '${snap.pendingDueCount} pending',
                              '${snap.pendingDueCount}টি বাকি',
                            ),
                            badgeColor: const Color(0xFFB45309),
                            badgeBgColor: AppColors.cFEFCE8,
                          ),
                        ],
                      ),
                      UIHelper.verticalSpace(14.h),

                      // Up Next (dark hero meeting card + upcoming milestone)
                      DashboardUpNextCard(
                        nextMeeting: snap.nextMeeting,
                        upcomingMilestones: snap.upcomingMilestones,
                        onAllMeetingsTap: () => widget.onSwitchTab?.call(3),
                        onScheduleTap: () => showMeetingFormSheet(
                          context,
                          preselectedClientId: selectedClient?.id,
                        ),
                        onMilestoneTap: (project) =>
                            NavigationService.navigateToWithArgs(
                              Routes.projectDetailsScreen,
                              {'id': project.id},
                            ),
                      ),
                      UIHelper.verticalSpace(14.h),

                      // Needs You (pending installments with Mark Paid & WhatsApp)
                      DashboardNeedsYouCard(
                        pendingDues: snap.pendingDues,
                        onMarkPaid: _markDuePaid,
                        onWhatsAppTap: (item) => openWhatsApp(
                          whatsappUrl: item.client?.whatsappUrl,
                          phone: item.client?.phone,
                        ),
                        onViewAllTap: () => widget.onSwitchTab?.call(2),
                      ),
                      UIHelper.verticalSpace(14.h),

                      // Income Growth chart (30D / 90D)
                      DashboardIncomeChartCard(
                        chart30: snap.chart30,
                        chart90: snap.chart90,
                        income30: snap.incomeGrowth30,
                        income90: snap.incomeGrowth90,
                        netProfit: snap.netProfit,
                        totalExpense: snap.totalExpense,
                      ),
                      if (snap.topProject != null) ...[
                        UIHelper.verticalSpace(14.h),
                        DashboardTopProjectCard(
                          project: snap.topProject!,
                          onOpenProject: () =>
                              NavigationService.navigateToWithArgs(
                                Routes.projectDetailsScreen,
                                {'id': snap.topProject!.id},
                              ),
                        ),
                      ],
                      UIHelper.verticalSpace(14.h),

                      // The Week Ahead (horizontal scrollable 7-day calendar strip)
                      DashboardWeekAheadCard(
                        rangeLabel: snap.weekRangeLabel,
                        weekDays: snap.weekDays,
                      ),
                      UIHelper.verticalSpace(14.h),

                      // Project Progress Pulse
                      DashboardProjectPulseCard(
                        projects: snap.progressProjects,
                        onViewAll: () => widget.onSwitchTab?.call(1),
                        onProjectTap: (project) =>
                            NavigationService.navigateToWithArgs(
                              Routes.projectDetailsScreen,
                              {'id': project.id},
                            ),
                      ),
                      UIHelper.verticalSpace(14.h),

                      // Clients Pulse
                      DashboardClientsPulseCard(
                        activeCount: snap.activeClientsCount,
                        dueCount: snap.dueClientsCount,
                        upcomingCount: snap.upcomingClientsCount,
                        items: snap.clientPulses,
                        onDirectoryTap: () => widget.onSwitchTab?.call(4),
                        onClientTap: (item) =>
                            NavigationService.navigateToWithArgs(
                              Routes.clientDetailsScreen,
                              {'id': item.client.id},
                            ),
                        onWhatsAppTap: (item) => openWhatsApp(
                          whatsappUrl: item.client.whatsappUrl,
                          phone: item.client.phone,
                        ),
                      ),
                      UIHelper.verticalSpace(14.h),

                      // Recent Activity
                      DashboardRecentActivityCard(
                        items: snap.recentActivities,
                        onLogTap: () => widget.onSwitchTab?.call(2),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
      ),
    );
  }
}
