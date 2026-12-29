import 'package:intl/intl.dart';
import 'package:milepay_flutter/features/clients/model/client_model.dart';
import 'package:milepay_flutter/features/dashboard/model/dashboard_model.dart';
import 'package:milepay_flutter/features/meetings/model/meeting_model.dart';
import 'package:milepay_flutter/features/projects/model/project_model.dart';
import 'package:milepay_flutter/features/transactions/model/transaction_model.dart';
import 'package:milepay_flutter/helpers/app_lang.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';

class ChartPoint {
  final DateTime date;
  final double amount;
  final String label;

  const ChartPoint({
    required this.date,
    required this.amount,
    required this.label,
  });
}

enum WeekEventType { payment, meeting, milestone, due }

class WeekEventItem {
  final WeekEventType type;
  final String title;
  final String subtitle;

  const WeekEventItem({
    required this.type,
    required this.title,
    required this.subtitle,
  });
}

class WeekDaySummary {
  final DateTime date;
  final bool isToday;
  final List<WeekEventItem> events;

  const WeekDaySummary({
    required this.date,
    required this.isToday,
    required this.events,
  });
}

enum ClientPulseStatus { pending, paid, upcoming }

class ClientPulseItem {
  final ClientModel client;
  final String subtitle;
  final ClientPulseStatus status;
  final double dueAmount;

  const ClientPulseItem({
    required this.client,
    required this.subtitle,
    required this.status,
    required this.dueAmount,
  });
}

enum ActivityKind { expense, income, meeting, project }

class ActivityLogItem {
  final ActivityKind kind;
  final String title;
  final String subtitle;
  final DateTime? date;
  final String dateLabel;

  const ActivityLogItem({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.dateLabel,
  });
}

class PendingDueItem {
  final TransactionModel transaction;
  final ProjectModel? project;
  final ClientModel? client;

  const PendingDueItem({
    required this.transaction,
    this.project,
    this.client,
  });
}

class DashboardSnapshot {
  final double netProfit;
  final double totalIncome;
  final double totalExpense;
  final double totalDue;
  final double netThisMonth;
  final double incomeThisMonth;
  final double expenseThisMonth;
  final int pendingDueCount;
  final double incomeGrowth30;
  final double incomeGrowth90;
  final List<ChartPoint> chart30;
  final List<ChartPoint> chart90;
  final MeetingModel? nextMeeting;
  final List<ProjectModel> upcomingMilestones;
  final List<PendingDueItem> pendingDues;
  final ProjectModel? topProject;
  final List<ProjectModel> progressProjects;
  final List<WeekDaySummary> weekDays;
  final int activeClientsCount;
  final int dueClientsCount;
  final int upcomingClientsCount;
  final List<ClientPulseItem> clientPulses;
  final List<ActivityLogItem> recentActivities;

  const DashboardSnapshot({
    required this.netProfit,
    required this.totalIncome,
    required this.totalExpense,
    required this.totalDue,
    required this.netThisMonth,
    required this.incomeThisMonth,
    required this.expenseThisMonth,
    required this.pendingDueCount,
    required this.incomeGrowth30,
    required this.incomeGrowth90,
    required this.chart30,
    required this.chart90,
    required this.nextMeeting,
    required this.upcomingMilestones,
    required this.pendingDues,
    required this.topProject,
    required this.progressProjects,
    required this.weekDays,
    required this.activeClientsCount,
    required this.dueClientsCount,
    required this.upcomingClientsCount,
    required this.clientPulses,
    required this.recentActivities,
  });

  String get weekRangeLabel {
    if (weekDays.isEmpty) return '';
    final first = weekDays.first.date;
    final last = weekDays.last.date;
    return '${DateFormat('d MMM').format(first)} – ${DateFormat('d MMM, yyyy').format(last)}';
  }
}

String getDashboardGreeting() {
  final hour = DateTime.now().hour;
  if (hour < 12) return tr('Good morning', 'শুভ সকাল');
  if (hour < 17) return tr('Good afternoon', 'শুভ দুপুর');
  return tr('Good evening', 'শুভ সন্ধ্যা');
}

DateTime? _parseDateOnly(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  final cleaned = raw.trim().replaceFirst(' ', 'T');
  final parsed = DateTime.tryParse(cleaned);
  if (parsed == null) return null;
  return DateTime(parsed.year, parsed.month, parsed.day);
}

