import 'dart:io';
import 'dart:typed_data';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_statale/data/course_info/course_info_api.dart';
import 'package:open_statale/data/library/library_api.dart';
import 'package:open_statale/data/scraping/unimi_html_parser.dart';
import 'package:open_statale/data/studenti_unimi/studenti_unimi_api.dart';
import 'package:open_statale/data/timetable/timetable_api.dart';
import 'package:open_statale/data/scraping/unimi_http_client.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/diagnostics/diagnostics_log.dart';
import 'package:open_statale/diagnostics/html_skeleton.dart';
import 'package:open_statale/models/confirmed_registration.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:open_statale/models/exam_result.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/library.dart';
import 'package:open_statale/models/notice.dart';
import 'package:open_statale/models/student_data.dart';
import 'package:open_statale/models/timetable.dart';
import 'package:open_statale/models/uni_event.dart';
import 'package:open_statale/models/unimi_web_page.dart';

/// [UnimiDataSource] that logs in through the CAS form and scrapes the
/// unimia portal home page and "Carriera" tab.
class ScrapingUnimiDataSource implements UnimiDataSource {
  /// [dio] can be given to stub the network in tests, and
  /// [libraryQrStore] to keep the QR codes of library bookings elsewhere
  /// (returning null keeps them in memory only). The pages that don't read
  /// as expected are noted in [diagnostics].
  ScrapingUnimiDataSource({
    Future<CookieJar> Function()? cookieJarFactory,
    this._dio,
    Future<Directory?> Function()? libraryQrStore,
    DiagnosticsLog? diagnostics,
  }) : _cookieJarFactory = cookieJarFactory ?? _persistentCookieJar,
       _libraryQrStore = libraryQrStore ?? _persistentQrStore,
       _diagnostics = diagnostics ?? DiagnosticsLog.shared;

  final DiagnosticsLog _diagnostics;

  final Future<Directory?> Function() _libraryQrStore;

  static const casLoginUrl = 'https://cas.unimi.it/login';
  static const casLogoutUrl = 'https://cas.unimi.it/logout';
  static const serviceUrl = 'https://unimia.unimi.it/portal/server.pt';
  static const homeUrl =
      'https://unimia.unimi.it/portal/server.pt/community/unimia/207';

  /// Notices for enrolled students ("Studenti iscritti" profile).
  static const noticesUrl =
      'https://www.unimi.it/it/archivio-avvisi?field_rel_profilo_target_id=11';
  static const careerUrl =
      'https://unimia.unimi.it/portal/server.pt/community/unimia/207/carriera/8997';

  /// "Esami in piano di studio" of the exam registration service, reached
  /// through the single sign-on of the CAS login.
  static const planExamsUrl =
      'https://studente.unimi.it/foIscrizioneEsami/esamiPack/EsamiNonSostenutiInPianoPage';

  /// "Esami del tuo corso di studio" of the same service, paginated.
  static const degreeExamsUrl =
      'https://studente.unimi.it/foIscrizioneEsami/esamiPack/EsamiNonSostenutiDelCorsoPage';

  /// "Iscrizioni confermate agli esami" of the same service.
  static const confirmedRegistrationsUrl =
      'https://studente.unimi.it/foIscrizioneEsami/esamiPack/EsamiIscrizioniConfermatePage';

  /// The exam results service ("Verbalizzazione Esami"), reached through the
  /// same single sign-on.
  static const examResultsUrl = 'https://studente.unimi.it/foVerbalizzazione/';

  final Future<CookieJar> Function() _cookieJarFactory;
  final Dio? _dio;
  Future<UnimiHttpClient>? _client;

  /// The library booking portal, logged in with the same CAS cookies.
  late final _library = LibraryApi(() => _http, qrStore: _libraryQrStore);

  /// The public timetable portal: no login, its own connection.
  late final _timetable = TimetableApi();

  /// The public teaching pages of www.unimi.it: no login.
  late final _courseInfo = CourseInfoApi();

  /// The public API of the StudentiUniMi network.
  late final _studentiUnimi = StudentiUnimiApi();

