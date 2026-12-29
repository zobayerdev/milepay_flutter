import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/common_widgets/custom_toast.dart';
import 'package:milepay_flutter/helpers/offline_sync_service.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/rx_base.dart';
import 'package:rxdart/rxdart.dart';

import 'api.dart';

final class PutProjectRx extends RxResponseInt {
  final api = PutProjectApi.instance;

  String message = 'Something went wrong';

  PutProjectRx({required super.empty, required super.dataFetcher});

  ValueStream get fillData => dataFetcher.stream;

  Future<bool> put({
    required int id,
    int? clientId,
    String? title,
    double? totalValue,
    String? startDate,
    String? endDate,
    String? status,
    String? credentialsNotes,
  }) async {
    final payload = <String, dynamic>{
      'id': id,
      'client_id': ?clientId,
      'title': ?title,
      'total_value': ?totalValue,
      'start_date': ?startDate,
      'end_date': ?endDate,
      'status': ?status,
      'credentials_notes': ?credentialsNotes,
    };
    try {
      final resdata = await api.putProject(payload);
      return await handleSuccessWithReturn(resdata);
    } catch (error) {
      if (OfflineSyncService.isNetworkError(error)) {
        final queued = await OfflineSyncService.enqueueMutation(
          method: 'PUT',
          path: Endpoints.projects(),
          entity: 'projects',
          body: payload,
          targetId: id,
          label: 'Update project #$id',
        );
        return await handleSuccessWithReturn(queued);
      }
      return await handleErrorWithReturn(error);
    }
  }

  @override
  handleSuccessWithReturn(data) async {
    dataFetcher.sink.add(data);
    message = data['message']?.toString() ?? 'Project updated successfully.';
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
