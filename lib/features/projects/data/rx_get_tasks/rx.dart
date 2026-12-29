import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/common_widgets/custom_toast.dart';
import 'package:milepay_flutter/helpers/offline_sync_service.dart';
import 'package:milepay_flutter/networks/rx_base.dart';
import 'package:rxdart/rxdart.dart';

import 'api.dart';

final class GetTasksRx extends RxResponseInt {
  final api = GetTasksApi.instance;

  String message = 'Something went wrong';
  int _lastProjectId = 0;

  GetTasksRx({required super.empty, required super.dataFetcher});

  ValueStream get fillData => dataFetcher.stream;

  Future<bool> fetchTasks({required int projectId}) async {
    _lastProjectId = projectId;
    final cached = OfflineSyncService.readCache(
      OfflineSyncService.keyTasks(projectId),
    );
    if (cached != null) {
      dataFetcher.sink.add(cached);
    }
    try {
      final resdata = await api.getTasks(projectId: projectId);
      return await handleSuccessWithReturn(resdata);
    } catch (error) {
      return await handleErrorWithReturn(error);
    }
  }

  @override
  handleSuccessWithReturn(data) async {
    OfflineSyncService.markOnline();
    OfflineSyncService.saveCache(
      OfflineSyncService.keyTasks(_lastProjectId),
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
        OfflineSyncService.keyTasks(_lastProjectId),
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