  static Future<Directory?> _persistentQrStore() async {
    final dir = await getApplicationSupportDirectory();
    return Directory('${dir.path}/library_qr');
  }

  /// Home page fetched by the last login/restore, reused by the first
  /// [fetchStudentData] to avoid downloading it twice.
  String? _cachedHomeHtml;

  /// The last list of the exams of the plan, for when a new one would take
  /// too long.
  String? _planListHtml;

  /// Cookies survive app restarts, so the session can be restored.
  /// Credentials are never stored here: with "Resta connesso" they are
  /// kept by the CredentialStore, in the keychain.
  static Future<CookieJar> _persistentCookieJar() async {
    final dir = await getApplicationSupportDirectory();
    return PersistCookieJar(storage: FileStorage('${dir.path}/cookies/'));
  }

  Future<UnimiHttpClient> get _http => _client ??= _cookieJarFactory().then(
    (jar) => UnimiHttpClient(cookieJar: jar, dio: _dio),
  );

  static bool _isCasLogin(Uri uri) => uri.toString().startsWith(casLoginUrl);

  /// Notes that a page, [html] if given, didn't read as expected in
  /// [where], with how it is built but not what it says. Returns [error],
  /// to throw.
  Object _unexpected(
    String where,
    String? html,
    Object error, [
    StackTrace? stack,
  ]) {
    _diagnostics.record(
      DiagnosticKind.parse,
      where: where,
      error: error,
      stack: stack ?? StackTrace.current,
      skeleton: html == null ? null : htmlSkeleton(html),
    );
    return error;
  }

  /// [parse] of [html], noting the page if it fails.
  T _parse<T>(String where, String html, T Function(String html) parse) {
    try {
      return parse(html);
    } catch (e, stack) {
      _unexpected(where, html, e, stack);
      rethrow;
    }
  }

  /// Failures of a request: the request is already in the log.
  static bool _isNetwork(Object error) =>
      error is DioException || error is SessionExpiredException;

  static bool _isPortal(Uri uri) => uri.host == Uri.parse(homeUrl).host;

  @override
  Future<bool> restoreSession() async {
    final http = await _http;
    final response = await http.get(homeUrl);
    if (_isCasLogin(response.realUri)) return false;
    _checkPage(response);
    _cachedHomeHtml = response.data;
    return true;
  }

  @override
  Future<void> login(
    String username,
    String password, {
    bool renewing = false,
  }) async {
    final http = await _http;
    _cachedHomeHtml = null;
    if (!renewing) {
      // Fails without network, before a session that may still be valid is
      // deleted.
      await http.getRedirect(casLoginUrl);
      _planListHtml = null;
      // The sessions of the services outlive the CAS one: whoever logs in
      // now must not find those of the student before.
      _library.forgetUser();
      await http.clearCookies();
    }

    final loginPage = await http.get(
      casLoginUrl,
      queryParameters: {'service': serviceUrl},
    );
    _checkPage(loginPage);
    if (!_isCasLogin(loginPage.realUri)) {
      // Sent back to the portal: another request has just renewed the
      // session. Anywhere else, or in a login by hand, nobody is logged in.
      if (renewing && _isPortal(loginPage.realUri)) return;
      throw StateError('CAS sent to ${loginPage.realUri.host}');
    }
    final fields = UnimiHtmlParser.parseLoginFormFields(loginPage.data ?? '');
    // Under maintenance, for example: nowhere to send the password.
    if (fields.isEmpty) {
      throw _unexpected(
        'login',
        loginPage.data,
        StateError('No form in the CAS page'),
      );
    }
    fields
      ..['username'] = username
      ..['password'] = password;

    final response = await http.postForm(
      casLoginUrl,
      fields,
      headers: {
        'Origin': 'https://cas.unimi.it',
        'Referer': loginPage.realUri.toString(),
      },
    );

    if (_isCasLogin(response.realUri)) {
      throw UnimiHtmlParser.parseLoginError(response.data ?? '') ??
          const UnexpectedLoginException();
    }
    if (response.realUri.toString() == homeUrl) {
      _cachedHomeHtml = response.data;
    }
  }

