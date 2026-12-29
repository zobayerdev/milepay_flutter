import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milepay_flutter/helpers/format_helper.dart';
import 'package:milepay_flutter/helpers/offline_sync_service.dart';

void main() {
  group('12-hour time helpers', () {
    test('formats 24-hour times with and without seconds to 12-hour AM/PM', () {
      expect(formatDisplayTime('00:00:00'), '12:00 AM');
      expect(formatDisplayTime('00:15'), '12:15 AM');
      expect(formatDisplayTime('09:05:00'), '9:05 AM');
      expect(formatDisplayTime('10:00:00'), '10:00 AM');
      expect(formatDisplayTime('12:00:00'), '12:00 PM');
      expect(formatDisplayTime('12:30:00'), '12:30 PM');
      expect(formatDisplayTime('14:30:00'), '2:30 PM');
      expect(formatDisplayTime('23:59:00'), '11:59 PM');
    });

    test('handles already-formatted 12-hour strings and datetimes', () {
      expect(formatDisplayTime('2:30 pm'), '2:30 PM');
      expect(formatDisplayTime('10:05 AM'), '10:05 AM');
      expect(formatDisplayTime('2026-12-29 18:45:00'), '6:45 PM');
    });

    test('handles empty, null, and invalid inputs safely', () {
      expect(formatDisplayTime(null), '');
      expect(formatDisplayTime('   '), '');
      expect(formatDisplayTime('25:99:00'), '25:99:00');
      expect(parseTimeOfDay('25:00:00'), isNull);
    });

    test('parses TimeOfDay and formats API time as HH:mm:00', () {
      final tod = parseTimeOfDay('14:07:00');
      expect(tod, const TimeOfDay(hour: 14, minute: 7));
      expect(formatApiTime(tod!), '14:07:00');
      expect(parseTimeOfDay('12:15 AM'), const TimeOfDay(hour: 0, minute: 15));
      expect(parseTimeOfDay('12:15 PM'), const TimeOfDay(hour: 12, minute: 15));
    });
  });

  group('OfflineSyncService online state heuristics', () {
    test('does not flip offline synchronously on receiveTimeout', () {
      OfflineSyncService.markOnline();
      final err = DioException(
        requestOptions: RequestOptions(path: '/dashboard.php'),
        type: DioExceptionType.receiveTimeout,
      );
      OfflineSyncService.reportNetworkFailure(err);
      expect(OfflineSyncService.isOnline.value, isTrue);
    });

    test('does not flip offline on a single transient error right after success', () {
      OfflineSyncService.markOnline();
      final err = DioException(
        requestOptions: RequestOptions(path: '/meetings.php'),
        type: DioExceptionType.connectionError,
      );
      OfflineSyncService.reportNetworkFailure(err);
      expect(OfflineSyncService.isOnline.value, isTrue);
    });
  });
}
