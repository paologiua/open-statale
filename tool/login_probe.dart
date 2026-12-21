// Prototype: log in to unimia with plain HTTP calls (no webview) and check
// which data the portal home page already contains in its server-side HTML.
//
// Usage (credentials come from the environment, never from the command line):
//   read -r "UNIMI_USER?Email: "; read -rs "UNIMI_PASS?Password: "; echo
//   UNIMI_USER=$UNIMI_USER UNIMI_PASS=$UNIMI_PASS dart run tool/login_probe.dart
//
// Without credentials it only fetches the CAS login form (step 1).
// Set UNIMI_DUMP=/some/file.html to save the final page for inspection.
//
// Output never prints personal data: only URLs (tickets masked), status
// codes, cookie names and attributes, and element counts. The last step
// checks single sign-on to studente.unimi.it.

// A command-line tool: printing is its output.
// ignore_for_file: avoid_print

import 'dart:io';

import 'package:beautiful_soup_dart/beautiful_soup.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';

const casLogin = 'https://cas.unimi.it/login';
const service = 'https://unimia.unimi.it/portal/server.pt';
const homeUrl = 'https://unimia.unimi.it/portal/server.pt/community/unimia/207';

final cookieJar = CookieJar();
final dio = Dio(
  BaseOptions(
    followRedirects: false, // follow by hand so every Set-Cookie is stored
    validateStatus: (s) => s != null && s < 500,
    responseType: ResponseType.plain,
    headers: {
      'User-Agent':
          'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) '
          'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.0 Safari/605.1.15',
      'Accept':
          'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
      'Accept-Language': 'it-IT,it;q=0.9',
    },
  ),
)..interceptors.add(CookieManager(cookieJar));

String mask(Uri u) => u
    .toString()
    .replaceAll(RegExp(r'ticket=[^&]+'), 'ticket=ST-***')
    .replaceAll(
      RegExp(r'jsessionid=[^?&;]+', caseSensitive: false),
      'jsessionid=***',
    );

/// Sends [first] and follows 30x redirects by hand (as GET), like a browser.
Future<Response<String>> follow(Future<Response<String>> first) async {
  var res = await first;
  for (var hops = 0; hops < 15; hops++) {
    final uri = res.realUri;
    print(
      '  ${res.statusCode}  ${res.requestOptions.method.padRight(4)} ${mask(uri)}',
    );
    // Cookie names and attributes only, never their values.
    for (final header in res.headers['set-cookie'] ?? const <String>[]) {
      final parts = header.split(';').map((p) => p.trim()).toList();
      final attributes = parts
          .skip(1)
          .where(
            (p) => RegExp(
              r'^(path|domain|max-age|expires)',
              caseSensitive: false,
            ).hasMatch(p),
          );
      print(
        '        set-cookie ${parts.first.split('=').first}'
        '${attributes.isEmpty ? '' : ' (${attributes.join('; ')})'}',
      );
    }
    final location = res.headers.value('location');
    if (res.statusCode == null ||
        res.statusCode! < 300 ||
        res.statusCode! >= 400 ||
        location == null) {
      return res;
    }
    res = await dio.get<String>(uri.resolve(location).toString());
  }
  throw StateError('Too many redirects');
}

Future<void> printCookies(String url) async {
  final names = (await cookieJar.loadForRequest(Uri.parse(url)))
      .map((c) => c.name)
      .join(', ');
  print(
    '  cookies for ${Uri.parse(url).host}: ${names.isEmpty ? '(none)' : names}',
  );
}

