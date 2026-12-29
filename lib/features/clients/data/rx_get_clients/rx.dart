import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/common_widgets/custom_toast.dart';
import 'package:milepay_flutter/helpers/offline_sync_service.dart';
import 'package:milepay_flutter/networks/rx_base.dart';
import 'package:rxdart/rxdart.dart';

import 'api.dart';

final class GetClientsRx extends RxResponseInt {
  final api = GetClientsApi.instance;

  String message = 'Something went wrong';
  bool _silent = false;
  Future<bool>? _inFlight;
  DateTime? _lastFetchedAt;

  GetClientsRx({required super.empty, required super.dataFetcher});

  ValueStream get fillData => dataFetcher.stream;

  Future<bool> fetchClients({bool silent = false, bool force = false}) {
    if (!force && _lastFetchedAt != null) {
      final age = DateTime.now().difference(_lastFetchedAt!);
      final hasData =
          dataFetcher.valueOrNull is Map &&
          (dataFetcher.valueOrNull as Map).isNotEmpty;
      if (hasData && age.inSeconds < 15) {
        return Future.value(true);
      }
    }
    if (_inFlight != null) return _inFlight!;

    _silent = silent;
    final future = _execute();
    _inFlight = future.whenComplete(() => _inFlight = null);
    return _inFlight!;
  }

  Future<bool> _execute() async {
    try {
      final resdata = await api.getClients();
      return await handleSuccessWithReturn(resdata);
    } catch (error) {
      return await handleErrorWithReturn(error);
    }
  }

  @override
  handleSuccessWithReturn(data) async {
    if (data is Map && data['status'] == false) {
      message = data['message']?.toString() ?? 'Failed to load clients.';
      if (!_silent) {
        customToastMessage('Error', message);
      }
      return false;
    }
    _lastFetchedAt = DateTime.now();
    message = '';
    OfflineSyncService.markOnline();
    OfflineSyncService.saveCache(OfflineSyncService.keyClients, data);
    dataFetcher.sink.add(data);
    return true;
  }

  @override
  handleErrorWithReturn(error) {
    log(error.toString());
    if (OfflineSyncService.isNetworkError(error)) {
      OfflineSyncService.reportNetworkFailure(error);
      final cached = OfflineSyncService.readCache(
        OfflineSyncService.keyClients,
      );
      if (cached != null) {
        dataFetcher.sink.add(cached);
        return false;
      }
      message = 'Offline — no cached clients available.';
      return false;
    }
    String errMsg = 'Something went wrong';
    if (error is DioException) {
      final body = error.response?.data;
      if (body is Map && body['message'] != null) {
        errMsg = body['message'].toString();
      }
    } else {
      errMsg = error.toString();
    }
    message = errMsg;
    if (!_silent) {
      customToastMessage('Error', errMsg);
    }
    return false;
  }
}
