import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/data/scraping/unimi_html_parser.dart';

import 'exam_results_fixtures.dart';

void main() {
  test('reads the final results', () {
    final [first, second] = UnimiHtmlParser.parseExamResults(examResultsHtml);
    expect(
      [
        first.code,
        first.course,
        first.credits,
        first.date,
        first.grade,
        first.president,
        first.status,
        first.publishedOn,
      ],
      [
        'F1X01',
        'ALGORITMI AVANZATI',
        '6',
        '10/02/2026',
        '28',
        'NERI GIULIA',
        'Accettato il 13/02/2026 18:30',
        '12/02/2026',
      ],
    );
    expect(first.hasMark, isTrue);
    expect([second.course, second.code], ['RETI (AVANZATE)', 'F1X02']);
    expect(second.hasMark, isFalse);
  });

  test('reads the intermediate tests, which have no status', () {
    final result = UnimiHtmlParser.parseExamResults(intermediateResultsHtml)
        .single;
    expect(
      [result.course, result.grade, result.status],
      ['CRITTOGRAFIA', '29', ''],
    );
  });

  test('tells no results from an unknown table', () {
    expect(UnimiHtmlParser.parseExamResults(noResultsHtml), isEmpty);
    expect(
      () => UnimiHtmlParser.parseExamResults(
        '<table><tr><th>Altro</th></tr><tr><td>x</td></tr></table>',
      ),
      throwsFormatException,
    );
  });

  test('finds only the links to the lists of results', () {
    final links = UnimiHtmlParser.examResultsLinks(resultsHomeHtml);
    expect(
      links.exams,
      './checkLogin.asp?1-1.ILinkListener-form-esitiFinali-link',
    );
    expect(
      links.intermediate,
      './checkLogin.asp?1-1.ILinkListener-form-esitiProve-link',
    );
  });
}
