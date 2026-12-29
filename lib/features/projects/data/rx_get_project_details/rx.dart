import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/common_widgets/custom_toast.dart';
import 'package:milepay_flutter/helpers/offline_sync_service.dart';
import 'package:milepay_flutter/networks/rx_base.dart';
import 'package:rxdart/rxdart.dart';

import 'api.dart';

final class GetProjectDetailsRx extends RxResponseInt {
  final api = GetProjectDetailsApi.instance;

  String message = 'Something went wrong';
  int _lastId = 0;

  GetProjectDetailsRx({required super.empty, required super.dataFetcher});

  ValueStream get fillData => dataFetcher.stream;

  Future<bool> fetchProjectDetails({required int id}) async {
    _lastId = id;
    final cached = OfflineSyncService.readCache(
      OfflineSyncService.keyProjectDetails(id),
    );
    if (cached != null) {
      dataFetcher.sink.add(cached);
    }
    try {
      final resdata = await api.getProjectDetails(id);
      return await handleSuccessWithReturn(resdata);
    } catch (error) {
      return await handleErrorWithReturn(error);
    }
  }

  @override
  handleSuccessWithReturn(data) async {
    if (data is Map && data['status'] == false) {
      message = data['message']?.toString() ?? 'Failed to load project details.';
      customToastMessage('Error', message);
      return false;
    }
    OfflineSyncService.markOnline();
    OfflineSyncService.saveCache(
      OfflineSyncService.keyProjectDetails(_lastId),
      data,
    );
    message = '';
    dataFetcher.sink.add(data);
    return true;
  }

  @override
  handleErrorWithReturn(error) {
    log(error.toString());
    if (OfflineSyncService.isNetworkError(error)) {
      OfflineSyncService.reportNetworkFailure(error);
      final cached = OfflineSyncService.readCache(
        OfflineSyncService.keyProjectDetails(_lastId),
      );
      if (cached != null) {
        dataFetcher.sink.add(cached);
      }
      message = 'Offline — showing cached project data.';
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
