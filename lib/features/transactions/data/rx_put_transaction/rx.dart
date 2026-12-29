import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/common_widgets/custom_toast.dart';
import 'package:milepay_flutter/helpers/offline_sync_service.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/rx_base.dart';
import 'package:rxdart/rxdart.dart';

import 'api.dart';

final class PutTransactionRx extends RxResponseInt {
  final api = PutTransactionApi.instance;

  String message = 'Something went wrong';

  PutTransactionRx({required super.empty, required super.dataFetcher});

  ValueStream get fillData => dataFetcher.stream;

  Future<bool> put({
    required int id,
    String? title,
    double? amount,
    String? paymentMethod,
    String? status,
    String? dueDate,
    String? paidDate,
  }) async {
    final payload = <String, dynamic>{
      'id': id,
      'title': ?title,
      'amount': ?amount,
      'payment_method': ?paymentMethod,
      'status': ?status,
      'due_date': ?dueDate,
      'paid_date': ?paidDate,
    };
    try {
      final resdata = await api.putTransaction(payload);
      return await handleSuccessWithReturn(resdata);
    } catch (error) {
      if (OfflineSyncService.isNetworkError(error)) {
        final queued = await OfflineSyncService.enqueueMutation(
          method: 'PUT',
          path: Endpoints.transactions(),
          entity: 'transactions',
          body: payload,
          targetId: id,
          label: 'Update transaction #$id',
        );
        return await handleSuccessWithReturn(queued);
      }
      return await handleErrorWithReturn(error);
    }
  }

  @override
  handleSuccessWithReturn(data) async {
    dataFetcher.sink.add(data);
    message = data['message']?.toString() ?? 'Transaction updated.';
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
