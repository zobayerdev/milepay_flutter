import 'package:milepay_flutter/helpers/format_helper.dart';

class TransactionModel {
  final int id;
  final String title;
  final double amount;
  final String type;
  final int? projectId;
  final String? projectTitle;
  final String? paymentMethod;
  final String status;
  final String? dueDate;
  final String? paidDate;

  const TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    this.projectId,
    this.projectTitle,
    this.paymentMethod,
    required this.status,
    this.dueDate,
    this.paidDate,
  });

  bool get isIncome => type.toLowerCase() == 'income';
  bool get isPaid => status.toLowerCase() == 'paid';

  factory TransactionModel.fromJson(Map<dynamic, dynamic> json) {
    return TransactionModel(
      id: parseInt(json['id']),
      title: parseString(json['title']),
      amount: parseDouble(json['amount']),
      type: parseString(json['type'], fallback: 'income').toLowerCase(),
      projectId: parseNullableInt(json['project_id']),
      projectTitle: parseNullableString(json['project_title']),
      paymentMethod: parseNullableString(json['payment_method']),
      status: parseString(json['status'], fallback: 'pending').toLowerCase(),
      dueDate: parseNullableString(json['due_date']),
      paidDate: parseNullableString(json['paid_date']),
    );
  }

  static List<TransactionModel> listFromResponse(Map<dynamic, dynamic> json) {
    final raw = json['data'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((item) => TransactionModel.fromJson(item))
          .toList();
    }
    return const [];
  }
}
