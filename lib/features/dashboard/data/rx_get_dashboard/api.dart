import 'package:dio/dio.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/networks/dio/dio.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/exception_handler/data_source.dart';

final class GetDashboardApi {
  static final GetDashboardApi _singleton = GetDashboardApi._internal();
  GetDashboardApi._internal();
  static GetDashboardApi get instance => _singleton;

  Future<Map> getDashboard() async {
    try {
      Response response = await getHttp(Endpoints.dashboard());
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
