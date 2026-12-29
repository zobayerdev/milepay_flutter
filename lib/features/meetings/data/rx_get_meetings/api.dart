import 'package:dio/dio.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/networks/dio/dio.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/exception_handler/data_source.dart';

final class GetMeetingsApi {
  static final GetMeetingsApi _singleton = GetMeetingsApi._internal();
  GetMeetingsApi._internal();
  static GetMeetingsApi get instance => _singleton;

  Future<Map> getMeetings({int? id}) async {
    try {
      Response response = await getHttp(Endpoints.meetings(id: id));
      if (response.statusCode == 200 || response.statusCode == 201) {
        return normalizeJsonMap(response.data);
      } else {
        throw DataSource.DEFAULT.getFailure();
      }
    } catch (error) {
      rethrow;
    }
  }
}
