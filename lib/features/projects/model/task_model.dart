import 'package:milepay_flutter/helpers/format_helper.dart';

class TaskModel {
  final int id;
  final int projectId;
  final String title;
  final bool isDone;
  final String? createdAt;

  const TaskModel({
    required this.id,
    required this.projectId,
    required this.title,
    required this.isDone,
    this.createdAt,
  });

  factory TaskModel.fromJson(Map<dynamic, dynamic> json) {
    return TaskModel(
      id: parseInt(json['id']),
      projectId: parseInt(json['project_id']),
      title: parseString(json['title']),
      isDone: parseBool(json['is_done']),
      createdAt: parseNullableString(json['created_at']),
    );
  }

  static List<TaskModel> listFromResponse(Map<dynamic, dynamic> json) {
    final raw = json['data'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((item) => TaskModel.fromJson(item))
          .toList();
    }
    return const [];
  }
}
