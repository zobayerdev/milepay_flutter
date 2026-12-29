import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/common_widgets/custom_toast.dart';
import 'package:milepay_flutter/helpers/offline_sync_service.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/rx_base.dart';
import 'package:rxdart/rxdart.dart';

import 'api.dart';

final class PostTaskRx extends RxResponseInt {
  final api = PostTaskApi.instance;

  String message = 'Something went wrong';

  PostTaskRx({required super.empty, required super.dataFetcher});

  ValueStream get fillData => dataFetcher.stream;

  Future<bool> post({required int projectId, required String title}) async {
    final payload = <String, dynamic>{
      'project_id': projectId,
      'title': title,
    };
    try {
      final resdata = await api.postTask(payload);
      return await handleSuccessWithReturn(resdata);
    } catch (error) {
      if (OfflineSyncService.isNetworkError(error)) {
        final queued = await OfflineSyncService.enqueueMutation(
          method: 'POST',
          path: Endpoints.tasks(),
          entity: 'tasks',
          body: payload,
          label: 'Add task: $title',
        );
        return await handleSuccessWithReturn(queued);
      }
      return await handleErrorWithReturn(error);
    }
  }

  @override
  handleSuccessWithReturn(data) async {
    dataFetcher.sink.add(data);
    message = data['message']?.toString() ?? 'Task added.';
    customToastMessage(
      data['offline'] == true ? 'Offline' : 'Success',
      message,
    );
    return true;
  }

  @override
  handleErrorWithReturn(error) {
    String errMsg = 'Something went wrong';
    log(error.toString());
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
