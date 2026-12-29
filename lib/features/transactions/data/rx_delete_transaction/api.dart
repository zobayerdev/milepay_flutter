import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/networks/dio/dio.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/exception_handler/data_source.dart';

final class DeleteTransactionApi {
  static final DeleteTransactionApi _singleton =
      DeleteTransactionApi._internal();
  DeleteTransactionApi._internal();
  static DeleteTransactionApi get instance => _singleton;

  Future<Map> deleteTransaction(int id) async {
    try {
      Response response = await deleteHttp(Endpoints.transactions(id: id));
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
