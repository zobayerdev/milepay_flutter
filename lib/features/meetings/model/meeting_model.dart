import 'package:milepay_flutter/helpers/format_helper.dart';

class MeetingModel {
  final int id;
  final int? clientId;
  final String? clientName;
  final String title;
  final String? meetingDate;
  final String? meetingTime;
  final String? location;
  final String? notes;
  final String status;

  const MeetingModel({
    required this.id,
    this.clientId,
    this.clientName,
    required this.title,
    this.meetingDate,
    this.meetingTime,
    this.location,
    this.notes,
    required this.status,
  });

  bool get isCompleted => status.toLowerCase() == 'completed';

  factory MeetingModel.fromJson(Map<dynamic, dynamic> json) {
    return MeetingModel(
      id: parseInt(json['id']),
      clientId: parseNullableInt(json['client_id']),
      clientName: parseNullableString(json['client_name']),
      title: parseString(json['topic'], fallback: parseString(json['title'])),
      meetingDate: parseNullableString(
        json['meeting_date'] ?? json['date'] ?? json['scheduled_at'],
      ),
      meetingTime: parseNullableString(json['meeting_time'] ?? json['time']),
      location: parseNullableString(
        json['location'] ?? json['meeting_link'] ?? json['link'],
      ),
      notes: parseNullableString(json['notes'] ?? json['description']),
      status: parseString(json['status'], fallback: 'scheduled').toLowerCase(),
    );
  }

  static List<MeetingModel> listFromResponse(Map<dynamic, dynamic> json) {
    final raw = json['data'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((item) => MeetingModel.fromJson(item))
          .toList();
    }
    return const [];
  }
}