  @override
  Future<StudentData> fetchStudentData() async {
    final cachedHome = _cachedHomeHtml;
    _cachedHomeHtml = null;

    // Pages are downloaded in parallel. Future.wait rethrows the first
    // error as is (record `.wait` would wrap it), so a
    // SessionExpiredException reaches the caller unchanged.
    final home = cachedHome != null
        ? Future.value(cachedHome)
        : _getPage(homeUrl);
    final [
      homeHtml,
      careerHtml,
      bookingsHtml,
      noticesHtml,
      planExamsHtml,
    ] = await Future.wait<String?>([
      home,
      _getPage(careerUrl),
      home.then(_getBookings),
      _getNotices(),
      _getPlanExamList(),
    ]);
    final data = _parse(
      'parseStudentData',
      homeHtml!,
      (html) => UnimiHtmlParser.parseStudentData(
        html,
        careerHtml: careerHtml,
        bookingsHtml: bookingsHtml,
        noticesHtml: noticesHtml,
        planExamsHtml: planExamsHtml,
      ),
    );
    // Every student has a name: without it the page has changed, and the
    // rest of what was read is likely missing too.
    if (data.profile.name.isEmpty) {
      _unexpected(
        'parseStudentData',
        homeHtml,
        StateError('Home page without the student\'s name'),
      );
    } else if (data.problem case final problem?) {
      _unexpected('parseStudentData', homeHtml, problem, StackTrace.current);
    }
    return data;
  }

  /// The list of the exams of the plan still to take, only for the whole
  /// names of the courses. The last one read if the service can't be reached,
  /// asks to log in again or is slow, also because of the reads before this
  /// one; null if there is none: the home page works without it.
  Future<String?> _getPlanExamList() async {
    var waiting = true;
    try {
      return await _inTurn(
        // Nobody waits any more: don't hold up the next reads.
        () async => waiting ? (await _getPlanList()).html : null,
      ).timeout(const Duration(seconds: 8));
    } catch (_) {
      return _planListHtml;
    } finally {
      waiting = false;
    }
  }

  /// The notices for enrolled students on www.unimi.it, or null if the site
  /// can't be reached: the portal home page still has the first ones.
  Future<String?> _getNotices() async {
    try {
      final response = await (await _http).get(noticesUrl);
      final ok = (response.statusCode ?? 0) < 400;
      return ok ? response.data : null;
    } catch (_) {
      return null;
    }
  }

  /// The detailed exam registrations (dates, places), linked from [homeHtml].
  /// Null if unavailable: the home page still lists the exam names.
  Future<String?> _getBookings(String homeHtml) async {
    final url = UnimiHtmlParser.bookingsUrl(homeHtml);
    if (url == null) return null;
    try {
      return await _getPage(url);
    } on SessionExpiredException {
      rethrow;
    } catch (_) {
      return null;
    }
  }

  Future<String> _getPage(String url) async {
    final response = await (await _http).get(url);
    if (_isCasLogin(response.realUri)) throw const SessionExpiredException();
    _checkPage(response);
    return response.data ?? '';
  }

  /// An error page would read as a student without exams or fees.
  static void _checkPage(Response<String> response) {
    if ((response.statusCode ?? 0) >= 400) {
      throw StateError('Page returned ${response.statusCode}');
    }
  }

  @override
  Future<NoticeDetail> fetchNotice(String url) async {
    final uri = Uri.tryParse(url);
    // Only public notice pages: never send requests elsewhere.
    if (uri == null || uri.scheme != 'https' || uri.host != 'www.unimi.it') {
      throw ArgumentError.value(url, 'url', 'Not a www.unimi.it page');
    }
    final response = await (await _http).get(uri.toString());
    if ((response.statusCode ?? 0) >= 400) {
      throw StateError('Notice page returned ${response.statusCode}');
    }
    return UnimiHtmlParser.parseNoticeDetail(response.data ?? '');
  }

