import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/data/scraping/unimi_http_client.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/data/unimi_data_source_provider.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/models/unimi_web_page.dart';
import 'package:open_statale/services/link_opener.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Where a page of the web view may go.
enum WebDestination { inApp, external }

const _unimiHosts = {'studente.unimi.it', 'cas.unimi.it'};

/// The https address of a UniMI service's http one, null for any other
/// address. Some services (certificates, student jobs) send back to http
/// after the login, although they answer on https too.
Uri? secureAddress(Uri uri) =>
    uri.scheme == 'http' && _unimiHosts.contains(uri.host)
    ? uri.replace(scheme: 'https')
    : null;

/// The UniMI services and the CAS login stay in the web view, and so does
/// pagoPA, where the payments service sends to pay (it may get there with
/// a form, which a browser opened apart would lose). Every other site opens
/// in the browser, without the session.
WebDestination webDestination(Uri uri) {
  if (uri.scheme == 'about' || uri.scheme == 'data') {
    return WebDestination.inApp;
  }
  if (uri.scheme != 'https') return WebDestination.external;
  const domains = ['pagopa.it', 'pagopa.gov.it'];
  final host = uri.host;
  final inApp =
      _unimiHosts.contains(host) ||
      domains.any((d) => host == d || host.endsWith('.$d'));
  return inApp ? WebDestination.inApp : WebDestination.external;
}

/// A page of a UniMI service, opened already logged in: the CAS cookies of
/// the app's session are handed to the web view, so the service's own
/// checks (`cas.unimi.it/authorize`) pass as in a browser.
class UnimiWebScreen extends ConsumerStatefulWidget {
  const UnimiWebScreen({super.key, required this.page});

  final UnimiWebPage page;

  @override
  ConsumerState<UnimiWebScreen> createState() => _UnimiWebScreenState();
}

class _UnimiWebScreenState extends ConsumerState<UnimiWebScreen> {
  /// Created only once the cookies are in place: on iOS a web view made
  /// before may load its first page without them, and CAS then asks to log
  /// in.
  WebViewController? _controller;
  double _progress = 0;

  /// The last address moved to https, until a page loads: asked again before
  /// that, the service insists on http and would go round in circles.
  Uri? _secured;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final cookies = WebViewCookieManager();
    // Nothing left from another account.
    await cookies.clearCookies();
    try {
      for (final cookie in await _sessionCookies()) {
        await cookies.setCookie(
          WebViewCookie(
            name: cookie.name,
            value: cookie.value,
            domain: cookie.domain,
            path: cookie.path,
          ),
        );
      }
    } catch (_) {
      // Without the session the service asks to log in, in the page.
    }
    if (!mounted) return;
    final controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      // The same browser as the app's requests, which opened the session.
      ..setUserAgent(UnimiHttpClient.userAgent)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: _onNavigation,
          onPageFinished: (_) => _secured = null,
          onProgress: (progress) {
            if (mounted) setState(() => _progress = progress / 100);
          },
        ),
      );
    setState(() => _controller = controller);
    await controller.loadRequest(Uri.parse(widget.page.url));
  }

  /// The CAS cookies, renewing the session first if it has expired and the
  /// student chose "Resta connesso".
  Future<List<SessionCookie>> _sessionCookies() async {
    final source = ref.read(unimiDataSourceProvider);
    try {
      return await source.fetchSessionCookies();
    } on SessionExpiredException {
      final renewed = await ref
          .read(authControllerProvider.notifier)
          .renewSession();
      if (!renewed) rethrow;
      return source.fetchSessionCookies();
    }
  }

  NavigationDecision _onNavigation(NavigationRequest request) {
    final uri = Uri.tryParse(request.url);
    if (uri == null || !request.isMainFrame) return NavigationDecision.navigate;
    if (webDestination(uri) == WebDestination.inApp) {
      return NavigationDecision.navigate;
    }
    final secure = secureAddress(uri);
    if (secure != null && secure != _secured) {
      _secured = secure;
      _controller?.loadRequest(secure);
      return NavigationDecision.prevent;
    }
    ref.read(linkOpenerProvider).open(request.url);
    return NavigationDecision.prevent;
  }

  /// Back goes back in the service's pages first, then closes.
  Future<void> _back() async {
    final controller = _controller;
    if (controller != null && await controller.canGoBack()) {
      await controller.goBack();
    } else if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _back();
    },
    child: AppScaffold(
      header: AppDetailHeader(title: widget.page.title, onBack: _back),
      body: Stack(
        children: [
          if (_controller case final controller?)
            WebViewWidget(controller: controller),
          if (_controller == null || _progress < 1)
            const Center(child: AppSpinner(semanticLabel: 'Caricamento')),
        ],
      ),
    ),
  );
}
