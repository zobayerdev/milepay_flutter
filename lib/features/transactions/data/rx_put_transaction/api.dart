import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/networks/dio/dio.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/exception_handler/data_source.dart';

final class PutTransactionApi {
  static final PutTransactionApi _singleton = PutTransactionApi._internal();
  PutTransactionApi._internal();
  static PutTransactionApi get instance => _singleton;

  Future<Map> putTransaction(Map<String, dynamic> data) async {
    try {
      Response response = await putHttp(Endpoints.transactions(), data);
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