  @override
  Future<List<PlanExam>> fetchPlanExams() => _inTurn(() async {
    final list = await _getPlanList();
    final exams = <PlanExam>[];
    // One page at a time: the site serves the pages of a session in order.
    for (final (exam, link) in UnimiHtmlParser.parsePlanExams(list.html)) {
      final page = await _getExamPage(list.uri.resolve(link));
      final (:sessions, :detailLinks) = UnimiHtmlParser.parseExamSessions(
        page.html,
      );
      // When registration opens and closes: one small request while the page
      // is open, for the only session shown.
      final shown = exam.withSessions(sessions).sessionToTake();
      exams.add(
        exam.withSessions([
          for (final (i, session) in sessions.indexed)
            identical(session, shown)
                ? await _withDetail(session, page.uri, detailLinks[i])
                : session,
        ]),
      );
    }
    return exams;
  });

  @override
  Future<({List<PlanExam> plan, List<PlanExam> others})> fetchDegreeExams() =>
      _inTurn(() async {
        final list = await _getPlanList();
        final plan = [
          for (final (exam, _) in UnimiHtmlParser.parsePlanExams(list.html))
            exam,
        ];
        final inPlan = {for (final exam in plan) exam.code};
        final others = [
          for (final (exam, _) in await _degreeExamRows())
            if (!inPlan.contains(exam.code)) exam,
        ];
        int byName(PlanExam a, PlanExam b) => a.name.compareTo(b.name);
        return (plan: plan..sort(byName), others: others..sort(byName));
      });

  /// The last read of the exam registration service, done or not.
  Future<void> _lastExamRead = Future.value();

  /// Runs [read] once the reads of the exam registration service asked for
  /// before are over. Each opens a list and then follows its links, and the
  /// site only keeps the links of the page last opened: two reads at once
  /// would break each other's. Not to be nested.
  Future<T> _inTurn<T>(Future<T> Function() read) {
    final result = _lastExamRead.then((_) => read());
    _lastExamRead = result.then((_) {}, onError: (_) {});
    return result;
  }

  /// The rows of every page of "Esami del tuo corso di studio", with their
  /// links resolved. Stops at the row of [untilCode], whose link is then
  /// still valid: the site only keeps the links of the page last opened.
  Future<List<(PlanExam, Uri)>> _degreeExamRows({String? untilCode}) async {
    var page = await _getExamPage(Uri.parse(degreeExamsUrl));
    final rows = <(PlanExam, Uri)>[];
    final seen = <String>{};
    for (var pages = 0; pages < 20; pages++) {
      var added = false;
      for (final (exam, link) in UnimiHtmlParser.parsePlanExams(page.html)) {
        if (!seen.add(exam.code)) continue;
        added = true;
        rows.add((exam, page.uri.resolve(link)));
        if (exam.code == untilCode) return rows;
      }
      final next = UnimiHtmlParser.nextPageLink(page.html);
      // A page with nothing new means the pager went round.
      if (next == null || !added) break;
      page = await _getExamPage(page.uri.resolve(next));
    }
    return rows;
  }

  @override
  Future<List<ExamSession>> fetchExamSessions(String examCode) =>
      _inTurn(() async {
        final list = await _getPlanList();
        final planLink = UnimiHtmlParser.parsePlanExams(list.html)
            .where((row) => row.$1.code == examCode)
            .firstOrNull
            ?.$2;
        final Uri link;
        if (planLink != null) {
          link = list.uri.resolve(planLink);
        } else {
          // Not in the plan: look for it among the exams of the degree course.
          final rows = await _degreeExamRows(untilCode: examCode);
          final last = rows.lastOrNull;
          if (last == null || last.$1.code != examCode) return const [];
          link = last.$2;
        }

        return _sessionsAt(link);
      });

