import 'package:beautiful_soup_dart/beautiful_soup.dart';
import 'package:open_statale/models/course_info.dart';

/// Turns the teaching pages of www.unimi.it into models. Pure functions,
/// no I/O.
class CourseInfoHtmlParser {
  const CourseInfoHtmlParser._();

  static final _site = Uri.parse('https://www.unimi.it/');

  /// The first year with teaching pages, 2021/22: the site still links the
  /// catalog of 2020/21, but it answers 403 and its pages 404.
  static const _firstYear = 2022;

  /// The academic years of the teaching catalog that can be opened, by
  /// their last year, most recent first.
  static List<int> parseYears(String html) {
    final years = {
      for (final m in RegExp(
        r'insegnamenti-dei-corsi-di-laurea-(\d{4})-(\d{4})',
      ).allMatches(html))
        if (int.parse(m.group(2)!) case final year when year >= _firstYear)
          year,
    }.toList()..sort((a, b) => b.compareTo(a));
    return years;
  }

  /// The degree courses by code, from the list of the exam calendar page:
  /// "Informatica (Classe LM-18) - F94" → F94: "Informatica (Classe LM-18)".
  static Map<String, String> parseDegreeCourses(String html) {
    final degrees = <String, String>{};
    for (final option in BeautifulSoup(html).findAll('option')) {
      final code = option.attributes['value'] ?? '';
      final text = _text(option);
      if (RegExp(r'^[A-Z0-9]{3}$').hasMatch(code) &&
          text.endsWith(' - $code')) {
        degrees[code] = text.substring(0, text.length - code.length - 3);
      }
    }
    return degrees;
  }

  /// The rows of a search in the teaching catalog of one year.
  static List<TeachingHit> parseSearch(String html) {
    final bs = BeautifulSoup(html);
    final hits = <TeachingHit>[];
    for (final row in bs.findAll('', selector: 'table.rs_content tbody tr')) {
      final link = row.find('', selector: 'td.views-field-title a');
      final href = link?.attributes['href'] ?? '';
      if (link == null || href.isEmpty) continue;
      hits.add(
        TeachingHit(
          title: _text(link),
          url: _site.resolve(href).toString(),
          teachers: [
            for (final t in row.findAll(
              '',
              selector: '.views-field-uof-persons',
            ))
              if (_text(t) case final name when name.isNotEmpty) name,
          ],
          period: _text(row.find('', selector: '.views-field-erogazione')),
          language: _text(row.find('', selector: 'td.views-field-uof-lingua')),
          cfu: _text(row.find('', selector: 'td.views-field-cfu')),
          degreeCourses: [
            for (final d in row.findAll(
              '',
              selector: 'td.views-field-uof-cdsi li',
            ))
              if (_text(d) case final name when name.isNotEmpty) name,
          ],
        ),
      );
    }
    return hits;
  }

  /// A teaching page. [url] is where it was found.
  static CourseInfo parsePage(String html, {required String url}) {
    final bs = BeautifulSoup(_withLineBreaks(html));

    final simple = <String, Bs4Element>{};
    for (final block in bs.findAll(
      '',
      selector: '.paragraph--type--bp-simple',
    )) {
      final title = _text(block.find('', selector: '.bp-title'));
      if (title.isNotEmpty) simple.putIfAbsent(title, () => block);
    }
    List<String> simpleText(String title) {
      final block = simple[title];
      if (block == null) return const [];
      return [
        for (final child in block.children)
          if (!(child.attributes['class'] ?? '').contains('bp-title'))
            ..._lines(child),
      ];
    }

    final facts = <String, String>{};
    for (final line in _lines(
      bs.find('', selector: '.field--name-dynamic-block-fieldugov-of-af-orari'),
    )) {
      final colon = line.indexOf(':');
      if (colon > 0) {
        facts[line.substring(0, colon).trim()] = line
            .substring(colon + 1)
            .trim();
      }
    }

    var degreeCourses = <String>[];
    for (final panel in bs.findAll('', selector: '.bs-region--top .panel')) {
      if (_text(panel.find('', selector: '.panel-title'))
          .startsWith('Corsi di laurea')) {
        degreeCourses = [
          for (final a in panel.findAll('', selector: '.panel-body a'))
            if (_text(a) case final name when name.isNotEmpty) name,
        ];
        break;
      }
    }

    final academicYear =
        RegExp(r'A\.A\.\s*(\d{4}/\d{4})').firstMatch(bs.text)?.group(1) ?? '';

    return CourseInfo(
      title: _text(bs.find('', selector: 'h1.page-header')),
      url: url,
      academicYear: academicYear,
      cfu: _text(bs.find('', selector: '.views-field-cfu .views-label')),
      hours: _text(
        bs.find('', selector: '.views-field-ore-totali .views-label'),
      ),
      ssd: _withoutLabel(bs.find('', selector: '.views-field-ssd'), 'SSD'),
      language: _withoutLabel(
        bs.find('', selector: '.views-field-uof-lingua'),
        'Lingua',
      ),
      degreeCourses: degreeCourses,
      objectives: simpleText('Obiettivi del corso'),
      outcomes: simpleText('Risultati apprendimento attesi'),
      period: facts['Periodo'] ?? '',
      assessment: facts['Modalità di valutazione'] ?? '',
      grading: facts['Giudizio di valutazione'] ?? '',
      editions: _editions(bs),
      teachers: _teachers(bs),
      teachingSites: [
        for (final a in bs.findAll(
          '',
          selector: '.field--name-ugov-siti-didattici a',
        ))
          if (a.attributes['href'] case final href? when href.isNotEmpty)
            CourseLink(
              label: _text(a).isEmpty ? href : _text(a),
              url: _site.resolve(href).toString(),
            ),
      ],
    );
  }

