import 'package:milepay_flutter/features/projects/model/task_model.dart';
import 'package:milepay_flutter/features/transactions/model/transaction_model.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';

class ProjectModel {
  final int id;
  final int? clientId;
  final String? clientName;
  final String title;
  final double totalValue;
  final String? startDate;
  final String? endDate;
  final String status;
  final String? credentialsNotes;
  final int totalTasks;
  final int doneTasks;
  final double paidAmount;
  final double dueAmount;
  final double workProgress;
  final double paymentProgress;

  const ProjectModel({
    required this.id,
    this.clientId,
    this.clientName,
    required this.title,
    required this.totalValue,
    this.startDate,
    this.endDate,
    required this.status,
    this.credentialsNotes,
    required this.totalTasks,
    required this.doneTasks,
    required this.paidAmount,
    required this.dueAmount,
    required this.workProgress,
    required this.paymentProgress,
  });

  bool get isCompleted => status.toLowerCase() == 'completed';

  factory ProjectModel.fromJson(Map<dynamic, dynamic> json) {
    final nestedClient = json['client'];
    final resolvedClientId = parseNullableInt(
      json['client_id'] ?? (nestedClient is Map ? nestedClient['id'] : null),
    );
    final resolvedClientName = parseNullableString(
      json['client_name'] ??
          (nestedClient is Map ? nestedClient['name'] : null),
    );

    final totalValue = parseDouble(
      json['total_value'] ?? json['budget'] ?? json['amount'],
    );
    final paidAmount = parseDouble(json['paid_amount'] ?? json['total_paid']);
    final rawDue = json['due_amount'] ?? json['remaining_due'];
    final dueAmount = rawDue != null
        ? parseDouble(rawDue)
        : (totalValue - paidAmount).clamp(0.0, double.infinity);

    final totalTasks = parseInt(json['total_tasks']);
    final doneTasks = parseInt(json['done_tasks']);

    final rawWorkProgress = json['work_progress'];
    final workProgress = rawWorkProgress != null
        ? parseDouble(rawWorkProgress)
        : (totalTasks > 0 ? (doneTasks / totalTasks) * 100.0 : 0.0);

    final rawPaymentProgress = json['payment_progress'];
    final paymentProgress = rawPaymentProgress != null
        ? parseDouble(rawPaymentProgress)
        : (totalValue > 0 ? (paidAmount / totalValue) * 100.0 : 0.0);

    return ProjectModel(
      id: parseInt(json['id'] ?? json['project_id']),
      clientId: resolvedClientId,
      clientName: resolvedClientName,
      title: parseString(json['title'] ?? json['name']),
      totalValue: totalValue,
      startDate: parseNullableString(json['start_date']),
      endDate: parseNullableString(json['end_date'] ?? json['deadline']),
      status: parseString(json['status'], fallback: 'running').toLowerCase(),
      credentialsNotes: parseNullableString(
        json['credentials_notes'] ?? json['credentials'] ?? json['notes'],
      ),
      totalTasks: totalTasks,
      doneTasks: doneTasks,
      paidAmount: paidAmount,
      dueAmount: dueAmount,
      workProgress: workProgress.clamp(0.0, 100.0),
      paymentProgress: paymentProgress.clamp(0.0, 100.0),
    );
  }

  static List<ProjectModel> listFromResponse(Map<dynamic, dynamic> json) {
    final raw = json['data'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((item) => ProjectModel.fromJson(item))
          .toList();
    }
    if (raw is Map && raw['projects'] is List) {
      return (raw['projects'] as List)
          .whereType<Map>()
          .map((item) => ProjectModel.fromJson(item))
          .toList();
    }
    return const [];
  }

  static ProjectModel? singleFromResponse(
    Map<dynamic, dynamic> json, {
    int? expectedId,
  }) {
    final raw = json['data'];

    if (raw is List) {
      final list = raw
          .whereType<Map>()
          .map((item) => ProjectModel.fromJson(item))
          .toList();
      if (list.isEmpty) return null;
      if (expectedId != null) {
        for (final p in list) {
          if (p.id == expectedId) return p;
        }
      }
      return list.first;
    }

    if (raw is Map) {
      final innerProject = raw['project'];
      if (innerProject is Map) {
        final merged = <dynamic, dynamic>{...raw, ...innerProject};
        return ProjectModel.fromJson(merged);
      }
      return ProjectModel.fromJson(raw);
    }

    if (json['project'] is Map) {
      return ProjectModel.fromJson(json['project'] as Map);
    }

    if (json['id'] != null || json['project_id'] != null) {
      return ProjectModel.fromJson(json);
    }

    return null;
  }

  static List<TaskModel> embeddedTasksFromResponse(
    Map<dynamic, dynamic> json, {
    required int projectId,
  }) {
    final data = json['data'];
    dynamic rawTasks;
    if (data is Map) {
      rawTasks = data['tasks'];
      if (rawTasks == null && data['project'] is Map) {
        rawTasks = (data['project'] as Map)['tasks'];
      }
    }
    rawTasks ??= json['tasks'];

    if (rawTasks is List) {
      return rawTasks.whereType<Map>().map((item) {
        final map = item['project_id'] != null
            ? item
            : <dynamic, dynamic>{...item, 'project_id': projectId};
        return TaskModel.fromJson(map);
      }).toList();
    }
    return const [];
  }

  static List<TransactionModel> embeddedTransactionsFromResponse(
    Map<dynamic, dynamic> json, {
    required int projectId,
  }) {
    final data = json['data'];
    dynamic rawTx;
    if (data is Map) {
      rawTx = data['transactions'] ?? data['installments'] ?? data['payments'];
      if (rawTx == null && data['project'] is Map) {
        final proj = data['project'] as Map;
        rawTx = proj['transactions'] ?? proj['installments'] ?? proj['payments'];
      }
    }
    rawTx ??= json['transactions'] ?? json['installments'];

    if (rawTx is List) {
      return rawTx.whereType<Map>().map((item) {
        final map = item['project_id'] != null
            ? item
            : <dynamic, dynamic>{...item, 'project_id': projectId};
        return TransactionModel.fromJson(map);
      }).toList();
    }
    return const [];
  }
}
