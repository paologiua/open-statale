import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/features/web/unimi_web_screen.dart';
import 'package:open_statale/models/unimi_web_page.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Opens the pages of the UniMI services in the app's web view, logged in
/// with the app's session. Replaceable in tests, where there is no web view.
abstract interface class UnimiWebOpener {
  Future<void> open(BuildContext context, UnimiWebPage page);

  /// Forgets every cookie of the web view, at logout.
  Future<void> clearSession();
}

class WebViewUnimiWebOpener implements UnimiWebOpener {
  const WebViewUnimiWebOpener();

  @override
  Future<void> open(BuildContext context, UnimiWebPage page) =>
      Navigator.of(context).push(
        PageRouteBuilder<void>(
          pageBuilder: (_, __, ___) => UnimiWebScreen(page: page),
          transitionsBuilder: (_, animation, __, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      );

  @override
  Future<void> clearSession() async {
    try {
      await WebViewCookieManager().clearCookies();
    } catch (_) {
      // No web view on this platform: nothing to forget.
    }
  }
}

/// Declared by hand, like the reCAPTCHA solver.
final unimiWebOpenerProvider = Provider<UnimiWebOpener>(
  (ref) => const WebViewUnimiWebOpener(),
);
