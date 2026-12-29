import 'package:milepay_flutter/helpers/format_helper.dart';

class ClientModel {
  final int id;
  final String name;
  final String phone;
  final String? company;
  final String? email;
  final String? address;
  final String? whatsappUrl;
  final String? createdAt;

  const ClientModel({
    required this.id,
    required this.name,
    required this.phone,
    this.company,
    this.email,
    this.address,
    this.whatsappUrl,
    this.createdAt,
  });

  factory ClientModel.fromJson(Map<dynamic, dynamic> json) {
    return ClientModel(
      id: parseInt(json['id']),
      name: parseString(json['name']),
      phone: parseString(json['phone']),
      company: parseNullableString(json['company']),
      email: parseNullableString(json['email']),
      address: parseNullableString(json['address']),
      whatsappUrl: parseNullableString(json['whatsapp_url']),
      createdAt: parseNullableString(json['created_at']),
    );
  }

  static List<ClientModel> listFromResponse(Map<dynamic, dynamic> json) {
    final raw = json['data'];
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((item) => ClientModel.fromJson(item))
          .toList();
    }
    if (raw is Map && raw['clients'] is List) {
      return (raw['clients'] as List)
          .whereType<Map>()
          .map((item) => ClientModel.fromJson(item))
          .toList();
    }
    if (json['clients'] is List) {
      return (json['clients'] as List)
          .whereType<Map>()
          .map((item) => ClientModel.fromJson(item))
          .toList();
    }
    return const [];
  }

  static ClientModel? singleFromResponse(Map<dynamic, dynamic> json) {
    final raw = json['data'];
    if (raw is Map) {
      final nested = raw['client'];
      if (nested is Map) {
        return ClientModel.fromJson(nested);
      }
      return ClientModel.fromJson(raw);
    }
    if (raw is List && raw.isNotEmpty && raw.first is Map) {
      return ClientModel.fromJson(raw.first as Map);
    }
    if (json['client'] is Map) {
      return ClientModel.fromJson(json['client'] as Map);
    }
    return null;
  }
}
