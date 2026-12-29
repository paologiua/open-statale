import 'package:beautiful_soup_dart/beautiful_soup.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/models/career_data.dart';
import 'package:open_statale/models/curriculum_data.dart';
import 'package:open_statale/models/confirmed_registration.dart';
import 'package:open_statale/models/exam_booking.dart';
import 'package:open_statale/models/exam_result.dart';
import 'package:open_statale/models/exam_session.dart';
import 'package:open_statale/models/fees.dart';
import 'package:open_statale/models/last_exam.dart';
import 'package:open_statale/models/notice.dart';
import 'package:open_statale/models/profile_data.dart';
import 'package:open_statale/models/student_data.dart';
import 'package:open_statale/models/student_status.dart';
import 'package:open_statale/models/transcript.dart';
import 'package:open_statale/models/uni_event.dart';

/// Turns unimia HTML pages into domain models. Pure functions, no I/O.
class UnimiHtmlParser {
  const UnimiHtmlParser._();

  /// [html] is the portal home page, [careerHtml] the "Carriera" tab,
  /// [bookingsHtml] the detailed view of the exam registrations,
  /// [noticesHtml] the notices for enrolled students on www.unimi.it and
  /// [planExamsHtml] the exams of the plan still to take, which have the
  /// whole names of the courses the home page cuts.
  static StudentData parseStudentData(
    String html, {
    String? careerHtml,
    String? bookingsHtml,
    String? noticesHtml,
    String? planExamsHtml,
  }) {
    final bs = BeautifulSoup(html);
    final detailedBookings = bookingsHtml == null
        ? const <ExamBooking>[]
        : parseBookingsTable(bookingsHtml);
    final siteNotices = noticesHtml == null
        ? const <Notice>[]
        : parseNoticeList(noticesHtml);
    final transcript = careerHtml == null
        ? Transcript.empty
        : parseTranscript(careerHtml);
    final profile = parseProfile(bs);
    final fees = parseFees(bs);
    // Fixed words: they go in problem reports.
    final missing = [
      if (!profile.available) 'personal data',
      if (!fees.available) 'fees',
      if (_pendingResults(bs) == null) 'results to accept',
    ];
    return StudentData(
      problem: missing.isEmpty
          ? null
          : StateError('Home page without ${missing.join(', ')}'),
      profile: profile,
      curriculum: withWholeNames(
        parseCurriculum(bs),
        planExams: [
          if (planExamsHtml != null)
            for (final (exam, _) in parsePlanExams(planExamsHtml)) exam,
        ],
        passed: transcript.exams,
      ),
      career: parseCareer(bs),
      transcript: transcript,
      bookings: detailedBookings.isNotEmpty
          ? detailedBookings
          : parseBookedCourses(bs),
      status: parseStatus(bs),
      fees: fees,
      // The portal box shows only the first notices of the site's list.
      notices: siteNotices.isNotEmpty ? siteNotices : parseNotices(bs),
    );
  }

  static String _text(Bs4Element? element) =>
      element?.getText().replaceAll(RegExp(r'\s+'), ' ').trim() ?? '';

  static final _date = RegExp(r'\d{2}/\d{2}/\d{4}');

  /// The URL of the detailed exam registrations view, linked from the home
  /// page ("Vedi iscrizioni"). Null if the link is missing.
  static String? bookingsUrl(String homeHtml) {
    final match = RegExp(r"pt_310\.request\('([^']*esami2\.html[^']*)'")
        .firstMatch(homeHtml);
    return match?.group(1)!.replaceAll('&amp;', '&');
  }

  /// Names of the registered exams, from the home page (no dates).
  static List<ExamBooking> parseBookedCourses(BeautifulSoup bs) => [
    for (final item in bs.findAll(
      '',
      selector: '#pt-portlet-content-310 .floatLeft li',
    ))
      if (_text(item) case final course when course.isNotEmpty)
        ExamBooking(course: course),
  ];

