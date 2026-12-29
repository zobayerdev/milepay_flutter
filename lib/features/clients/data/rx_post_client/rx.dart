import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/common_widgets/custom_toast.dart';
import 'package:milepay_flutter/helpers/offline_sync_service.dart';
import 'package:milepay_flutter/networks/endpoints.dart';
import 'package:milepay_flutter/networks/rx_base.dart';
import 'package:rxdart/rxdart.dart';

import 'api.dart';

final class PostClientRx extends RxResponseInt {
  final api = PostClientApi.instance;

  String message = 'Something went wrong';

  PostClientRx({required super.empty, required super.dataFetcher});

  ValueStream get fillData => dataFetcher.stream;

  Future<bool> post({
    required String name,
    required String phone,
    String? company,
    String? email,
    String? address,
  }) async {
    final payload = <String, dynamic>{
      'name': name,
      'phone': phone,
      if (company != null && company.isNotEmpty) 'company': company,
      if (email != null && email.isNotEmpty) 'email': email,
      if (address != null && address.isNotEmpty) 'address': address,
    };
    try {
      final resdata = await api.postClient(payload);
      return await handleSuccessWithReturn(resdata);
    } catch (error) {
      if (OfflineSyncService.isNetworkError(error)) {
        final queued = await OfflineSyncService.enqueueMutation(
          method: 'POST',
          path: Endpoints.clients(),
          entity: 'clients',
          body: payload,
          label: 'Add client: $name',
        );
        return await handleSuccessWithReturn(queued);
      }
      return await handleErrorWithReturn(error);
    }
  }

  @override
  handleSuccessWithReturn(data) async {
    dataFetcher.sink.add(data);
    message = data['message']?.toString() ?? 'Client added successfully.';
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