bool _isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String _shortDate(String? raw) {
  final d = _parseDateOnly(raw);
  if (d == null) return '';
  return DateFormat('dd MMM').format(d);
}

DashboardSnapshot buildDashboardSnapshot({
  required DashboardModel dashboard,
  required List<ProjectModel> allProjects,
  required List<TransactionModel> allTransactions,
  required List<MeetingModel> allMeetings,
  required List<ClientModel> allClients,
  int? selectedClientId,
}) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  final projectById = <int, ProjectModel>{
    for (final p in allProjects) p.id: p,
  };
  final clientById = <int, ClientModel>{
    for (final c in allClients) c.id: c,
  };

  final projects = selectedClientId == null
      ? allProjects
      : allProjects.where((p) => p.clientId == selectedClientId).toList();

  final filteredProjectIds = {for (final p in projects) p.id};

  final transactions = selectedClientId == null
      ? allTransactions
      : allTransactions
          .where((t) => t.projectId != null && filteredProjectIds.contains(t.projectId))
          .toList();

  final meetings = selectedClientId == null
      ? allMeetings
      : allMeetings.where((m) => m.clientId == selectedClientId).toList();

  final clients = selectedClientId == null
      ? allClients
      : allClients.where((c) => c.id == selectedClientId).toList();

  // KPI calculations
  double totalIncome;
  double totalExpense;
  double totalDue;
  double netProfit;

  if (selectedClientId == null &&
      (dashboard.totalIncome > 0 ||
          dashboard.totalExpense > 0 ||
          dashboard.totalDue > 0 ||
          transactions.isEmpty)) {
    totalIncome = dashboard.totalIncome;
    totalExpense = dashboard.totalExpense;
    netProfit = dashboard.netProfit;
    totalDue = dashboard.totalDue;
  } else {
    totalIncome = transactions
        .where((t) => t.isIncome && t.isPaid)
        .fold(0.0, (sum, t) => sum + t.amount);
    totalExpense = transactions
        .where((t) => !t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
    totalDue = transactions
        .where((t) => t.isIncome && !t.isPaid)
        .fold(0.0, (sum, t) => sum + t.amount);
    netProfit = totalIncome - totalExpense;
  }

  final incomeThisMonth = transactions.where((t) {
    if (!t.isIncome || !t.isPaid) return false;
    final d = _parseDateOnly(t.paidDate ?? t.dueDate);
    return d != null && d.year == today.year && d.month == today.month;
  }).fold(0.0, (sum, t) => sum + t.amount);

  final expenseThisMonth = transactions.where((t) {
    if (t.isIncome) return false;
    final d = _parseDateOnly(t.paidDate ?? t.dueDate);
    return d != null && d.year == today.year && d.month == today.month;
  }).fold(0.0, (sum, t) => sum + t.amount);

  final netThisMonth = incomeThisMonth - expenseThisMonth;

  // Pending dues
  final pendingList = transactions
      .where((t) => t.isIncome && !t.isPaid)
      .toList()
    ..sort((a, b) {
      final da = _parseDateOnly(a.dueDate) ?? DateTime(2099);
      final db = _parseDateOnly(b.dueDate) ?? DateTime(2099);
      return da.compareTo(db);
    });

  final pendingDues = pendingList.map((tx) {
    final project = tx.projectId != null ? projectById[tx.projectId!] : null;
    final client = project?.clientId != null ? clientById[project!.clientId!] : null;
    return PendingDueItem(transaction: tx, project: project, client: client);
  }).toList();

  // Chart series (bucketed income)
  List<ChartPoint> buildChart(int days, int buckets) {
    final start = today.subtract(Duration(days: days - 1));
    final step = (days / buckets).ceil().clamp(1, days);
    final points = <ChartPoint>[];

    for (var i = 0; i < buckets; i++) {
      final bucketStart = start.add(Duration(days: i * step));
      var bucketEnd = bucketStart.add(Duration(days: step - 1));
      if (bucketEnd.isAfter(today)) bucketEnd = today;
      if (bucketStart.isAfter(today)) break;

      final sum = transactions.where((t) {
        if (!t.isIncome || !t.isPaid) return false;
        final d = _parseDateOnly(t.paidDate ?? t.dueDate);
        if (d == null) return false;
        return !d.isBefore(bucketStart) && !d.isAfter(bucketEnd);
      }).fold(0.0, (s, t) => s + t.amount);

      points.add(
        ChartPoint(
          date: bucketEnd,
          amount: sum,
          label: DateFormat('dd MMM').format(bucketEnd),
        ),
      );
    }
    return points;
  }

  final chart30 = buildChart(30, 10);
  final chart90 = buildChart(90, 10);
  final incomeGrowth30 = chart30.fold(0.0, (s, p) => s + p.amount);
  final incomeGrowth90 = chart90.fold(0.0, (s, p) => s + p.amount);

  // Next meeting (prefer upcoming scheduled meetings, fallback to dashboard.todaysMeetings)
  final sourceMeetings =
      meetings.isNotEmpty || selectedClientId != null ? meetings : dashboard.todaysMeetings;
  final upcomingMeetings = sourceMeetings.where((m) {
    if (m.isCompleted) return false;
    final d = _parseDateOnly(m.meetingDate);
    return d == null || !d.isBefore(today);
  }).toList()
    ..sort((a, b) {
      final da = _parseDateOnly(a.meetingDate) ?? DateTime(2099);
      final db = _parseDateOnly(b.meetingDate) ?? DateTime(2099);
      return da.compareTo(db);
    });
  final nextMeeting = upcomingMeetings.isNotEmpty ? upcomingMeetings.first : null;

  // Upcoming milestones (running projects with deadlines)
  final upcomingMilestones = projects.where((p) => !p.isCompleted).toList()
    ..sort((a, b) {
      final da = _parseDateOnly(a.endDate) ?? DateTime(2099);
      final db = _parseDateOnly(b.endDate) ?? DateTime(2099);
      return da.compareTo(db);
    });

  // Top project this month
  final activeProjects = projects.where((p) => !p.isCompleted).toList()
    ..sort((a, b) => b.totalValue.compareTo(a.totalValue));
  final sortedAllProjects = [...projects]
    ..sort((a, b) => b.totalValue.compareTo(a.totalValue));
  final topProject = activeProjects.isNotEmpty
      ? activeProjects.first
      : (sortedAllProjects.isNotEmpty ? sortedAllProjects.first : null);

  // Project progress pulse list
  final progressProjects = [
    ...activeProjects,
    ...projects.where((p) => p.isCompleted),
  ].take(3).toList();

  // Week ahead strip (2 days back + today + 4 days forward)
  final weekStart = today.subtract(const Duration(days: 2));
  final weekDays = List.generate(7, (index) {
    final day = weekStart.add(Duration(days: index));
    final events = <WeekEventItem>[];

    for (final tx in transactions) {
      final payDate = _parseDateOnly(tx.paidDate);
      final dueDate = _parseDateOnly(tx.dueDate);
      if (tx.isIncome && tx.isPaid && payDate != null && _isSameDay(payDate, day)) {
        events.add(
          WeekEventItem(
            type: WeekEventType.payment,
            title: '${formatCurrency(tx.amount)} • ${tx.title}',
            subtitle: tx.projectTitle ?? 'Payment',
          ),
        );
      } else if (tx.isIncome && !tx.isPaid && dueDate != null && _isSameDay(dueDate, day)) {
        events.add(
          WeekEventItem(
            type: WeekEventType.due,
            title: 'Due: ${tx.projectTitle ?? tx.title}',
            subtitle: formatCurrency(tx.amount),
          ),
        );
      }
    }

    for (final m in sourceMeetings) {
      final md = _parseDateOnly(m.meetingDate);
      if (md != null && _isSameDay(md, day)) {
        final timeLabel = formatDisplayTime(m.meetingTime);
        events.add(
          WeekEventItem(
            type: WeekEventType.meeting,
            title: timeLabel.isNotEmpty ? '$timeLabel • ${m.title}' : m.title,
            subtitle: m.clientName ?? 'Meeting',
          ),
        );
      }
    }

    for (final p in projects) {
      final ed = _parseDateOnly(p.endDate);
      if (ed != null && _isSameDay(ed, day) && !p.isCompleted) {
        events.add(
          WeekEventItem(
            type: WeekEventType.milestone,
            title: 'Due: ${p.title}',
            subtitle: 'Milestone',
          ),
        );
      }
    }

    return WeekDaySummary(
      date: day,
      isToday: _isSameDay(day, today),
      events: events,
    );
  });

  // Clients pulse
  int activeClientsCount = 0;
  int dueClientsCount = 0;
  int upcomingClientsCount = 0;
  final clientPulses = <ClientPulseItem>[];

  for (final client in clients) {
    final cProjects = allProjects.where((p) => p.clientId == client.id).toList();
    final hasActiveProject = cProjects.any((p) => !p.isCompleted);
    final totalClientDue = cProjects.fold(0.0, (s, p) => s + p.dueAmount);
    final hasUpcomingMeeting = allMeetings.any((m) {
      if (m.clientId != client.id || m.isCompleted) return false;
      final d = _parseDateOnly(m.meetingDate);
      return d != null && !d.isBefore(today);
    });

    if (hasActiveProject) activeClientsCount++;
    if (totalClientDue > 0) dueClientsCount++;
    if (hasUpcomingMeeting) upcomingClientsCount++;

    final status = totalClientDue > 0
        ? ClientPulseStatus.pending
        : (hasUpcomingMeeting
            ? ClientPulseStatus.upcoming
            : ClientPulseStatus.paid);

    clientPulses.add(
      ClientPulseItem(
        client: client,
        subtitle: cProjects.isNotEmpty
            ? cProjects.first.title
            : (client.company ?? client.phone),
        status: status,
        dueAmount: totalClientDue,
      ),
    );
  }

  clientPulses.sort((a, b) {
    if (a.status == ClientPulseStatus.pending &&
        b.status != ClientPulseStatus.pending) {
      return -1;
    }
    if (b.status == ClientPulseStatus.pending &&
        a.status != ClientPulseStatus.pending) {
      return 1;
    }
    return b.dueAmount.compareTo(a.dueAmount);
  });

  // Recent activity feed
  final activities = <ActivityLogItem>[];

  for (final tx in transactions) {
    final rawDate = tx.paidDate ?? tx.dueDate;
    activities.add(
      ActivityLogItem(
        kind: tx.isIncome ? ActivityKind.income : ActivityKind.expense,
        title: tx.isIncome
            ? '${tx.isPaid ? tr('Received', 'প্রাপ্ত') : tr('Pending', 'বাকি')} "${tx.title}"'
            : '${tr('Logged expense', 'খরচ যুক্ত হয়েছে')} "${tx.title}"',
        subtitle: formatCurrency(tx.amount),
        date: _parseDateOnly(rawDate),
        dateLabel: _shortDate(rawDate),
      ),
    );
  }

  for (final m in sourceMeetings) {
    activities.add(
      ActivityLogItem(
        kind: ActivityKind.meeting,
        title: m.clientName != null
            ? tr(
                'Scheduled meeting with ${m.clientName}',
                '${m.clientName} এর সাথে মিটিং নির্ধারিত',
              )
            : tr('Scheduled meeting', 'মিটিং নির্ধারিত হয়েছে'),
        subtitle: m.title,
        date: _parseDateOnly(m.meetingDate),
        dateLabel: _shortDate(m.meetingDate),
      ),
    );
  }

  for (final p in projects) {
    activities.add(
      ActivityLogItem(
        kind: ActivityKind.project,
        title: '${tr('Project', 'প্রজেক্ট')} "${p.title}"',
        subtitle: '${tr('Value', 'মূল্য')}: ${formatCurrency(p.totalValue)}',
        date: _parseDateOnly(p.startDate ?? p.endDate),
        dateLabel: _shortDate(p.startDate ?? p.endDate),
      ),
    );
  }

  activities.sort((a, b) {
    final da = a.date ?? DateTime(1990);
    final db = b.date ?? DateTime(1990);
    return db.compareTo(da);
  });

  return DashboardSnapshot(
    netProfit: netProfit,
    totalIncome: totalIncome,
    totalExpense: totalExpense,
    totalDue: totalDue,
    netThisMonth: netThisMonth,
    incomeThisMonth: incomeThisMonth,
    expenseThisMonth: expenseThisMonth,
    pendingDueCount: pendingDues.length,
    incomeGrowth30: incomeGrowth30,
    incomeGrowth90: incomeGrowth90,
    chart30: chart30,
    chart90: chart90,
    nextMeeting: nextMeeting,
    upcomingMilestones: upcomingMilestones.take(2).toList(),
    pendingDues: pendingDues,
    topProject: topProject,
    progressProjects: progressProjects,
    weekDays: weekDays,
    activeClientsCount: activeClientsCount,
    dueClientsCount: dueClientsCount,
    upcomingClientsCount: upcomingClientsCount,
    clientPulses: clientPulses.take(4).toList(),
    recentActivities: activities.take(6).toList(),
  );
}