  /// The table of the detailed registrations view: course, date and time,
  /// place, teacher, position. Columns are found by their header.
  static List<ExamBooking> parseBookingsTable(String html) {
    final table = BeautifulSoup(html)
        .find('', selector: '#appelli_advanced table');
    if (table == null) return const [];

    final headers = table.findAll('th').map(_text).toList();
    int column(String name) =>
        headers.indexWhere((h) => h.toUpperCase().startsWith(name));
    final course = column('INSEGNAMENTO');
    final date = column('DATA');
    final place = column('LUOGO');
    final teacher = column('DOCENTE');
    final position = column('POSIZ');

    final bookings = <ExamBooking>[];
    for (final row in table.findAll('tr')) {
      final cells = row.findAll('td').map(_text).toList();
      String cell(int i) => i >= 0 && i < cells.length ? cells[i] : '';
      if (cell(course).isEmpty) continue;
      final when = cell(date);
      bookings.add(
        ExamBooking(
          course: cell(course),
          date: _date.firstMatch(when)?.group(0) ?? '',
          time:
              RegExp(r'\d{1,2}[:.]\d{2}')
                  .firstMatch(when)
                  ?.group(0)
                  ?.replaceAll('.', ':') ??
              '',
          place: cell(place),
          teacher: cell(teacher),
          position: cell(position),
        ),
      );
    }
    return bookings;
  }

  /// Badge, part-time and exam results waiting for acceptance.
  static StudentStatus parseStatus(BeautifulSoup bs) {
    final badge = bs
        .findAll('', selector: '#div_carta span')
        .map(_text)
        .firstWhere((t) => t.toLowerCase().contains('badge'), orElse: () => '');

    // The portal puts <td> cells in a <tbody> with no <table>, so the parser
    // drops the cells: read the block's text instead.
    final partTime =
        RegExp(r'Stato:\s*([^.]*\.?)')
            .firstMatch(_text(bs.find('', selector: '#pt-portlet-content-362')))
            ?.group(1)
            ?.trim() ??
        '';

    return StudentStatus(
      badge: badge,
      partTime: partTime,
      pendingResults: _pendingResults(bs) ?? const [],
    );
  }

  /// The results waiting for acceptance, as the box lists them. Null when it
  /// says neither which nor that there are none, as when the service behind it
  /// doesn't answer: only its fixed text is there.
  static List<String>? _pendingResults(BeautifulSoup bs) {
    final box = bs.find('', selector: '#div_verbali_web');
    if (box == null) return null;
    if (_text(box).toLowerCase().contains('non hai esiti')) return const [];
    final listed = [
      for (final row in box.findAll('', selector: 'li, tr'))
        if (row.name == 'li'
                ? _text(row)
                : row
                      .findAll('td')
                      .map(_text)
                      .where((t) => t.isNotEmpty)
                      .join(' · ')
            case final text when text.isNotEmpty)
          text,
    ];
    return listed.isEmpty ? null : listed;
  }

  /// Tuition fees of the current academic year, with the office's notes.
  static Fees parseFees(BeautifulSoup bs) {
    final list = bs.find('', selector: '#lista-tasse');
    if (list == null) return Fees.unavailable;

    double euro(String text) =>
        double.tryParse(
          text
              .replaceAll(RegExp(r'[^\d,.]'), '')
              .replaceAll('.', '')
              .replaceAll(',', '.'),
        ) ??
        0;

    final items = <Fee>[];
    for (final row in list.findAll('', selector: 'tbody tr')) {
      final cells = row.findAll('td').map(_text).toList();
      if (cells.length < 6 || cells[0].isEmpty) continue;
      items.add(
        Fee(
          reason: cells[0],
          installment: cells[1],
          due: euro(cells[2]),
          paid: euro(cells[3]),
          paymentDate: RegExp(r'\d').hasMatch(cells[4]) ? cells[4] : '',
          toPay: euro(cells[5]),
        ),
      );
    }

    return Fees(
      academicYear: _text(list.find('h4'))
          .replaceFirst(RegExp(r'^Anno accademico:\s*'), ''),
      items: items,
      messages: [
        for (final item in bs.findAll('', selector: '#lista-messaggi li'))
          if (_text(item) case final text when text.isNotEmpty) text,
      ],
    );
  }

  static const _eventColumns = [
    'Nome',
    'Data',
    'Data inizio iscrizione',
    'Data fine iscrizione',
  ];

  static const _resultColumns = [
    'Insegnamento e codice',
    'CFU',
    'Data di sostenimento',
    'Esito',
    'Presidente',
    'Stato',
    'Data pubblicazione',
  ];

  /// Which of the [known] column names are among [headers], for an error
  /// that goes in problem reports: never the headers themselves, which are
  /// the page's text and could hold a course or a grade.
  static String knownColumns(List<String> headers, List<String> known) {
    final found = [
      for (final column in known)
        if (headers.contains(column)) column,
    ];
    return found.isEmpty ? 'none' : found.join(', ');
  }

