import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:milepay_flutter/common_widgets/custom_toast.dart';
import 'package:milepay_flutter/helpers/app_lang.dart';
import 'package:milepay_flutter/networks/api_acess.dart';
import 'package:milepay_flutter/networks/dio/dio.dart';

/// Offline-first Hive cache + FIFO background write-queue & auto-sync engine.
final class OfflineSyncService with WidgetsBindingObserver {
  OfflineSyncService._();
  static final OfflineSyncService instance = OfflineSyncService._();

  static const String cacheBoxName = 'milepay_cache_box';
  static const String queueBoxName = 'milepay_sync_queue_box';

  static const String keyDashboard = 'dashboard';
  static const String keyProjects = 'projects';
  static const String keyTransactions = 'transactions';
  static const String keyMeetings = 'meetings';
  static const String keyClients = 'clients';

  static String keyTasks(int projectId) => 'tasks_$projectId';
  static String keyProjectDetails(int projectId) => 'project_details_$projectId';
  static String keyClientDetails(int clientId) => 'client_details_$clientId';

  static final ValueNotifier<int> pendingCount = ValueNotifier<int>(0);
  static final ValueNotifier<bool> isOnline = ValueNotifier<bool>(true);
  static final ValueNotifier<bool> isSyncing = ValueNotifier<bool>(false);

  static Box<String>? _cacheBox;
  static Box<String>? _queueBox;
  static Timer? _syncTimer;
  static Timer? _resumeSyncTimer;
  static Future<bool>? _internetCheckInFlight;
  static DateTime? _lastOnlineAt;
  static int _consecutiveFailures = 0;
  static bool _initialized = false;
  static int _tempCounter = 0;

  static Future<void> init() async {
    if (_initialized) return;
    _cacheBox = Hive.isBoxOpen(cacheBoxName)
        ? Hive.box<String>(cacheBoxName)
        : await Hive.openBox<String>(cacheBoxName);
    _queueBox = Hive.isBoxOpen(queueBoxName)
        ? Hive.box<String>(queueBoxName)
        : await Hive.openBox<String>(queueBoxName);
    _initialized = true;
    _updatePendingCount();
    hydrateStreams();
    WidgetsBinding.instance.addObserver(instance);
    _startPeriodicSync();
  }

  static void dispose() {
    _syncTimer?.cancel();
    _syncTimer = null;
    _resumeSyncTimer?.cancel();
    _resumeSyncTimer = null;
    WidgetsBinding.instance.removeObserver(instance);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumeSyncTimer?.cancel();
    if (state == AppLifecycleState.resumed) {
      // Give the device WiFi radio a brief moment to wake up before probing.
      _resumeSyncTimer = Timer(const Duration(milliseconds: 900), () {
        checkAndSync();
      });
    }
  }

  static void _startPeriodicSync() {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(const Duration(seconds: 12), (_) {
      if (pendingCount.value > 0 || !isOnline.value) {
        checkAndSync();
      }
    });
  }

  static bool isNetworkError(dynamic error) {
    if (error is SocketException) return true;
    if (error is DioException) {
      return error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          (error.type == DioExceptionType.unknown &&
              error.error is SocketException);
    }
    return false;
  }

  static bool isTimeoutAfterConnect(dynamic error) {
    if (error is DioException) {
      return error.type == DioExceptionType.sendTimeout ||
          error.type == DioExceptionType.receiveTimeout;
    }
    return false;
  }

  static void markOnline() {
    _lastOnlineAt = DateTime.now();
    _consecutiveFailures = 0;
    if (!isOnline.value) {
      isOnline.value = true;
    }
  }

  /// Avoids flipping the whole app offline on a single transient WiFi/DNS blip
  /// or slow PHP server response (receive/send timeout).
  static void reportNetworkFailure(dynamic error) {
    if (isTimeoutAfterConnect(error)) {
      unawaited(hasInternet());
      return;
    }

    final recentlyOnline =
        _lastOnlineAt != null &&
        DateTime.now().difference(_lastOnlineAt!).inSeconds < 10;

    if (recentlyOnline) {
      unawaited(hasInternet());
      return;
    }

    _consecutiveFailures++;
    if (_consecutiveFailures >= 2) {
      isOnline.value = false;
    } else {
      unawaited(hasInternet());
    }
  }

