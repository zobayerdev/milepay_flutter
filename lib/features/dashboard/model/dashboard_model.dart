import 'package:milepay_flutter/features/meetings/model/meeting_model.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';

class DashboardModel {
  final double totalIncome;
  final double totalExpense;
  final double netProfit;
  final double totalDue;
  final double expectedThisMonth;
  final int runningProjects;
  final int completedProjects;
  final List<MeetingModel> todaysMeetings;

  const DashboardModel({
    required this.totalIncome,
    required this.totalExpense,
    required this.netProfit,
    required this.totalDue,
    required this.expectedThisMonth,
    required this.runningProjects,
    required this.completedProjects,
    required this.todaysMeetings,
  });

  factory DashboardModel.fromJson(Map<dynamic, dynamic> json) {
    final data = json['data'] is Map ? json['data'] as Map : json;
    final rawMeetings = data['todays_meetings'] ?? data['today_meetings'];
    final meetings = <MeetingModel>[];
    if (rawMeetings is List) {
      for (final item in rawMeetings) {
        if (item is Map) {
          meetings.add(MeetingModel.fromJson(item));
        }
      }
    }

    return DashboardModel(
      totalIncome: parseDouble(data['total_income']),
      totalExpense: parseDouble(data['total_expense']),
      netProfit: parseDouble(data['net_profit']),
      totalDue: parseDouble(data['total_due'] ?? data['due']),
      expectedThisMonth: parseDouble(
        data['expected_month'] ?? data['expected_this_month'],
      ),
      runningProjects: parseInt(
        data['running_projects'] ?? data['running_projects_count'],
      ),
      completedProjects: parseInt(
        data['completed_projects'] ?? data['completed_projects_count'],
      ),
      todaysMeetings: meetings,
    );
  }
}
