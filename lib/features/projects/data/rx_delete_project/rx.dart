import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/common_widgets/custom_toast.dart';
import 'package:milepay_flutter/helpers/offline_sync_service.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/rx_base.dart';
import 'package:rxdart/rxdart.dart';

import 'api.dart';

final class DeleteProjectRx extends RxResponseInt {
  final api = DeleteProjectApi.instance;

  String message = 'Something went wrong';

  DeleteProjectRx({required super.empty, required super.dataFetcher});

  ValueStream get fillData => dataFetcher.stream;

  Future<bool> deleteProject({required int id}) async {
    try {
      final resdata = await api.deleteProject(id);
      return await handleSuccessWithReturn(resdata);
    } catch (error) {
      if (OfflineSyncService.isNetworkError(error)) {
        final queued = await OfflineSyncService.enqueueMutation(
          method: 'DELETE',
          path: Endpoints.projects(id: id),
          entity: 'projects',
          targetId: id,
          label: 'Delete project #$id',
        );
        return await handleSuccessWithReturn(queued);
      }
      return await handleErrorWithReturn(error);
    }
  }

  @override
  handleSuccessWithReturn(data) async {
    dataFetcher.sink.add(data);
    message = data['message']?.toString() ?? 'Project deleted successfully.';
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
