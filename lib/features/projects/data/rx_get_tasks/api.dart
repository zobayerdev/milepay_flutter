import 'package:dio/dio.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/networks/dio/dio.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/exception_handler/data_source.dart';

final class GetTasksApi {
  static final GetTasksApi _singleton = GetTasksApi._internal();
  GetTasksApi._internal();
  static GetTasksApi get instance => _singleton;

  Future<Map> getTasks({required int projectId}) async {
    try {
      Response response = await getHttp(Endpoints.tasks(projectId: projectId));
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