  @override
  Future<PlanExam?> fetchPlanExam({
    required String code,
    required String name,
  }) => _inTurn(() async {
    final list = await _getPlanList();
    final rows = UnimiHtmlParser.parsePlanExams(list.html);
    final wanted = normalizeCode(code);
    final key = nameKey(name);
    final row =
        (wanted.isEmpty
            ? null
            : rows
                  .where((r) => normalizeCode(r.$1.code) == wanted)
                  .firstOrNull) ??
        rows.where((r) => nameKey(r.$1.name) == key).firstOrNull;
    if (row == null) return null;
    final (exam, link) = row;
    return exam.withSessions(await _sessionsAt(list.uri.resolve(link)));
  });

  /// The sessions listed by the page of an exam, with their details.
  Future<List<ExamSession>> _sessionsAt(Uri link) async {
    final page = await _getExamPage(link);
    final (:sessions, :detailLinks) = UnimiHtmlParser.parseExamSessions(
      page.html,
    );
    return [
      for (final (i, session) in sessions.indexed)
        await _withDetail(session, page.uri, detailLinks[i]),
    ];
  }

  @override
  Future<List<ConfirmedRegistration>> fetchConfirmedRegistrations() =>
      _inTurn(() async {
        final list = await _getExamPage(Uri.parse(confirmedRegistrationsUrl));
        final registrations = <ConfirmedRegistration>[];
        // One page at a time, like the exam sessions.
        for (final (registration, link)
            in UnimiHtmlParser.parseConfirmedRegistrations(list.html)) {
          try {
            final summary = await _getExamPage(list.uri.resolve(link));
            registrations.add(
              UnimiHtmlParser.parseRegistrationSummary(
                summary.html,
                registration,
              ),
            );
          } on SessionExpiredException {
            rethrow;
          } catch (e, stack) {
            if (!_isNetwork(e)) {
              _unexpected('parseRegistrationSummary', null, e, stack);
            }
            // The list already has course and date.
            registrations.add(registration);
          }
        }
        return registrations;
      });

  @override
  Future<Uint8List> fetchRegistrationReceipt(String examCode, String date) =>
      _inTurn(() async {
        final list = await _getExamPage(Uri.parse(confirmedRegistrationsUrl));
        final link = UnimiHtmlParser.parseConfirmedRegistrations(list.html)
            .where((row) => row.$1.code == examCode && row.$1.date == date)
            .firstOrNull
            ?.$2;
        if (link == null) throw StateError('Registration not found');

        final summary = await _getExamPage(list.uri.resolve(link));
        final receipt = UnimiHtmlParser.receiptLink(summary.html);
        if (receipt == null) throw StateError('Receipt not found');
        final uri = summary.uri.resolve(receipt);
        _checkReadOnly(uri);

        final response = await (await _http).getBytes(uri.toString());
        if (_isCasLogin(response.realUri)) {
          throw const SessionExpiredException();
        }
        final bytes = Uint8List.fromList(response.data ?? const []);
        // "%PDF": anything else is an error page.
        final isPdf =
            bytes.length > 4 &&
            bytes[0] == 0x25 &&
            bytes[1] == 0x50 &&
            bytes[2] == 0x44 &&
            bytes[3] == 0x46;
        if (!isPdf) throw StateError('The receipt is not a PDF');
        return bytes;
      });

  /// [session] with its "Ulteriori informazioni" box, loaded like the site's
  /// own script does. Without details if they can't be loaded.
  Future<ExamSession> _withDetail(
    ExamSession session,
    Uri pageUri,
    String? link,
  ) async {
    if (link == null) return session.withDetail();
    final uri = pageUri.resolve(link);
    _checkReadOnly(uri);
    try {
      final response = await (await _http).get(
        uri.toString(),
        headers: {
          'Wicket-Ajax': 'true',
          'Wicket-Ajax-BaseURL': pageUri.toString().replaceFirst(
            'https://studente.unimi.it/foIscrizioneEsami/',
            '',
          ),
          'X-Requested-With': 'XMLHttpRequest',
          'Accept': 'text/xml, application/xml, */*; q=0.01',
        },
      );
      return UnimiHtmlParser.parseExamSessionDetail(
        response.data ?? '',
        session,
      );
    } catch (e, stack) {
      if (!_isNetwork(e)) _unexpected('parseExamSessionDetail', null, e, stack);
      return session;
    }
  }

