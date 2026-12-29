import 'package:dio/dio.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/networks/dio/dio.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/exception_handler/data_source.dart';

final class GetClientDetailsApi {
  static final GetClientDetailsApi _singleton = GetClientDetailsApi._internal();
  GetClientDetailsApi._internal();
  static GetClientDetailsApi get instance => _singleton;

  Future<Map> getClientDetails(int id) async {
    try {
      Response response = await getHttp(Endpoints.clients(id: id));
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