  /// The page of a teacher. [url] is where it was found.
  static TeacherPage parseTeacher(String html, {required String url}) {
    final bs = BeautifulSoup(html);
    final teachings = <int, List<CourseLink>>{};
    for (final list in bs.findAll(
      '',
      selector:
          '.field--name-dynamic-block-fieldugov-rubrica-coperture .item-list',
    )) {
      final year = RegExp(r'A\.A\.\s*\d{4}/(\d{4})')
          .firstMatch(_text(list.find('h3')))
          ?.group(1);
      if (year == null) continue;
      teachings[int.parse(year)] = [
        for (final a in list.findAll('a'))
          if (a.attributes['href'] case final href? when href.isNotEmpty)
            CourseLink(label: _text(a), url: _site.resolve(href).toString()),
      ];
    }
    return TeacherPage(
      name: _text(bs.find('', selector: 'h1.page-header')),
      url: url,
      teachings: teachings,
    );
  }

  static List<CourseEdition> _editions(BeautifulSoup bs) {
    final container = bs.find(
      '',
      selector: '.field--name-dynamic-block-fieldugov-of-af-edizioni',
    );
    if (container == null) return const [];
    final names = [
      for (final h in container.findAll(
        '',
        selector: '.js-views-accordion-group-header',
      ))
        _text(h),
    ];
    final bodies = container.findAll('', selector: '.ugov-of--type-afed');
    return [for (final (i, body) in bodies.indexed) _edition(body, names, i)];
  }

  static CourseEdition _edition(Bs4Element body, List<String> names, int i) {
    final sections = <CourseSection>[];
    var shared = '';
    for (final block in body.findAll('', selector: '.ugov-programma > div')) {
      final title = _text(block.find('strong'));
      final content = block.find('div');
      final paragraphs = _lines(content);
      if (title.isEmpty || paragraphs.isEmpty) continue;
      if (paragraphs.join(' ').contains('condiviso con')) {
        for (final a in content!.findAll('a')) {
          final href = a.attributes['href'] ?? '';
          if (href.contains('/ugov/of/')) {
            shared = _site.resolve(href).toString();
            break;
          }
        }
        if (shared.isNotEmpty) continue;
      }
      sections.add(CourseSection(title: title, paragraphs: paragraphs));
    }

    final organization = [
      for (final part in body.findAll(
        '',
        selector:
            '.field--name-ugov-organizzazione .af-edition-sector, '
            '.field--name-ugov-organizzazione .af-edition-didactictype, '
            '.field--name-ugov-organizzazione .af-edition-nomination',
      ))
        ..._lines(part),
    ];
    if (organization.isNotEmpty) {
      sections.add(
        CourseSection(
          title: 'Organizzazione didattica',
          paragraphs: organization,
        ),
      );
    }

    return CourseEdition(
      name: i < names.length && names[i].isNotEmpty ? names[i] : 'Edizione',
      coordinator: _text(
        body.find('', selector: '.field--name-uof-person .field--item'),
      ),
      period: _text(
        body.find('', selector: '.field--name-ugov-erogazione .field--item'),
      ),
      sections: sections,
      sharedProgramUrl: shared,
    );
  }

  static List<CourseTeacher> _teachers(BeautifulSoup bs) {
    final container = bs.find(
      '',
      selector: '.field--name-dynamic-block-fieldugov-of-af-docenti',
    );
    if (container == null) return const [];
    final teachers = <CourseTeacher>[];
    for (final row in container.findAll('', selector: '.bottom10')) {
      final name = _text(row.find('', selector: '.rubrica'));
      if (name.isEmpty) continue;
      var website = '';
      for (final a in row.findAll('a')) {
        if (_text(a) == 'Sito web') {
          website = a.attributes['href'] ?? '';
          break;
        }
      }
      teachers.add(
        CourseTeacher(
          name: name,
          website: website,
          officeHours: [
            for (final item in row.findAll('', selector: '.field-item'))
              if (_text(item) case final text when text.isNotEmpty) text,
          ],
        ),
      );
    }
    return teachers;
  }

  /// [html] with its own line breaks and spacing collapsed, and a line
  /// break for each `<br>` and at the end of each paragraph or list item.
  static String _withLineBreaks(String html) => html
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAllMapped(
        RegExp(r'</(p|li|h[1-6])>', caseSensitive: false),
        (m) => '\n</${m.group(1)}>',
      )
      .replaceAll(RegExp(r'<li(\s[^>]*)?>', caseSensitive: false), '<li>• ');

  /// The non-empty lines of [element]'s text, each trimmed.
  static List<String> _lines(Bs4Element? element) => [
    for (final line in (element?.getText() ?? '').split('\n'))
      if (line.replaceAll(RegExp(r'\s+'), ' ').trim() case final text
          when text.isNotEmpty)
        text,
  ];

  static String _withoutLabel(Bs4Element? element, String label) {
    final text = _text(element);
    return text.startsWith(label) ? text.substring(label.length).trim() : text;
  }

  static String _text(Bs4Element? element) =>
      element?.getText().replaceAll(RegExp(r'\s+'), ' ').trim() ?? '';
}
