import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/networks/dio/dio.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/exception_handler/data_source.dart';

final class PostClientApi {
  static final PostClientApi _singleton = PostClientApi._internal();
  PostClientApi._internal();
  static PostClientApi get instance => _singleton;

  Future<Map> postClient(Map<String, dynamic> data) async {
    try {
      Response response = await postHttp(Endpoints.clients(), data);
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
