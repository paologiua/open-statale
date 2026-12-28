import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:open_statale/diagnostics/diagnostics_interceptor.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/timetable.dart';

/// The public API of the StudentiUniMi network (studentiunimi.it): degree
/// courses and their courses, with Telegram groups and useful links.
class StudentiUnimiApi {
  StudentiUnimiApi({Dio? dio})
    : _dio =
          dio ??
          (Dio(
            BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
            ),
          )..interceptors.add(DiagnosticsInterceptor()));

  static const baseUrl = 'https://api.studentiunimi.it/api/';

  final Dio _dio;

  /// The courses of the degree course named [degree] of [type] ("B", "M",
  /// "C" or "" for any). Empty if the network doesn't have that degree.
  Future<List<StudentsCourse>> fetchCourses({
    required String degree,
    String type = '',
  }) async {
    if (degree.trim().isEmpty) return const [];
    final degrees = StudentiUnimiJsonParser.parseDegrees(
      await _getJson('search-degrees', {'q': degree.trim()}),
    );
    final pk = pickDegree(degrees, degree, type);
    if (pk == null) return const [];
    return StudentiUnimiJsonParser.parseCourses(
      await _getJson('courses', {'deg_id': '$pk'}),
    );
  }

  Future<Object?> _getJson(String path, Map<String, String> query) async {
    // Read as text: the content type isn't relied upon.
    final response = await _dio.get<String>(
      path,
      queryParameters: query,
      options: Options(responseType: ResponseType.plain),
    );
    return jsonDecode(response.data ?? 'null');
  }
}

/// The pk of the degree of [degrees] named [name] (compared with
/// [normalizeName]), of [type] when given. Null if none.
int? pickDegree(
  List<({int pk, String name, String type})> degrees,
  String name,
  String type,
) {
  final key = normalizeName(name);
  final named = [
    for (final d in degrees)
      if (normalizeName(d.name) == key) d,
  ];
  if (named.isEmpty) return null;
  for (final d in named) {
    if (type.isNotEmpty && d.type == type) return d.pk;
  }
  return type.isEmpty || named.length == 1 ? named.first.pk : null;
}

/// Turns the answers of the StudentiUniMi API into models.
class StudentiUnimiJsonParser {
  const StudentiUnimiJsonParser._();

  static List<({int pk, String name, String type})> parseDegrees(
    Object? json,
  ) => [
    if (json is List)
      for (final item in json)
        if (item is Map && item['pk'] is int)
          (
            pk: item['pk'] as int,
            name: '${item['name'] ?? ''}',
            type: '${item['type'] ?? ''}',
          ),
  ];

  static List<StudentsCourse> parseCourses(Object? json) {
    final courses = <StudentsCourse>[];
    if (json is! List) return courses;
    for (final item in json) {
      final course = item is Map ? item['course'] : null;
      if (course is! Map) continue;
      final name = _undoubled('${course['name'] ?? ''}'.trim());
      if (name.isEmpty) continue;
      final group = course['group'];
      final links = course['links'];
      courses.add(
        StudentsCourse(
          name: name,
          groupTitle: group is Map ? '${group['title'] ?? ''}' : '',
          telegramUrl: group is Map ? _telegram(group['invite_link']) : '',
          links: [
            if (links is List)
              for (final link in links)
                if (link is Map && _https(link['url']).isNotEmpty)
                  CourseLink(
                    label: '${link['name'] ?? ''}',
                    url: _https(link['url']),
                  ),
          ],
        ),
      );
    }
    return courses;
  }

  /// Some names are written twice in a row ("AbcAbc"): the first half.
  static String _undoubled(String name) {
    if (name.length.isOdd || name.length < 8) return name;
    final half = name.length ~/ 2;
    final first = name.substring(0, half);
    return first == name.substring(half) ? first : name;
  }

  /// [value] if it is a Telegram link, else "".
  static String _telegram(Object? value) {
    final url = _https(value);
    final host = Uri.tryParse(url)?.host ?? '';
    return host == 't.me' || host == 'telegram.me' ? url : '';
  }

  /// [value] if it is an http(s) link, else "".
  static String _https(Object? value) {
    if (value is! String) return '';
    final uri = Uri.tryParse(value.trim());
    return uri != null && (uri.scheme == 'https' || uri.scheme == 'http')
        ? value.trim()
        : '';
  }
}