  static Future<bool> hasInternet() {
    if (_internetCheckInFlight != null) return _internetCheckInFlight!;
    final future = _performInternetCheck().whenComplete(() {
      _internetCheckInFlight = null;
    });
    _internetCheckInFlight = future;
    return future;
  }

  static Future<bool> _performInternetCheck() async {
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        final result = await InternetAddress.lookup(
          'milepay.zobayer.dev',
        ).timeout(const Duration(seconds: 5));
        if (result.isNotEmpty && result.first.rawAddress.isNotEmpty) {
          markOnline();
          return true;
        }
      } catch (_) {
        if (attempt == 0) {
          await Future<void>.delayed(const Duration(milliseconds: 400));
        }
      }
    }
    isOnline.value = false;
    return false;
  }

  // ---------------------------------------------------------------------------
  // Cache Read / Write
  // ---------------------------------------------------------------------------

  static void saveCache(String key, dynamic data) {
    try {
      if (_cacheBox == null || data == null) return;
      _cacheBox!.put(key, jsonEncode(data));
    } catch (e) {
      log('OfflineSyncService.saveCache($key) error: $e');
    }
  }

  static Map<dynamic, dynamic>? readCache(String key) {
    try {
      final raw = _cacheBox?.get(key);
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map) return decoded;
    } catch (e) {
      log('OfflineSyncService.readCache($key) error: $e');
    }
    return null;
  }

  /// Synchronously populates all main Rx BehaviorSubjects from Hive cache
  /// so the UI renders instantly on app restart with zero blocking spinner.
  static void hydrateStreams() {
    final dash = readCache(keyDashboard);
    if (dash != null && dash.isNotEmpty) {
      getDashboardRxObj.dataFetcher.sink.add(dash);
    }
    final projects = readCache(keyProjects);
    if (projects != null && projects.isNotEmpty) {
      getProjectsRxObj.dataFetcher.sink.add(projects);
    }
    final txs = readCache(keyTransactions);
    if (txs != null && txs.isNotEmpty) {
      getTransactionsRxObj.dataFetcher.sink.add(txs);
    }
    final meetings = readCache(keyMeetings);
    if (meetings != null && meetings.isNotEmpty) {
      getMeetingsRxObj.dataFetcher.sink.add(meetings);
    }
    final clients = readCache(keyClients);
    if (clients != null && clients.isNotEmpty) {
      getClientsRxObj.dataFetcher.sink.add(clients);
    }
  }

  static Future<void> clearAll() async {
    try {
      await _cacheBox?.clear();
      await _queueBox?.clear();
      _updatePendingCount();
    } catch (e) {
      log('OfflineSyncService.clearAll error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // Pending Write Queue
  // ---------------------------------------------------------------------------

  static void _updatePendingCount() {
    pendingCount.value = _queueBox?.length ?? 0;
  }

  static int _nextTempId() {
    _tempCounter = (_tempCounter + 1) % 1000;
    final millis = DateTime.now().millisecondsSinceEpoch % 1000000;
    return -(millis * 1000 + _tempCounter);
  }

  static Future<Map<String, dynamic>> enqueueMutation({
    required String method,
    required String path,
    required String entity,
    Map<String, dynamic>? body,
    int? targetId,
    String? label,
  }) async {
    final upperMethod = method.toUpperCase();
    final queue = _queueBox;
    unawaited(hasInternet());

    // Optimize updates/deletes for records created offline (negative temp ID).
    if (targetId != null && targetId < 0 && queue != null) {
      for (final key in queue.keys.toList()) {
        final raw = queue.get(key);
        if (raw == null) continue;
        final item = jsonDecode(raw) as Map<String, dynamic>;
        if (item['entity'] == entity && item['tempId'] == targetId) {
          if (upperMethod == 'DELETE') {
            await queue.delete(key);
            _applyOptimisticDelete(entity, targetId);
            _updatePendingCount();
            return {
              'status': true,
              'offline': true,
              'message': tr(
                'Removed offline before sync.',
                'সিঙ্কের আগেই অফলাইন থেকে মুছে ফেলা হয়েছে।',
              ),
            };
          } else if (upperMethod == 'PUT' && body != null) {
            final prevBody = (item['body'] is Map)
                ? Map<String, dynamic>.from(item['body'] as Map)
                : <String, dynamic>{};
            prevBody.addAll(body);
            prevBody.remove('id');
            item['body'] = prevBody;
            await queue.put(key, jsonEncode(item));
            _applyOptimisticPut(entity, targetId, body);
            _updatePendingCount();
            return {
              'status': true,
              'offline': true,
              'message': tr(
                'Updated offline — will sync when online.',
                'অফলাইনে আপডেট হয়েছে — ইন্টারনেট পেলেই সিঙ্ক হবে।',
              ),
            };
          }
        }
      }
    }

    int? tempId;
    if (upperMethod == 'POST') {
      tempId = _nextTempId();
      if (body != null) {
        _applyOptimisticPost(entity, tempId, body);
      }
    } else if (upperMethod == 'PUT' && targetId != null && body != null) {
      _applyOptimisticPut(entity, targetId, body);
    } else if (upperMethod == 'DELETE' && targetId != null) {
      _applyOptimisticDelete(entity, targetId);
    }

    final entry = <String, dynamic>{
      'queueId': '${DateTime.now().microsecondsSinceEpoch}_$_tempCounter',
      'method': upperMethod,
      'path': path,
      'entity': entity,
      'body': body,
      'tempId': tempId,
      'targetId': targetId,
      'label': label ?? '$upperMethod $entity',
      'createdAt': DateTime.now().toIso8601String(),
    };

    await queue?.put(entry['queueId'], jsonEncode(entry));
    _updatePendingCount();

    return {
      'status': true,
      'offline': true,
      'id': tempId ?? targetId,
      'message': tr(
        'Saved offline — will sync automatically when online.',
        'অফলাইনে সংরক্ষণ করা হয়েছে — ইন্টারনেট পেলেই সিঙ্ক হবে।',
      ),
    };
  }

  // ---------------------------------------------------------------------------
  // Optimistic Local Cache Updates
  // ---------------------------------------------------------------------------

  static void _applyOptimisticPost(
    String entity,
    int tempId,
    Map<String, dynamic> body,
  ) {
    final record = <String, dynamic>{...body, 'id': tempId, '_offline': true};
    switch (entity) {
      case 'projects':
        record.putIfAbsent('status', () => 'running');
        record.putIfAbsent('paid_amount', () => 0);
        record.putIfAbsent('due_amount', () => body['total_value'] ?? 0);
        record.putIfAbsent('total_tasks', () => 0);
        record.putIfAbsent('done_tasks', () => 0);
        record.putIfAbsent('work_progress', () => 0);
        record.putIfAbsent('payment_progress', () => 0);
        _prependToListCache(keyProjects, record, getProjectsRxObj.dataFetcher);
        _recomputeDashboardFromCache();
        break;
      case 'transactions':
        _prependToListCache(
          keyTransactions,
          record,
          getTransactionsRxObj.dataFetcher,
        );
        _recomputeDashboardFromCache();
        break;
      case 'meetings':
        record.putIfAbsent('status', () => 'scheduled');
        _prependToListCache(keyMeetings, record, getMeetingsRxObj.dataFetcher);
        break;
      case 'clients':
        _prependToListCache(keyClients, record, getClientsRxObj.dataFetcher);
        break;
      case 'tasks':
        final projectId = body['project_id'];
        if (projectId is int) {
          record.putIfAbsent('is_done', () => 0);
          _prependToListCache(
            keyTasks(projectId),
            record,
            getTasksRxObj.dataFetcher,
          );
        }
        break;
    }
  }

  static void _applyOptimisticPut(
    String entity,
    int targetId,
    Map<String, dynamic> patch,
  ) {
    switch (entity) {
      case 'projects':
        _updateInListCache(
          keyProjects,
          targetId,
          patch,
          getProjectsRxObj.dataFetcher,
        );
        _updateSingleCache(
          keyProjectDetails(targetId),
          patch,
          getProjectDetailsRxObj.dataFetcher,
        );
        _recomputeDashboardFromCache();
        break;
      case 'transactions':
        _updateInListCache(
          keyTransactions,
          targetId,
          patch,
          getTransactionsRxObj.dataFetcher,
        );
        _recomputeDashboardFromCache();
        break;
      case 'meetings':
        _updateInListCache(
          keyMeetings,
          targetId,
          patch,
          getMeetingsRxObj.dataFetcher,
        );
        break;
      case 'clients':
        _updateInListCache(
          keyClients,
          targetId,
          patch,
          getClientsRxObj.dataFetcher,
        );
        _updateSingleCache(
          keyClientDetails(targetId),
          patch,
          getClientDetailsRxObj.dataFetcher,
        );
        break;
      case 'tasks':
        for (final key in _cacheBox?.keys ?? const []) {
          if (key is String && key.startsWith('tasks_')) {
            _updateInListCache(key, targetId, patch, getTasksRxObj.dataFetcher);
          }
        }
        break;
    }
  }

  static void _applyOptimisticDelete(String entity, int targetId) {
    switch (entity) {
      case 'projects':
        _removeFromListCache(
          keyProjects,
          targetId,
          getProjectsRxObj.dataFetcher,
        );
        _recomputeDashboardFromCache();
        break;
      case 'transactions':
        _removeFromListCache(
          keyTransactions,
          targetId,
          getTransactionsRxObj.dataFetcher,
        );
        _recomputeDashboardFromCache();
        break;
      case 'meetings':
        _removeFromListCache(
          keyMeetings,
          targetId,
          getMeetingsRxObj.dataFetcher,
        );
        break;
      case 'clients':
        _removeFromListCache(
          keyClients,
          targetId,
          getClientsRxObj.dataFetcher,
        );
        break;
      case 'tasks':
        for (final key in _cacheBox?.keys ?? const []) {
          if (key is String && key.startsWith('tasks_')) {
            _removeFromListCache(key, targetId, getTasksRxObj.dataFetcher);
          }
        }
        break;
    }
  }

  static void _prependToListCache(
    String key,
    Map<String, dynamic> record,
    dynamic subject,
  ) {
    final existing = readCache(key);
    final list = existing != null && existing['data'] is List
        ? List<dynamic>.from(existing['data'] as List)
        : <dynamic>[];
    list.insert(0, record);
    final updated = <String, dynamic>{'status': true, 'data': list};
    saveCache(key, updated);
    subject.sink.add(updated);
  }

  static void _updateInListCache(
    String key,
    int targetId,
    Map<String, dynamic> patch,
    dynamic subject,
  ) {
    final existing = readCache(key);
    if (existing == null || existing['data'] is! List) return;
    final list = List<dynamic>.from(existing['data'] as List);
    bool changed = false;
    for (var i = 0; i < list.length; i++) {
      final item = list[i];
      if (item is Map && '${item['id']}' == '$targetId') {
        list[i] = <String, dynamic>{...item, ...patch, '_offline': true};
        changed = true;
      }
    }
    if (changed) {
      final updated = <String, dynamic>{...existing, 'data': list};
      saveCache(key, updated);
      subject.sink.add(updated);
    }
  }

  static void _updateSingleCache(
    String key,
    Map<String, dynamic> patch,
    dynamic subject,
  ) {
    final existing = readCache(key);
    if (existing == null || existing['data'] is! Map) return;
    final merged = <String, dynamic>{
      ...(existing['data'] as Map),
      ...patch,
      '_offline': true,
    };
    final updated = <String, dynamic>{...existing, 'data': merged};
    saveCache(key, updated);
    subject.sink.add(updated);
  }

  static void _removeFromListCache(String key, int targetId, dynamic subject) {
    final existing = readCache(key);
    if (existing == null || existing['data'] is! List) return;
    final list = (existing['data'] as List)
        .where((item) => !(item is Map && '${item['id']}' == '$targetId'))
        .toList();
    final updated = <String, dynamic>{...existing, 'data': list};
    saveCache(key, updated);
    subject.sink.add(updated);
  }

  static void _recomputeDashboardFromCache() {
    final dash = readCache(keyDashboard);
    final txRaw = readCache(keyTransactions);
    final projRaw = readCache(keyProjects);
    if (dash == null && txRaw == null) return;

    double income = 0;
    double expense = 0;
    double due = 0;

    if (txRaw != null && txRaw['data'] is List) {
      for (final item in txRaw['data'] as List) {
        if (item is! Map) continue;
        final amount = double.tryParse('${item['amount'] ?? 0}') ?? 0;
        final type = '${item['type'] ?? ''}'.toLowerCase();
        final status = '${item['status'] ?? ''}'.toLowerCase();
        if (type == 'income') {
          if (status == 'paid') {
            income += amount;
          } else {
            due += amount;
          }
        } else {
          expense += amount;
        }
      }
    }

    int running = 0;
    int completed = 0;
    if (projRaw != null && projRaw['data'] is List) {
      for (final item in projRaw['data'] as List) {
        if (item is! Map) continue;
        final status = '${item['status'] ?? ''}'.toLowerCase();
        if (status == 'completed') {
          completed++;
        } else {
          running++;
        }
      }
    }

    final existingData = (dash != null && dash['data'] is Map)
        ? Map<String, dynamic>.from(dash['data'] as Map)
        : <String, dynamic>{};

    existingData['total_income'] = income;
    existingData['total_expense'] = expense;
    existingData['net_profit'] = income - expense;
    existingData['total_due'] = due;
    existingData['running_projects'] = running;
    existingData['completed_projects'] = completed;

    final updated = <String, dynamic>{'status': true, 'data': existingData};
    saveCache(keyDashboard, updated);
    getDashboardRxObj.dataFetcher.sink.add(updated);
  }

  // ---------------------------------------------------------------------------
  // Auto-Sync Drain
  // ---------------------------------------------------------------------------

  static Future<int> checkAndSync({bool showFeedback = false}) async {
    if (isSyncing.value) return 0;
    final online = await hasInternet();
    if (!online) {
      if (showFeedback && pendingCount.value > 0) {
        customToastMessage(
          tr('Offline', 'অফলাইন'),
          tr(
            'Still offline. ${pendingCount.value} changes waiting to sync.',
            'এখনো ইন্টারনেট নেই। ${pendingCount.value}টি পরিবর্তন সিঙ্কের অপেক্ষায় আছে।',
          ),
        );
      }
      return 0;
    }
    if (pendingCount.value == 0) return 0;
    return syncPendingQueue();
  }

  static Future<int> syncPendingQueue() async {
    if (isSyncing.value) return 0;
    final queue = _queueBox;
    if (queue == null || queue.isEmpty) return 0;

    isSyncing.value = true;
    int synced = 0;

    try {
      final keys = queue.keys.toList()
        ..sort((a, b) => a.toString().compareTo(b.toString()));

      for (final key in keys) {
        final raw = queue.get(key);
        if (raw == null) continue;
        final item = jsonDecode(raw) as Map<String, dynamic>;
        final method = '${item['method']}'.toUpperCase();
        final path = '${item['path']}';
        final body = item['body'];

        try {
          Response response;
          switch (method) {
            case 'POST':
              response = await postHttp(path, body);
              break;
            case 'PUT':
              response = await putHttp(path, body);
              break;
            case 'DELETE':
              response = await deleteHttp(path);
              break;
            default:
              await queue.delete(key);
              continue;
          }

          if (response.statusCode == 200 || response.statusCode == 201) {
            await queue.delete(key);
            synced++;
          } else {
            await queue.delete(key);
          }
        } catch (error) {
          if (isNetworkError(error)) {
            reportNetworkFailure(error);
            log('OfflineSyncService: Network lost during sync, pausing queue.');
            break;
          }
          // Non-network permanent failure (e.g., 400/404 validation error):
          // remove so it does not block subsequent offline entries forever.
          log('OfflineSyncService: Dropping failed queued op ($path): $error');
          await queue.delete(key);
        }
      }

      _updatePendingCount();

      if (synced > 0) {
        customToastMessage(
          tr('Synced', 'সিঙ্ক সম্পন্ন'),
          tr(
            '$synced offline changes synced successfully!',
            '$syncedটি অফলাইন ডাটা সফলভাবে সিঙ্ক হয়েছে!',
          ),
        );
        // Silently refresh server data so real server IDs replace temp IDs.
        unawaited(
          Future.wait([
            getDashboardRxObj.fetchDashboard(silent: true, force: true),
            getProjectsRxObj.fetchProjects(silent: true, force: true),
            getTransactionsRxObj.fetchTransactions(silent: true, force: true),
            getMeetingsRxObj.fetchMeetings(silent: true, force: true),
            getClientsRxObj.fetchClients(silent: true, force: true),
          ]),
        );
      }
    } finally {
      isSyncing.value = false;
    }
    return synced;
  }
}
