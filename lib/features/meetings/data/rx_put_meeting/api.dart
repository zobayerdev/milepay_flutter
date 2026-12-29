import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/networks/dio/dio.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/exception_handler/data_source.dart';

final class PutMeetingApi {
  static final PutMeetingApi _singleton = PutMeetingApi._internal();
  PutMeetingApi._internal();
  static PutMeetingApi get instance => _singleton;

  Future<Map> putMeeting(Map<String, dynamic> data) async {
    try {
      Response response = await putHttp(Endpoints.meetings(), data);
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
