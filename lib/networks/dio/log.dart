import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import '../exception_handler/data_source.dart';

final class Logger extends Interceptor {
  static const String _startKey = '__req_start_ms';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      options.extra[_startKey] = DateTime.now().millisecondsSinceEpoch;
    }
    return super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      final start = response.requestOptions.extra[_startKey] as int?;
      final ms = start != null
          ? DateTime.now().millisecondsSinceEpoch - start
          : -1;
      final size = response.data?.toString().length ?? 0;
      log(
        '[API] ${response.requestOptions.method} ${response.requestOptions.path} '
        '-> ${response.statusCode} (${ms}ms, ~${size}chars)',
      );
    }
    return super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      final start = err.requestOptions.extra[_startKey] as int?;
      final ms = start != null
          ? DateTime.now().millisecondsSinceEpoch - start
          : -1;
      log(
        '[API ERR] ${err.requestOptions.method} ${err.requestOptions.path} '
        '-> ${err.response?.statusCode ?? err.type.name} (${ms}ms): ${err.message}',
      );
    }
    ErrorHandler.handle(err).failure;
    return super.onError(err, handler);
  }
}
