import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/common_widgets/custom_toast.dart';
import 'package:milepay_flutter/helpers/offline_sync_service.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/rx_base.dart';
import 'package:rxdart/rxdart.dart';

import 'api.dart';

final class PostMeetingRx extends RxResponseInt {
  final api = PostMeetingApi.instance;

  String message = 'Something went wrong';

  PostMeetingRx({required super.empty, required super.dataFetcher});

  ValueStream get fillData => dataFetcher.stream;

  Future<bool> post({
    int? clientId,
    required String topic,
    String? meetingDate,
    String? meetingTime,
    String? status,
  }) async {
    final payload = <String, dynamic>{
      'client_id': ?clientId,
      'topic': topic,
      if (meetingDate != null && meetingDate.isNotEmpty)
        'meeting_date': meetingDate,
      if (meetingTime != null && meetingTime.isNotEmpty)
        'meeting_time': meetingTime,
      if (status != null && status.isNotEmpty) 'status': status,
    };
    try {
      final resdata = await api.postMeeting(payload);
      return await handleSuccessWithReturn(resdata);
    } catch (error) {
      if (OfflineSyncService.isNetworkError(error)) {
        final queued = await OfflineSyncService.enqueueMutation(
          method: 'POST',
          path: Endpoints.meetings(),
          entity: 'meetings',
          body: payload,
          label: 'Add meeting: $topic',
        );
        return await handleSuccessWithReturn(queued);
      }
      return await handleErrorWithReturn(error);
    }
  }

  @override
  handleSuccessWithReturn(data) async {
    dataFetcher.sink.add(data);
    message = data['message']?.toString() ?? 'Meeting scheduled.';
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