  /// The events of the registration service ("Attività didattiche ed altri
  /// eventi"). Read from the headers: the order of the columns may change.
  /// An event is available when its "Iscrizione" button is not disabled.
  static List<UniEvent> parseEvents(String html) {
    final events = <UniEvent>[];
    var headers = const <String>[];
    for (final row in BeautifulSoup(html).findAll('tr')) {
      final titles = row.findAll('th');
      if (titles.isNotEmpty) {
        headers = [for (final title in titles) _text(title)];
        continue;
      }
      final cells = row.findAll('td');
      if (cells.isEmpty) continue;
      final fields = {
        for (final (i, cell) in cells.indexed)
          if (i < headers.length && headers[i].isNotEmpty) headers[i]: cell,
      };
      final name = fields['Nome'];
      // Better an error than telling there are no events.
      if (name == null) {
        throw FormatException(
          'Unknown events table, known columns: '
          '${knownColumns(headers, _eventColumns)}',
        );
      }
      final button = cells.last.find('', selector: '.btn');
      events.add(
        UniEvent(
          title: _text(name),
          date: _text(fields['Data']),
          registrationFrom: _text(fields['Data inizio iscrizione']),
          registrationTo: _text(fields['Data fine iscrizione']),
          available:
              button != null &&
              button.attributes['disabled'] == null &&
              !button.className.split(' ').contains('disabled'),
        ),
      );
    }
    return events;
  }

  static final _site = Uri.parse('https://www.unimi.it/');

  /// The links of [anchors] as absolute URLs, without duplicates. Relative
  /// links are resolved against www.unimi.it.
  static List<NoticeLink> _links(Iterable<Bs4Element> anchors) {
    final seen = <String>{};
    final links = <NoticeLink>[];
    for (final anchor in anchors) {
      final href = anchor.attributes['href']?.trim() ?? '';
      if (href.isEmpty ||
          href.startsWith('#') ||
          href.startsWith('javascript:')) {
        continue;
      }
      final url = _site.resolve(href).toString();
      if (!seen.add(url)) continue;
      final label = _text(anchor);
      links.add(NoticeLink(label: label.isEmpty ? url : label, url: url));
    }
    return links;
  }

  /// The notices for enrolled students on www.unimi.it
  /// ("archivio-avvisi?field_rel_profilo_target_id=11"): title, date, summary,
  /// own page, and links in the card (more info, attached documents).
  static List<Notice> parseNoticeList(String html) {
    final seen = <String>{};
    final notices = <Notice>[];
    for (final row in BeautifulSoup(
      html,
    ).findAll('', selector: '.view-id-avvisi .views-row')) {
      final heading = row.find('', selector: '.blu-title');
      final title = _text(heading);
      if (title.isEmpty || !seen.add(title)) continue;

      final page = heading?.find('a')?.attributes['href'] ?? '';
      // The date as the site shows it ("Ven, 04/12/2026", Italian time);
      // the ISO attribute (in UTC) only if the text has none.
      final time = row.find('time');
      final shown = _date.firstMatch(_text(time))?.group(0);
      final iso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})')
          .firstMatch(time?.attributes['datetime'] ?? '');

