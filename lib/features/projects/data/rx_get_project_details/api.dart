import 'package:dio/dio.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/networks/dio/dio.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/exception_handler/data_source.dart';

final class GetProjectDetailsApi {
  static final GetProjectDetailsApi _singleton =
      GetProjectDetailsApi._internal();
  GetProjectDetailsApi._internal();
  static GetProjectDetailsApi get instance => _singleton;

  Future<Map> getProjectDetails(int id) async {
    try {
      Response response = await getHttp(Endpoints.projects(id: id));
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