void main() async {
  final user = Platform.environment['UNIMI_USER'];
  final pass = Platform.environment['UNIMI_PASS'];

  print('1) GET login form');
  final loginPage = await follow(
    dio.get<String>(casLogin, queryParameters: {'service': service}),
  );
  final form = BeautifulSoup(loginPage.data ?? '');
  final fields = <String, String>{};
  for (final input in form.findAll('input', attrs: {'type': 'hidden'})) {
    final name = input.attributes['name'];
    if (name != null) fields[name] = input.attributes['value'] ?? '';
  }
  print('  hidden fields: ${fields.keys.join(', ')}');
  print('  execution length: ${fields['execution']?.length ?? 0}');
  await printCookies(casLogin);

  if (user == null || pass == null) {
    print('\nUNIMI_USER / UNIMI_PASS not set: stopping after step 1.');
    return;
  }

  print('\n2) POST credentials and follow redirects');
  fields['username'] = user;
  fields['password'] = pass;
  final res = await follow(
    dio.post<String>(
      casLogin,
      data: fields,
      options: Options(
        contentType: Headers.formUrlEncodedContentType,
        headers: {
          'Origin': 'https://cas.unimi.it',
          'Referer': loginPage.realUri.toString(),
        },
      ),
    ),
  );
  await printCookies(casLogin);
  await printCookies(service);

  final finalUrl = res.realUri.toString();
  print('\n  final URL: ${mask(res.realUri)}');
  if (finalUrl.startsWith(casLogin)) {
    final err = BeautifulSoup(res.data ?? '')
        .find('div', class_: 'usr-pwd-not-valid');
    print(
      '  ✗ still on the CAS login page'
      '${err != null ? ' (credentials rejected)' : ''}',
    );
    exit(1);
  }

  // The portal may land elsewhere: make sure we look at the home page.
  var html = res.data ?? '';
  if (finalUrl != homeUrl) {
    print('\n3) GET home page explicitly');
    html = (await follow(dio.get<String>(homeUrl))).data ?? '';
  }

  final dump = Platform.environment['UNIMI_DUMP'];
  if (dump != null) {
    await File(dump).writeAsString(html);
    print(
      '  saved final HTML to $dump (contains personal data: delete it after use)',
    );
  }

  print('\n4) What the server-side HTML contains (${html.length} chars)');
  final bs = BeautifulSoup(html);
  void check(String label, int count) =>
      print('  ${count > 0 ? '✓' : '✗'} $label: $count');

  check(
    'profile name (#welcome > h2)',
    bs.findAll('', selector: '#welcome > h2').length,
  );
  check(
    'profile fields (#div_profilo li)',
    bs.findAll('', selector: '#div_profilo > div > div > ul > li').length,
  );
  check(
    'career box (#pt-portlet-content-225)',
    bs
        .findAll(
          '',
          selector: '#pt-portlet-content-225 .portlet_container > div',
        )
        .length,
  );
  check(
    'curriculum rows (div[id^=div_pds_carriera_aperto] tbody tr)',
    bs
        .findAll(
          '',
          selector: 'div[id^="div_pds_carriera_aperto"] table > tbody > tr',
        )
        .length,
  );

  // Hints of content loaded later by JavaScript.
  final gateways = RegExp(r'''['"]([^'"]*gateway/PTARGS_[^'"]*)['"]''')
      .allMatches(html)
      .map((m) => m.group(1)!)
      .toSet();
  print('  portlet gateway URLs referenced in the page: ${gateways.length}');
  for (final g in gateways.take(10)) {
    print('    $g');
  }
  final ajax = RegExp(r'\$\.ajax|XMLHttpRequest|fetch\(|\.load\(')
      .allMatches(html)
      .length;
  print('  AJAX-like calls in inline scripts: $ajax');

  // Single sign-on: can this CAS session open studente.unimi.it (exam
  // results, registrations) without typing the password again?
  print('\n5) Single sign-on to studente.unimi.it');
  const studentService = 'https://studente.unimi.it/foIscrizioneEsami/';
  final sso = await dio.get<String>(
    casLogin,
    queryParameters: {'service': studentService},
  );
  final ticketIssued = (sso.headers.value('location') ?? '').contains(
    'ticket=',
  );
  print(
    '  ${ticketIssued ? '✓ CAS issued a ticket without asking for the '
              'password' : '✗ CAS showed the login form again'} '
    '(status ${sso.statusCode})',
  );
  if (ticketIssued) {
    final page = await follow(Future.value(sso));
    final onCas = page.realUri.toString().startsWith(casLogin);
    print(
      '  ${onCas ? '✗' : '✓'} final page: ${page.realUri.host}${page.realUri.path} '
      '(status ${page.statusCode}, ${page.data?.length ?? 0} chars)',
    );
  }
}
