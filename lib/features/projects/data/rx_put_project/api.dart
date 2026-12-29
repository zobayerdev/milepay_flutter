import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/networks/dio/dio.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/exception_handler/data_source.dart';

final class PutProjectApi {
  static final PutProjectApi _singleton = PutProjectApi._internal();
  PutProjectApi._internal();
  static PutProjectApi get instance => _singleton;

  Future<Map> putProject(Map<String, dynamic> data) async {
    try {
      Response response = await putHttp(Endpoints.projects(), data);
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
