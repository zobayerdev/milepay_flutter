import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:milepay_flutter/common_widgets/custom_toast.dart';
import 'package:milepay_flutter/constants/app_constants.dart';
import 'package:milepay_flutter/features/auth/model/login_model.dart';
import 'package:milepay_flutter/helpers/di.dart';
import 'package:milepay_flutter/helpers/post_login.dart';
import 'package:milepay_flutter/networks/rx_base.dart';
import 'package:rxdart/rxdart.dart';

import 'api.dart';

final class PostLoginRx extends RxResponseInt {
  final api = PostLoginApi.instance;

  String message = 'Something went wrong';

  PostLoginRx({required super.empty, required super.dataFetcher});

  ValueStream get fillData => dataFetcher.stream;

  Future<bool> post({required String email, required String password}) async {
    try {
      final resdata = await api.postLogin({
        'email': email,
        'password': password,
      });
      return await handleSuccessWithReturn(resdata);
    } catch (error) {
      return await handleErrorWithReturn(error);
    }
  }

  @override
  handleSuccessWithReturn(data) async {
    final model = LoginModel.fromJson(data);
    if (!model.status || model.token == null || model.token!.isEmpty) {
      customToastMessage(
        'Error',
        model.message.isNotEmpty ? model.message : 'Invalid login credentials',
      );
      return false;
    }

    appData.write(kKeyAccessToken, model.token);
    appData.write(kKeyIsLoggedIn, true);
    if (model.user != null) {
      appData.write(kKeyUserID, model.user!.id);
      appData.write(kKeyUserName, model.user!.name);
      appData.write(kKeyUserEmail, model.user!.email);
      if (model.user!.role != null) {
        appData.write(kKeyUserRole, model.user!.role);
      }
    }

    await performPostLoginActions();
    dataFetcher.sink.add(data);
    return true;
  }

  @override
  handleErrorWithReturn(error) {
    String message = 'Something went wrong';
    log(error.toString());
    if (error is DioException) {
      final body = error.response?.data;
      if (body is Map && body['message'] != null) {
        message = body['message'].toString();
      }
      if (error.type == DioExceptionType.connectionError) {
        message = 'Check Your Network Connection';
      }
    }
    customToastMessage('Error', message);
    return false;
  }
}
