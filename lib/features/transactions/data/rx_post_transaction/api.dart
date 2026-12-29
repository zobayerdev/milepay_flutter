import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/networks/dio/dio.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/exception_handler/data_source.dart';

final class PostTransactionApi {
  static final PostTransactionApi _singleton = PostTransactionApi._internal();
  PostTransactionApi._internal();
  static PostTransactionApi get instance => _singleton;

  Future<Map> postTransaction(Map<String, dynamic> data) async {
    try {
      Response response = await postHttp(Endpoints.transactions(), data);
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
