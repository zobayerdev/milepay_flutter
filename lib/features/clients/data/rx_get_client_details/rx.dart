import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/common_widgets/custom_toast.dart';
import 'package:milepay_flutter/helpers/offline_sync_service.dart';
import 'package:milepay_flutter/networks/rx_base.dart';
import 'package:rxdart/rxdart.dart';

import 'api.dart';

final class GetClientDetailsRx extends RxResponseInt {
  final api = GetClientDetailsApi.instance;

  String message = 'Something went wrong';
  int _lastId = 0;

  GetClientDetailsRx({required super.empty, required super.dataFetcher});

  ValueStream get fillData => dataFetcher.stream;

  Future<bool> fetchClientDetails({required int id}) async {
    _lastId = id;
    final cached = OfflineSyncService.readCache(
      OfflineSyncService.keyClientDetails(id),
    );
    if (cached != null) {
      dataFetcher.sink.add(cached);
    }
    try {
      final resdata = await api.getClientDetails(id);
      return await handleSuccessWithReturn(resdata);
    } catch (error) {
      return await handleErrorWithReturn(error);
    }
  }

  @override
  handleSuccessWithReturn(data) async {
    OfflineSyncService.markOnline();
    OfflineSyncService.saveCache(
      OfflineSyncService.keyClientDetails(_lastId),
      data,
    );
    dataFetcher.sink.add(data);
    return true;
  }

  @override
  handleErrorWithReturn(error) {
    log(error.toString());
    if (OfflineSyncService.isNetworkError(error)) {
      OfflineSyncService.reportNetworkFailure(error);
      final cached = OfflineSyncService.readCache(
        OfflineSyncService.keyClientDetails(_lastId),
      );
      if (cached != null) {
        dataFetcher.sink.add(cached);
      }
      return false;
    }
    String errMsg = 'Something went wrong';
    if (error is DioException) {
      final body = error.response?.data;
      if (body is Map && body['message'] != null) {
        errMsg = body['message'].toString();
      }
    }
    message = errMsg;
    customToastMessage('Error', errMsg);
    return false;
  }
}
