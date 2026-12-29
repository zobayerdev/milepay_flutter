import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/common_widgets/custom_toast.dart';
import 'package:milepay_flutter/helpers/offline_sync_service.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/rx_base.dart';
import 'package:rxdart/rxdart.dart';

import 'api.dart';

final class PostTransactionRx extends RxResponseInt {
  final api = PostTransactionApi.instance;

  String message = 'Something went wrong';

  PostTransactionRx({required super.empty, required super.dataFetcher});

  ValueStream get fillData => dataFetcher.stream;

  Future<bool> post({
    required String title,
    required double amount,
    required String type,
    int? projectId,
    String? paymentMethod,
    required String status,
    String? dueDate,
    String? paidDate,
  }) async {
    final payload = <String, dynamic>{
      'title': title,
      'amount': amount,
      'type': type,
      if (type == 'income' && projectId != null) 'project_id': projectId,
      if (paymentMethod != null && paymentMethod.isNotEmpty)
        'payment_method': paymentMethod,
      'status': status,
      if (dueDate != null && dueDate.isNotEmpty) 'due_date': dueDate,
      if (paidDate != null && paidDate.isNotEmpty) 'paid_date': paidDate,
    };
    try {
      final resdata = await api.postTransaction(payload);
      return await handleSuccessWithReturn(resdata);
    } catch (error) {
      if (OfflineSyncService.isNetworkError(error)) {
        final queued = await OfflineSyncService.enqueueMutation(
          method: 'POST',
          path: Endpoints.transactions(),
          entity: 'transactions',
          body: payload,
          label: 'Add transaction: $title',
        );
        return await handleSuccessWithReturn(queued);
      }
      return await handleErrorWithReturn(error);
    }
  }

  @override
  handleSuccessWithReturn(data) async {
    dataFetcher.sink.add(data);
    message = data['message']?.toString() ?? 'Transaction added.';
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
