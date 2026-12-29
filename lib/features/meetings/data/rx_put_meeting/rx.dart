import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/common_widgets/custom_toast.dart';
import 'package:milepay_flutter/helpers/offline_sync_service.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/rx_base.dart';
import 'package:rxdart/rxdart.dart';

import 'api.dart';

final class PutMeetingRx extends RxResponseInt {
  final api = PutMeetingApi.instance;

  String message = 'Something went wrong';

  PutMeetingRx({required super.empty, required super.dataFetcher});

  ValueStream get fillData => dataFetcher.stream;

  Future<bool> put({
    required int id,
    int? clientId,
    String? topic,
    String? meetingDate,
    String? meetingTime,
    String? status,
  }) async {
    final payload = <String, dynamic>{
      'id': id,
      'client_id': ?clientId,
      'topic': ?topic,
      'meeting_date': ?meetingDate,
      'meeting_time': ?meetingTime,
      'status': ?status,
    };
    try {
      final resdata = await api.putMeeting(payload);
      return await handleSuccessWithReturn(resdata);
    } catch (error) {
      if (OfflineSyncService.isNetworkError(error)) {
        final queued = await OfflineSyncService.enqueueMutation(
          method: 'PUT',
          path: Endpoints.meetings(),
          entity: 'meetings',
          body: payload,
          targetId: id,
          label: 'Update meeting #$id',
        );
        return await handleSuccessWithReturn(queued);
      }
      return await handleErrorWithReturn(error);
    }
  }

  @override
  handleSuccessWithReturn(data) async {
    dataFetcher.sink.add(data);
    message = data['message']?.toString() ?? 'Meeting updated.';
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