  Future<({Uri uri, String html})> _getPlanList() async {
    final page = await _getExamPage(Uri.parse(planExamsUrl));
    _planListHtml = page.html;
    return page;
  }

  Future<({Uri uri, String html})> _getExamPage(Uri uri) async {
    _checkReadOnly(uri);
    final response = await (await _http).get(uri.toString());
    if (_isCasLogin(response.realUri)) throw const SessionExpiredException();
    if ((response.statusCode ?? 0) >= 400) {
      throw StateError('Exam page returned ${response.statusCode}');
    }
    return (uri: response.realUri, html: response.data ?? '');
  }

  /// The app only reads the exam registration service: any request outside
  /// it, or whose action could register for a session, confirm or cancel
  /// something, or submit a form, is refused.
  static void _checkReadOnly(Uri uri) {
    // Wicket names the action in the query: "...-appelli-0-selezionaAppello".
    final action = uri.query.toLowerCase();
    final allowed =
        uri.scheme == 'https' &&
        uri.host == 'studente.unimi.it' &&
        uri.path.startsWith('/foIscrizioneEsami/') &&
        !action.contains('selezionaappello') &&
        !action.contains('iformsubmitlistener') &&
        !action.contains('conferma') &&
        !action.contains('cancel');
    if (!allowed) {
      throw ArgumentError.value('$uri', 'url', 'Not a read-only exam page');
    }
  }

  @override
  Future<ExamResults> fetchExamResults() async {
    // The pages are reached from the service's home, like a browser does.
    final home = await _getResultsPage(Uri.parse(examResultsUrl));
    final links = UnimiHtmlParser.examResultsLinks(home.html);
    final exams = links.exams;
    if (exams == null) {
      throw _unexpected(
        'examResultsLinks',
        home.html,
        StateError('Exam results page not found'),
      );
    }
    final examsPage = await _getResultsPage(home.uri.resolve(exams));
    final intermediatePage = switch (links.intermediate) {
      final link? => await _getResultsPage(home.uri.resolve(link)),
      null => null,
    };
    return (
      exams: _parse(
        'parseExamResults',
        examsPage.html,
        UnimiHtmlParser.parseExamResults,
      ),
      intermediate: intermediatePage == null
          ? const <ExamResult>[]
          : _parse(
              'parseExamResults',
              intermediatePage.html,
              UnimiHtmlParser.parseExamResults,
            ),
    );
  }

  @override
  Future<List<UniEvent>> fetchEvents() async {
    // Only the list: its buttons register, so no link is ever followed.
    final response = await (await _http).get(UnimiWebPage.events.url);
    if (_isCasLogin(response.realUri)) throw const SessionExpiredException();
    if ((response.statusCode ?? 0) >= 400) {
      throw StateError('Events page returned ${response.statusCode}');
    }
    return _parse(
      'parseEvents',
      response.data ?? '',
      UnimiHtmlParser.parseEvents,
    );
  }

  Future<({Uri uri, String html})> _getResultsPage(Uri uri) async {
    _checkResultsReadOnly(uri);
    final response = await (await _http).get(uri.toString());
    if (_isCasLogin(response.realUri)) throw const SessionExpiredException();
    if ((response.statusCode ?? 0) >= 400) {
      throw StateError('Exam results page returned ${response.statusCode}');
    }
    return (uri: response.realUri, html: response.data ?? '');
  }

  /// In this service a link can accept or reject a grade, so only the home
  /// page and its links to the two lists of results are allowed.
  static void _checkResultsReadOnly(Uri uri) {
    final service = Uri.parse(examResultsUrl);
    final allowed =
        uri.toString() == examResultsUrl ||
        uri.origin == service.origin &&
            uri.path.startsWith(service.path) &&
            UnimiHtmlParser.examResultsLink.hasMatch(uri.query);
    if (!allowed) {
      throw ArgumentError.value('$uri', 'url', 'Not a read-only results page');
    }
  }

