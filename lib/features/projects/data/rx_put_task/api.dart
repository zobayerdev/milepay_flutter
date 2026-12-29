import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/networks/dio/dio.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/exception_handler/data_source.dart';

final class PutTaskApi {
  static final PutTaskApi _singleton = PutTaskApi._internal();
  PutTaskApi._internal();
  static PutTaskApi get instance => _singleton;

  Future<Map> putTask(Map<String, dynamic> data) async {
    try {
      Response response = await putHttp(Endpoints.tasks(), data);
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
