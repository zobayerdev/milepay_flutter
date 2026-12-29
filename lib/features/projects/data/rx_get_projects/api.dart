import 'package:dio/dio.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/networks/dio/dio.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/exception_handler/data_source.dart';

final class GetProjectsApi {
  static final GetProjectsApi _singleton = GetProjectsApi._internal();
  GetProjectsApi._internal();
  static GetProjectsApi get instance => _singleton;

  Future<Map> getProjects() async {
    try {
      Response response = await getHttp(Endpoints.projects());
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
