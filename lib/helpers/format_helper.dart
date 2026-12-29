import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:milepay_flutter/assets_helper/app_colors.dart';
import 'package:milepay_flutter/common_widgets/custom_toast.dart';
import 'package:milepay_flutter/constants/text_font_style.dart';
import 'package:url_launcher/url_launcher.dart';

int parseInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim()) ?? fallback;
  return fallback;
}

int? parseNullableInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return null;
    return int.tryParse(trimmed);
  }
  return null;
}

double parseDouble(dynamic value, {double fallback = 0.0}) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) {
    return double.tryParse(value.replaceAll(',', '').trim()) ?? fallback;
  }
  return fallback;
}

bool parseBool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value != 0;
  if (value is String) {
    final lower = value.trim().toLowerCase();
    return lower == '1' || lower == 'true' || lower == 'yes';
  }
  return false;
}

String parseString(dynamic value, {String fallback = ''}) {
  if (value == null) return fallback;
  return value.toString().trim();
}

String? parseNullableString(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

String formatCurrency(num amount) {
  final formatter = NumberFormat('#,##0.##', 'en_US');
  return '৳${formatter.format(amount)}';
}

String formatDisplayDate(String? rawDate) {
  if (rawDate == null || rawDate.trim().isEmpty) return '—';
  final parsed = DateTime.tryParse(rawDate.trim());
  if (parsed == null) return rawDate;
  return DateFormat('dd MMM yyyy').format(parsed);
}

String formatApiDate(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

String formatDisplayDateTime(String? rawDateTime) {
  if (rawDateTime == null || rawDateTime.trim().isEmpty) return '—';
  final parsed = DateTime.tryParse(rawDateTime.trim().replaceFirst(' ', 'T'));
  if (parsed == null) return rawDateTime;
  return DateFormat('dd MMM, h:mm a', 'en_US').format(parsed);
}

TimeOfDay? parseTimeOfDay(String? rawTime) {
  if (rawTime == null) return null;
  final trimmed = rawTime.trim();
  if (trimmed.isEmpty) return null;

  // Handle already-formatted 12-hour strings like "2:30 PM" or "10:00 am".
  final amPmMatch = RegExp(
    r'^(\d{1,2}):(\d{2})(?::\d{2})?\s*([aApP][mM])$',
  ).firstMatch(trimmed);
  if (amPmMatch != null) {
    final rawHour = int.tryParse(amPmMatch.group(1)!);
    final minute = int.tryParse(amPmMatch.group(2)!);
    final period = amPmMatch.group(3)!.toUpperCase();
    if (rawHour != null &&
        minute != null &&
        rawHour >= 1 &&
        rawHour <= 12 &&
        minute >= 0 &&
        minute < 60) {
      var hour = rawHour % 12;
      if (period == 'PM') hour += 12;
      return TimeOfDay(hour: hour, minute: minute);
    }
  }

  // Handle 24-hour time strings like "14:30:00" or "09:05".
  final h24Match = RegExp(
    r'^(\d{1,2}):(\d{2})(?::\d{2})?$',
  ).firstMatch(trimmed);
  if (h24Match != null) {
    final hour = int.tryParse(h24Match.group(1)!);
    final minute = int.tryParse(h24Match.group(2)!);
    if (hour != null &&
        minute != null &&
        hour >= 0 &&
        hour < 24 &&
        minute >= 0 &&
        minute < 60) {
      return TimeOfDay(hour: hour, minute: minute);
    }
  }

  // Handle full date-time strings like "2026-12-29 14:30:00".
  final parsedDateTime = DateTime.tryParse(trimmed.replaceFirst(' ', 'T'));
  if (parsedDateTime != null) {
    return TimeOfDay(hour: parsedDateTime.hour, minute: parsedDateTime.minute);
  }

  return null;
}

String formatDisplayTime(String? rawTime) {
  if (rawTime == null) return '';
  final trimmed = rawTime.trim();
  if (trimmed.isEmpty) return '';
  final tod = parseTimeOfDay(trimmed);
  if (tod == null) return trimmed;
  final dt = DateTime(2026, 1, 1, tod.hour, tod.minute);
  return DateFormat('h:mm a', 'en_US').format(dt);
}

String formatApiTime(TimeOfDay time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute:00';
}

Future<void> openExternalUrl(String? rawUrl) async {
  if (rawUrl == null || rawUrl.trim().isEmpty) {
    customToastMessage('Error', 'No valid link available.');
    return;
  }
  final uri = Uri.tryParse(rawUrl.trim());
  if (uri == null) {
    customToastMessage('Error', 'Invalid link format.');
    return;
  }
  final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
  if (!launched) {
    customToastMessage('Error', 'Could not open link.');
  }
}

Future<void> openWhatsApp({String? whatsappUrl, String? phone}) async {
  if (whatsappUrl != null && whatsappUrl.trim().isNotEmpty) {
    await openExternalUrl(whatsappUrl);
    return;
  }
  if (phone == null || phone.trim().isEmpty) {
    customToastMessage('Error', 'Phone number not available.');
    return;
  }
  var digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.startsWith('01')) {
    digits = '88$digits';
  }
  await openExternalUrl('https://wa.me/$digits');
}

Future<DateTime?> pickAppDate(
  BuildContext context, {
  DateTime? initialDate,
}) async {
  final now = DateTime.now();
  return showDatePicker(
    context: context,
    initialDate: initialDate ?? now,
    firstDate: DateTime(2020),
    lastDate: DateTime(2035),
    builder: (ctx, child) {
      return Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.c10B981,
            onPrimary: AppColors.cFFFFFF,
            surface: AppColors.cFFFFFF,
            onSurface: AppColors.c141A37,
          ),
        ),
        child: child ?? const SizedBox.shrink(),
      );
    },
  );
}

