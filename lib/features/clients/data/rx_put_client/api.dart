import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/networks/dio/dio.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/exception_handler/data_source.dart';

final class PutClientApi {
  static final PutClientApi _singleton = PutClientApi._internal();
  PutClientApi._internal();
  static PutClientApi get instance => _singleton;

  Future<Map> putClient(Map<String, dynamic> data) async {
    try {
      Response response = await putHttp(Endpoints.clients(), data);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(json.encode(response.data));
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
