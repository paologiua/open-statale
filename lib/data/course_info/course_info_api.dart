import 'package:dio/dio.dart';
import 'package:open_statale/diagnostics/diagnostics_interceptor.dart';
import 'package:open_statale/data/course_info/course_info_html_parser.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/course_matching.dart';

/// The public teaching catalog and teaching pages of www.unimi.it. No
/// login needed.
class CourseInfoApi {
  CourseInfoApi({Dio? dio})
    : _dio =
          dio ??
          (Dio(
            BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
              // Pages that don't exist answer 404: no exception for them.
              validateStatus: (status) => status != null && status < 500,
            ),
          )..interceptors.add(DiagnosticsInterceptor()));

  static const baseUrl = 'https://www.unimi.it/';
  static const catalogPath = 'it/corsi/insegnamenti-dei-corsi-di-laurea';

  final Dio _dio;

  /// The academic years of the catalog, by their last year, most recent
  /// first.
  Future<List<int>> fetchYears() async =>
      CourseInfoHtmlParser.parseYears(await _get(catalogPath));

  /// The degree courses by code ("F94"), from the list of the exam
  /// calendar page.
  Future<Map<String, String>> fetchDegreeCourses() async {
    final degrees = CourseInfoHtmlParser.parseDegreeCourses(
      await _get('it/node/134'),
    );
    if (degrees.isEmpty) throw StateError('No degree courses found');
    return degrees;
  }

  /// The teachings of the academic year ending [endYear] whose name
  /// contains [query].
  Future<List<TeachingHit>> search(int endYear, String query) async {
    final html = await _get(
      '$catalogPath/insegnamenti-dei-corsi-di-laurea-${endYear - 1}-$endYear',
      query: {'nome_insegnamento': query},
    );
    return CourseInfoHtmlParser.parseSearch(html);
  }

  /// The teaching with the timetable portal [code] (e.g. "FBA-89") in the
  /// academic year ending [endYear], null if there is none.
  Future<CourseInfo?> fetchByCode(int endYear, String code) async {
    final slug = code.toLowerCase().replaceAll(RegExp(r'[^a-z0-9-]'), '');
    if (slug.isEmpty) return null;
    return _fetch('${baseUrl}it/ugov/of/af${endYear}0000$slug');
  }

  /// The teaching page at [url], a page of www.unimi.it. Throws
  /// [ArgumentError] for any other URL and [StateError] if it isn't found.
  Future<CourseInfo> fetchPage(String url) async =>
      await _fetch(url) ?? (throw StateError('Teaching page not found: $url'));

  /// The page of [teacher] ("LANZI ANDREA"), null if there is none under
  /// that name.
  Future<TeacherPage?> fetchTeacher(String teacher) async {
    for (final slug in teacherSlugs(teacher)) {
      final page = await _page('${baseUrl}it/ugov/person/$slug');
      if (page == null) continue;
      final found = CourseInfoHtmlParser.parseTeacher(page.html, url: page.url);
      if (shareTeacher([teacher], [found.name])) return found;
    }
    return null;
  }

  Future<CourseInfo?> _fetch(String url) async {
    final page = await _page(url);
    if (page == null) return null;
    final info = CourseInfoHtmlParser.parsePage(page.html, url: page.url);
    return _withSharedPrograms(info);
  }

  /// [info] with the program of each edition that only links to the
  /// teaching it shares the program with. Each linked page is read once.
  Future<CourseInfo> _withSharedPrograms(CourseInfo info) async {
    if (info.editions.every((e) => e.sharedProgramUrl.isEmpty)) return info;
    final shared = <String, List<CourseSection>>{};
    final editions = <CourseEdition>[];
    for (final edition in info.editions) {
      final url = edition.sharedProgramUrl;
      if (url.isEmpty) {
        editions.add(edition);
        continue;
      }
      final sections = shared[url] ??= await _sharedSections(url);
      final own = {for (final s in edition.sections) s.title};
      editions.add(
        edition.withSections([
          for (final s in sections)
            if (!own.contains(s.title)) s,
          ...edition.sections,
        ]),
      );
    }
    return info.withEditions(editions);
  }

  /// The program sections of the first edition of the page at [url] that
  /// has them, without its organization. Empty if it can't be read.
  Future<List<CourseSection>> _sharedSections(String url) async {
    try {
      final page = await _page(url);
      if (page == null) return const [];
      final info = CourseInfoHtmlParser.parsePage(page.html, url: page.url);
      for (final edition in info.editions) {
        final sections = [
          for (final s in edition.sections)
            if (s.title != 'Organizzazione didattica') s,
        ];
        if (sections.isNotEmpty) return sections;
      }
    } on DioException {
      // The page works without the shared program.
    }
    return const [];
  }

  /// The page at [url] and where it ended up after redirects, null for a
  /// missing page.
  Future<({String html, String url})?> _page(String url) async {
    final uri = Uri.tryParse(url);
    // Only public pages of the university site: never send requests
    // elsewhere.
    if (uri == null || uri.scheme != 'https' || uri.host != 'www.unimi.it') {
      throw ArgumentError.value(url, 'url', 'Not a www.unimi.it page');
    }
    final response = await _dio.getUri<String>(
      uri,
      options: Options(responseType: ResponseType.plain),
    );
    if (response.statusCode == 404) return null;
    if ((response.statusCode ?? 0) >= 400) {
      throw StateError('Teaching page returned ${response.statusCode}');
    }
    return (html: response.data ?? '', url: response.realUri.toString());
  }

  Future<String> _get(String path, {Map<String, String>? query}) async {
    final response = await _dio.get<String>(
      path,
      queryParameters: query,
      options: Options(responseType: ResponseType.plain),
    );
    if ((response.statusCode ?? 0) >= 400) {
      throw StateError('Teaching catalog returned ${response.statusCode}');
    }
    return response.data ?? '';
  }
}