      notices.add(
        Notice(
          title: title,
          body: _text(row.find('', selector: '.bp-text')),
          url: page.isEmpty ? '' : _site.resolve(page).toString(),
          date:
              shown ??
              (iso == null
                  ? ''
                  : '${iso.group(3)}/${iso.group(2)}/${iso.group(1)}'),
          links: _links(
            row.findAll(
              '',
              selector: '.bp-text a, .top10 a, .field--name-field-documento a',
            ),
          ),
        ),
      );
    }
    return notices;
  }

  // Exam registration service on studente.unimi.it.

  /// The exams of the study plan not passed yet ("Esami in piano di
  /// studio"), each with the link to its sessions, relative to the page.
  static List<(PlanExam, String)> parsePlanExams(String html) => [
    for (final row in BeautifulSoup(html).findAll('tr'))
      if (row.findAll('td') case [
        final code,
        final name,
        final credits,
        final action,
        ...,
      ])
        if (action.find('a')?.attributes['href'] case final link?)
          (
            PlanExam(
              code: _text(code).replaceFirst(RegExp(r'-$'), ''),
              name: _text(name),
              credits: _text(credits),
            ),
            link,
          ),
  ];

  /// The link to the next page of a paginated list, relative to the page.
  /// Null on the last page.
  static String? nextPageLink(String html) {
    for (final a in BeautifulSoup(html).findAll('a')) {
      final href = a.attributes['href'] ?? '';
      if (href.contains('pager-next')) return href;
    }
    return null;
  }

  /// The sessions of an exam ("Selezione appello") and, for each, the link
  /// that loads its details. The registration links are never returned:
  /// only whether they are there.
  static ({List<ExamSession> sessions, List<String?> detailLinks})
  parseExamSessions(String html) {
    final bs = BeautifulSoup(html);
    final exam = _text(bs.find('h4')).toUpperCase();
    final detailLinks = {
      for (final m in RegExp(
        r'"u":"([^"]*appelli-(\d+)-detailLink)"',
      ).allMatches(html))
        int.parse(m.group(2)!): m.group(1)!,
    };

    final sessions = <ExamSession>[];
    for (final panel in bs.findAll('', selector: '.panel')) {
      final spans =
          panel.find('', selector: '.panel-title')?.findAll('span') ?? [];
      if (spans.length < 2) continue;

      // "SCRITTO ALGORITHMS FOR MASSIVE DATASETS PRESIDENTE ROSSI MARIO"
      final title = _text(spans[0]);
      final presidentAt = title.lastIndexOf(' PRESIDENTE ');
      final head = presidentAt < 0 ? title : title.substring(0, presidentAt);
      final examAt = exam.isEmpty ? -1 : head.toUpperCase().indexOf(exam);
      // Open sessions have a link, the others a disabled <span>.
      final register = panel.find('', selector: 'a.btn-primary');
      final href = register?.attributes['href'] ?? '';
      sessions.add(
        ExamSession(
          date: _date.firstMatch(_text(spans[1]))?.group(0) ?? '',
          kind: examAt > 0
              ? head.substring(0, examAt).trim()
              : head.split(' ').first,
          president: presidentAt < 0
              ? ''
              : title.substring(presidentAt + ' PRESIDENTE '.length).trim(),
          canRegister: href.isNotEmpty && !href.startsWith('javascript'),
        ),
      );
    }
    return (
      sessions: sessions,
      detailLinks: [for (var i = 0; i < sessions.length; i++) detailLinks[i]],
    );
  }

  /// The confirmed exam registrations ("Iscrizioni confermate agli esami"),
  /// each with the link to its summary ("Rivedi i dettagli").
  static List<(ConfirmedRegistration, String)> parseConfirmedRegistrations(
    String html,
  ) => [
    for (final row in BeautifulSoup(html).findAll('tr'))
      if (row.findAll('td') case [
        final code,
        final course,
        final date,
        final credits,
        final action,
        ...,
      ])
        if (action.find('a')?.attributes['href'] case final link?)
          (
            ConfirmedRegistration(
              code: _text(code).replaceFirst(RegExp(r'-$'), ''),
              course: _text(course),
              date: _date.firstMatch(_text(date))?.group(0) ?? '',
              credits: _text(credits),
            ),
            link,
          ),
  ];

  /// The query of the Wicket links from the home page of the exam results
  /// service to "Esiti finali" and "Esiti prove in itinere".
  static final examResultsLink = RegExp(
    r'^\d+-\d+\.ILinkListener-form-(esitiFinali|esitiProve)-link$',
  );

  /// The links to the lists of results in the home page of the exam results
  /// service, relative to the page.
  static ({String? exams, String? intermediate}) examResultsLinks(String html) {
    final links = <String, String>{};
    for (final a in BeautifulSoup(html).findAll('a')) {
      final href = a.attributes['href'] ?? '';
      final name = examResultsLink.firstMatch(href.split('?').last)?.group(1);
      if (name != null) links[name] = href;
    }
    return (exams: links['esitiFinali'], intermediate: links['esitiProve']);
  }

  /// The results in "Esiti finali" or "Esiti prove in itinere", which has no
  /// status. Columns are found by their header: the `data-title` of the
  /// cells seen in a browser is added by a script, not sent by the server.
  /// The links of the "Azioni" column are never read.
  static List<ExamResult> parseExamResults(String html) {
    final results = <ExamResult>[];
    var headers = const <String>[];
    for (final row in BeautifulSoup(html).findAll('tr')) {
      final titles = row.findAll('th');
      if (titles.isNotEmpty) {
        headers = [for (final title in titles) _text(title)];
        continue;
      }
      final cells = row.findAll('td');
      if (cells.isEmpty) continue;
      final fields = {
        for (final (i, cell) in cells.indexed)
          if (i < headers.length) headers[i]: _text(cell),
      };
      final title = fields['Insegnamento e codice'];
      // Better an error than telling there are no results.
      if (title == null) {
        throw FormatException(
          'Unknown results table, known columns: '
          '${knownColumns(headers, _resultColumns)}',
        );
      }
      // "ALGORITMI AVANZATI (F1X01-)"
      final match = RegExp(r'^(.*?)\s*\(([^()]*?)-?\)$').firstMatch(title);
      results.add(
        ExamResult(
          code: match?.group(2) ?? '',
          course: match?.group(1) ?? title,
          credits: fields['CFU'] ?? '',
          date: fields['Data di sostenimento'] ?? '',
          grade: fields['Esito'] ?? '',
          president: fields['Presidente'] ?? '',
          // "Accettazione non richiesta - "
          status: (fields['Stato'] ?? '').replaceFirst(RegExp(r'\s*-$'), ''),
          publishedOn: fields['Data pubblicazione'] ?? '',
        ),
      );
    }
    return results;
  }

  /// The link of "Salva ricevuta in pdf" in a registration summary, relative
  /// to the page. Null if missing.
  static String? receiptLink(String html) {
    for (final a in BeautifulSoup(html).findAll('a')) {
      final href = a.attributes['href'] ?? '';
      if (href.contains('IResourceListener') && href.contains('print')) {
        return href;
      }
    }
    return null;
  }

  /// [registration] completed with its summary ("Riepilogo Iscrizione
  /// Appello"): a label and a value per field.
  static ConfirmedRegistration parseRegistrationSummary(
    String html,
    ConfirmedRegistration registration,
  ) {
    final bs = BeautifulSoup(html);
    final fields = {
      for (final group in bs.findAll('', selector: '.form-group'))
        if (group.find('label') case final label?)
          _text(label): _text(group.find('div')),
    };
    // "17/12/2026 09:30"
    final when = fields['Data e ora'] ?? '';
    return registration.withSummary(
      date: _date.firstMatch(when)?.group(0),
      time: RegExp(r'\b\d{1,2}:\d{2}\b').firstMatch(when)?.group(0),
      credits: fields['CFU'],
      kind: fields['Tipo sostenimento'],
      type: fields['Tipo appello'],
      president: fields['Presidente'],
      place: fields['Luogo'],
      position: fields['Progressivo iscrizione'],
      confirmationCode: _text(bs.find('h4')),
    );
  }

  /// [session] completed with its "Ulteriori informazioni" box, which the
  /// site sends as a Wicket Ajax response.
  static ExamSession parseExamSessionDetail(String xml, ExamSession session) {
    final fragment = RegExp(
      r'<!\[CDATA\[(.*?)\]\]>',
      dotAll: true,
    ).allMatches(xml).map((m) => m.group(1)).join();
    bool isCell(Bs4Element div) =>
        (div.attributes['class'] ?? '').contains('col-md-');
    // The innermost columns: "Apertura: 01/02/2027", "Orario: 14:30"...
    final cells = [
      for (final div in BeautifulSoup(fragment).findAll('div'))
        if (isCell(div) && !div.findAll('div').any(isCell)) _text(div),
    ];
    final label = RegExp(r'^([^:]+):\s*(.*)$');
    final fields = <String, String>{};
    for (final (i, cell) in cells.indexed) {
      final match = label.firstMatch(cell);
      if (match == null) continue;
      var value = match.group(2)!;
      // "Iscrizione non possibile per:" has its reason in the next column.
      final next = cells.elementAtOrNull(i + 1);
      if (value.isEmpty && next != null && !label.hasMatch(next)) value = next;
      fields[match.group(1)!.trim()] = value;
    }
    if (fields.isEmpty) return session;
    return session.withDetail(
      kind: fields['Sostenimento'],
      president: fields['Presidente'],
      opensOn: fields['Apertura'],
      closesOn: fields['Chiusura'],
      time: fields['Orario'],
      place: fields['Luogo'],
      type: fields['Tipo Appello'],
      closedReason: fields['Iscrizione non possibile per'],
    );
  }

  /// The full text of a notice page on www.unimi.it (a Drupal site): title,
  /// date, the paragraphs of its body, and its links and documents.
  static NoticeDetail parseNoticeDetail(String html) {
    final bs = BeautifulSoup(html);
    final node = bs.find('', selector: '.node--view-mode-full');
    final body = node?.find('', selector: '.field--name-body');
    final blocks = body?.findAll('', selector: 'p, li, h2, h3, h4') ?? [];
    final paragraphs = [
      for (final block in blocks)
        // Skip containers whose text is already in a nested block.
        if (block.findAll('', selector: 'p, li').isEmpty)
          if (_text(block) case final text when text.isNotEmpty) text,
    ];
    return NoticeDetail(
      title: _text(bs.find('', selector: 'h1.page-header')),
      date: _text(node?.find('time')),
      paragraphs: paragraphs.isEmpty && _text(body).isNotEmpty
          ? [_text(body)]
          : paragraphs,
      links: _links(
        node?.findAll(
              '',
              selector:
                  '.field--name-body a, .top10 a, '
                  '.field--name-field-documento a, .elenco-allegati a',
            ) ??
            const [],
      ),
    );
  }

  /// Notices from the "Avvisi - studenti" box.
  static List<Notice> parseNotices(BeautifulSoup bs) {
    final notices = <Notice>[];
    for (final item in bs.findAll(
      '',
      selector: '#pt-portlet-content-352 .portlet_container > div',
    )) {
      final title = _text(item.find('label'));
      if (title.isEmpty) continue;
      final content = item.find('', selector: '.content');
      final link = content?.find('a');
      var body = _text(content);
      if (link != null) body = body.replaceAll(_text(link), '').trim();
      notices.add(
        Notice(title: title, body: body, url: link?.attributes['href'] ?? ''),
      );
    }
    return notices;
  }

  /// The table of recorded exams in the "Carriera" tab. Its footer holds the
  /// official weighted average and the CFU total.
  static Transcript parseTranscript(String html) {
    final table = BeautifulSoup(html)
        .find('', selector: '#div_esami_studente table');
    if (table == null) return Transcript.empty;

    String clean(Bs4Element cell) =>
        cell.getText().replaceAll(RegExp(r'\s+'), ' ').trim();
    double? number(String text) => double.tryParse(text.replaceAll(',', '.'));

    final exams = <RecordedExam>[];
    for (final row in table.findAll('', selector: 'tbody > tr')) {
      final cells = row.findAll('td').map(clean).toList();
      if (cells.length < 5 || cells[0].isEmpty) continue;
      exams.add(
        RecordedExam(
          course: cells[0],
          sector: cells[1],
          vote: cells[2],
          date: cells[3],
          cfu: number(cells[4]) ?? 0,
        ),
      );
    }

    // Footer: label | (empty) | average | (empty) | CFU.
    final footer = [
      for (final cell
          in table.find('', selector: 'tfoot > tr')?.findAll('td') ?? [])
        if (number(clean(cell)) case final value?) value,
    ];
    return Transcript(
      exams: exams,
      weightedAverage: footer.isNotEmpty ? footer.first : 0,
      totalCfu: footer.length > 1
          ? footer[1]
          : exams.fold(0, (sum, exam) => sum + exam.cfu),
    );
  }

  static ProfileData parseProfile(BeautifulSoup bs) {
    String getName() {
      final element = bs.find('', selector: '#welcome > h2');
      final name = element?.getText().replaceFirst('Home:', '').trim() ?? '';
      return capitalizeEachWord(name);
    }

    String getDataByKeyword(String keyword) {
      final elements = bs.findAll(
        '',
        selector: '#div_profilo > div > div > ul > li',
      );
      for (final element in elements) {
        final text = element.getText().trim().replaceAll(RegExp(r'\s+'), ' ');
        final parts = text.split(':');
        if (parts[0].contains(keyword)) {
          return parts.sublist(1).join('').trim();
        }
      }
      return '';
    }

    return ProfileData(
      name: getName(),
      degreeType: getDataByKeyword('Tipo di corso'),
      degree: getDataByKeyword('Corso'),
      year: int.tryParse(getDataByKeyword('Anno')) ?? 0,
      entryType: getDataByKeyword('Tipo di iscrizione'),
      serialNumber: getDataByKeyword('Matricola'),
      lastEnrolmentYear: getDataByKeyword('Ultimo anno di iscrizione'),
      residence: capitalizeEachWord(getDataByKeyword('Residenza')),
      residencePhoneNumber: getDataByKeyword('Telefono (residenza)'),
      domicile: capitalizeEachWord(getDataByKeyword('Recapito')),
      domicilePhoneNumber: getDataByKeyword('Telefono (recapito)'),
      mobilePhoneNumber: getDataByKeyword('Cellulare'),
      email: getDataByKeyword('Email'),
    );
  }

  static List<CurriculumData> parseCurriculum(BeautifulSoup bs) {
    // The container id carries a career-code suffix
    // (e.g. "div_pds_carriera_aperto_16852A"), so match it by prefix.
    final container = bs.find(
      '',
      selector: 'div[id^="div_pds_carriera_aperto"]',
    );
    final rows = container?.findAll('', selector: 'table > tbody > tr') ?? [];
    return rows.map((row) {
      final cells = row.children;
      return CurriculumData(
        // Written with a dash at the end: "F9406-".
        code: cells.isNotEmpty
            ? cells[0].getText().trim().replaceFirst(RegExp(r'-$'), '')
            : '',
        course: cells.length > 1 ? cells[1].getText().trim() : '',
        cfu: cells.length > 2 ? cells[2].getText().trim() : '',
      );
    }).toList();
  }

  static CareerData parseCareer(BeautifulSoup bs) {
    String getDataByKeyword(String keyword) {
      final element = bs.find(
        '',
        selector: '#pt-portlet-content-225 .portlet_container > div',
      );
      if (element == null) return '';

      final regex = RegExp(
        r'<strong>(.*?)<\/strong>(.*?)<br>',
        multiLine: true,
      );
      for (final match in regex.allMatches(element.toString())) {
        final key = match.group(1)?.trim();
        final value = match.group(2)?.trim();
        if (key != null && key.contains(keyword)) return value ?? '';
      }
      return '';
    }

    final data = getDataByKeyword('Ultimo esame in piano registrato');
    final date =
        RegExp(r'\b\d{2}-\d{2}-\d{4}\b').firstMatch(data)?.group(0) ?? '';
    final parts = data.split(', $date,').where((x) => x.isNotEmpty).toList();
    final course = parts.isNotEmpty ? parts[0].trim() : '';
    var vote = parts.length > 1 ? parts[1].trim() : '';
    vote = RegExp(r'\d+(\.\d+)?').firstMatch(vote)?.group(0) ?? vote;

    return CareerData(
      recordedExamsNumber:
          int.tryParse(getDataByKeyword('Esami registrati (in piano)')) ?? 0,
      votesAverage:
          double.tryParse(
            getDataByKeyword('Media dei voti (esami in piano)'),
          ) ??
          0.0,
      lastRecordedExam: LastRecordedExam(
        course: course,
        date: date,
        vote: vote,
      ),
      totalCfu:
          double.tryParse(
            getDataByKeyword(
              'CFU totali (esami e altre attività in piano e fuori piano)',
            ),
          ) ??
          0.0,
    );
  }

  /// Hidden fields of the CAS login form (execution, lt, service, ...).
  static Map<String, String> parseLoginFormFields(String html) {
    final fields = <String, String>{};
    for (final input in BeautifulSoup(
      html,
    ).findAll('input', attrs: {'type': 'hidden'})) {
      final name = input.attributes['name'];
      if (name != null && name.isNotEmpty) {
        fields[name] = input.attributes['value'] ?? '';
      }
    }
    return fields;
  }

  /// The error of the CAS login page about the credentials, null if it has
  /// none.
  static InvalidCredentialsException? parseLoginError(String html) {
    final errorEl = BeautifulSoup(html)
        .find('div', class_: 'container-error alert')
        ?.find('div', class_: 'usr-pwd-not-valid');
    if (errorEl == null) return null;
    final title = errorEl.find('h4')?.getText().trim() ?? '';
    final message = errorEl
        .findAll('span')
        .map((e) => e.getText().trim())
        .where((text) => text.isNotEmpty)
        .join('\n');

    return InvalidCredentialsException(
      title: title.isEmpty ? 'Errore' : title,
      message: message.isEmpty
          ? 'Si è verificato un errore imprevisto'
          : message,
    );
  }
}

String capitalize(String str) {
  if (str.isEmpty) return str;
  return str[0].toUpperCase() + str.substring(1).toLowerCase();
}

String capitalizeEachWord(String str) {
  return str.split(' ').map(capitalize).join(' ');
}
