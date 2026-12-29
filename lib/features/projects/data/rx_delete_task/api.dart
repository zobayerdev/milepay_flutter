import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/networks/dio/dio.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/exception_handler/data_source.dart';

final class DeleteTaskApi {
  static final DeleteTaskApi _singleton = DeleteTaskApi._internal();
  DeleteTaskApi._internal();
  static DeleteTaskApi get instance => _singleton;

  Future<Map> deleteTask(int id) async {
    try {
      Response response = await deleteHttp(Endpoints.tasks(id: id));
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