Future<bool> showConfirmDeleteDialog(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.cFFFFFF,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18.r)),
      title: Text(title, style: TextFontStyle.textStyle18c141A37Urbanist600),
      content: Text(
        message,
        style: TextFontStyle.textStyle14c667085Urbanist400,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(
            'Cancel',
            style: TextFontStyle.textStyle14c667085Urbanist400,
          ),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.cDC2626,
            foregroundColor: AppColors.cFFFFFF,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(
            'Delete',
            style: TextFontStyle.textStyle14cFFFFFFUrbanist600,
          ),
        ),
      ],
    ),
  );
  return result ?? false;
}

String extractApiErrorMessage(dynamic error) {
  final text = error?.toString() ?? 'Something went wrong';
  if (text.isEmpty) return 'Something went wrong';
  return text;
}

/// Safely normalizes API responses (handles String JSON with leading
/// whitespace/BOM from PHP servers, Lists, and Maps).
Map<dynamic, dynamic> normalizeJsonMap(dynamic raw) {
  dynamic decoded = raw;
  if (decoded is String) {
    var cleaned = decoded.replaceFirst('\uFEFF', '').trim();
    if (cleaned.isEmpty) return <dynamic, dynamic>{};
    try {
      decoded = jsonDecode(cleaned);
    } catch (_) {
      final objStart = cleaned.indexOf('{');
      final arrStart = cleaned.indexOf('[');
      int start = -1;
      int end = -1;
      if (objStart != -1 && (arrStart == -1 || objStart < arrStart)) {
        start = objStart;
        end = cleaned.lastIndexOf('}');
      } else if (arrStart != -1) {
        start = arrStart;
        end = cleaned.lastIndexOf(']');
      }
      if (start != -1 && end > start) {
        decoded = jsonDecode(cleaned.substring(start, end + 1));
      } else {
        rethrow;
      }
    }
  } else {
    decoded = jsonDecode(jsonEncode(decoded));
  }

  if (decoded is Map) return decoded;
  if (decoded is List) return <dynamic, dynamic>{'status': true, 'data': decoded};
  return <dynamic, dynamic>{};
}
