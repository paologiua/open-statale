import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:open_statale/diagnostics/diagnostics_interceptor.dart';
import 'package:flutter/foundation.dart';
import 'package:open_statale/data/timetable/timetable_json_parser.dart';
import 'package:open_statale/models/timetable.dart';

/// The public timetable portal of the university (orari.unimi.it,
/// EasyAcademy "PortaleStudenti"). No login needed.
class TimetableApi {
  TimetableApi({Dio? dio, DateTime Function()? now})
    : _dio =
          dio ??
          (Dio(
            BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
            ),
          )..interceptors.add(DiagnosticsInterceptor())),
      _now = now ?? DateTime.now;

  static const baseUrl = 'https://orari.unimi.it/PortaleStudenti/';

  final Dio _dio;
  final DateTime Function() _now;
  Future<int>? _year;

  /// The academic year in progress, by its first year: from August on the
  /// one starting this year. Falls back to the latest published before it.
  Future<int> currentYear() =>
      _year ??= _loadYear().catchError((Object e, StackTrace stack) {
        _year = null;
        // With its own stack: problem reports tell where it came from.
        Error.throwWithStackTrace(e, stack);
      });

  Future<int> _loadYear() async {
    final now = _now();
    final expected = now.month >= 8 ? now.year : now.year - 1;
    final response = await _dio.get<String>(
      'combo.php',
      queryParameters: {'sw': 'ec_', 'aa': '1'},
      options: Options(responseType: ResponseType.plain),
    );
    final years = TimetableJsonParser.parseYears(response.data ?? '');
    if (years.isEmpty || years.contains(expected)) return expected;
    return years.lastWhere((y) => y < expected, orElse: () => years.last);
  }

  /// Every teaching with a timetable in the current academic year. The list
  /// is a few MB: it is parsed off the main thread.
  Future<List<TimetableCourse>> fetchCourses() async {
    final year = await currentYear();
    final response = await _dio.get<String>(
      'combo.php',
      queryParameters: {'sw': 'ec_', 'aa': '$year', 'page': 'attivita'},
      options: Options(responseType: ResponseType.plain),
    );
    return compute(TimetableJsonParser.parseCourses, response.data ?? '');
  }

  /// Every lesson of the year of the courses with [courseIds], in one
  /// request.
  Future<List<Lesson>> fetchLessons(List<String> courseIds) async {
    if (courseIds.isEmpty) return const [];
    final year = await currentYear();
    final now = _now();
    String two(int n) => n.toString().padLeft(2, '0');
    final fields = <(String, String)>[
      ('view', 'easycourse'),
      ('form-type', 'attivita'),
      ('include', 'attivita'),
      ('anno', '$year'),
      for (final id in courseIds) ('attivita[]', id),
      ('visualizzazione_orario', 'cal'),
      ('periodo_didattico', ''),
      ('date', '${two(now.day)}-${two(now.month)}-${now.year}'),
      ('_lang', 'it'),
      ('all_events', '1'),
    ];
    final body = fields
        .map(
          (f) =>
              '${Uri.encodeQueryComponent(f.$1)}=${Uri.encodeQueryComponent(f.$2)}',
        )
        .join('&');
    // Read as text: the portal doesn't always label its JSON as such.
    final response = await _dio.post<String>(
      'grid_call.php',
      data: body,
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        responseType: ResponseType.plain,
      ),
    );
    final json = jsonDecode(response.data ?? '{}');
    return TimetableJsonParser.parseLessons(
      json is Map<String, Object?> ? json : const {},
    );
  }
}