  @override
  Future<LibraryCatalog> fetchLibraryCatalog() => _library.fetchCatalog();

  @override
  Future<List<TimetableCourse>> fetchTimetableCourses() =>
      _timetable.fetchCourses();

  @override
  Future<List<Lesson>> fetchLessons(List<String> courseIds) =>
      _timetable.fetchLessons(courseIds);

  @override
  Future<List<int>> fetchTeachingYears() => _courseInfo.fetchYears();

  @override
  Future<Map<String, String>> fetchDegreeCourses() =>
      _courseInfo.fetchDegreeCourses();

  @override
  Future<List<TeachingHit>> searchTeachings(int endYear, String query) =>
      _courseInfo.search(endYear, query);

  @override
  Future<CourseInfo?> fetchTeachingByCode(int endYear, String code) =>
      _courseInfo.fetchByCode(endYear, code);

  @override
  Future<CourseInfo> fetchTeaching(String url) => _courseInfo.fetchPage(url);

  @override
  Future<TeacherPage?> fetchTeacherPage(String teacher) =>
      _courseInfo.fetchTeacher(teacher);

  @override
  Future<List<StudentsCourse>> fetchStudentsCourses({
    required String degree,
    required String degreeType,
  }) => _studentiUnimi.fetchCourses(
    degree: plainDegreeName(degree),
    type: studentsDegreeType(degreeType),
  );

  @override
  Future<List<DateTime>> fetchLibraryDays(
    LibraryRoom room,
    Duration duration,
  ) => _library.fetchDays(room, duration);

  @override
  Future<List<LibrarySlot>> fetchLibrarySlots(
    LibraryRoom room,
    DateTime day,
    Duration duration,
  ) => _library.fetchSlots(room, day, duration);

  @override
  Future<LibraryReservation> bookLibrarySeat(
    LibrarySlot slot, {
    required String recaptchaToken,
  }) => _library.book(slot, recaptchaToken: recaptchaToken);

  @override
  Future<LibraryReservation> createLibraryAccessPass(
    LibraryRoom pass, {
    required String recaptchaToken,
  }) => _library.createAccessPass(pass, recaptchaToken: recaptchaToken);

  @override
  Future<List<LibraryReservation>> fetchLibraryReservations() =>
      _library.fetchReservations();

  @override
  Future<LibraryReservation> fetchLibraryReservationDetail(
    LibraryReservation reservation,
  ) => _library.fetchDetail(reservation);

  @override
  Future<void> cancelLibraryReservation(LibraryReservation reservation) =>
      _library.cancel(reservation);

  @override
  Future<Uint8List> fetchLibraryReservationPdf(
    LibraryReservation reservation,
  ) => _library.fetchPdf(reservation);

  @override
  Future<List<SessionCookie>> fetchSessionCookies() async {
    final http = await _http;
    // The CAS session lasts a few hours, the services' ones longer: the app
    // may still work while it has expired. Logged in, CAS sends back to the
    // service at once; otherwise it shows its form. The redirect isn't
    // followed.
    final back = await http.getRedirect(
      casLoginUrl,
      queryParameters: {'service': serviceUrl},
    );
    if (back == null) throw const SessionExpiredException();
    final cas = Uri.parse(casLoginUrl);
    return [
      for (final cookie in await http.cookiesFor(cas))
        SessionCookie(
          name: cookie.name,
          value: cookie.value,
          // The session cookie (CASTGC) is set for the whole "unimi.it", and
          // a web view given that domain without a leading dot keeps it for
          // unimi.it alone: CAS would never get it. Only CAS reads it.
          domain: cas.host,
          path: cookie.path ?? '/',
        ),
    ];
  }

  @override
  Future<void> logout() async {
    final http = await _http;
    _cachedHomeHtml = null;
    _planListHtml = null;
    await _library.reset();
    try {
      await http.get(casLogoutUrl);
    } catch (_) {
      // Logging out locally is enough if the server can't be reached.
    }
    await http.clearCookies();
  }
}
