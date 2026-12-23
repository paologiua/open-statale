import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'link_opener.g.dart';

/// Opens web links (pages, PDF attachments) outside the app's own screens.
abstract interface class LinkOpener {
  /// Returns false if [url] is not a web or mail link, or could not be opened.
  Future<bool> open(String url);

  /// Shows [query] (a place or address) in the device's maps app. Returns
  /// false if no map could be opened.
  Future<bool> openMap(String query);

  /// Opens the Outlook app when installed, otherwise the mailbox at
  /// [webUrl]. Returns false if neither could be opened.
  Future<bool> openOutlook(String webUrl);
}

/// Opens links in a browser shown over the app (Safari View Controller on
/// iOS, Custom Tabs on Android), falling back to the default browser.
class UrlLauncherLinkOpener implements LinkOpener {
  const UrlLauncherLinkOpener();

  static const _allowedSchemes = {'https', 'http', 'mailto'};

  @override
  Future<bool> open(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || !_allowedSchemes.contains(uri.scheme)) return false;
    try {
      final web = uri.scheme.startsWith('http');
      if (web && await launchUrl(uri, mode: LaunchMode.inAppBrowserView)) {
        return true;
      }
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> openMap(String query) async {
    for (final app in _mapApps(query)) {
      try {
        if (await launchUrl(app, mode: LaunchMode.externalApplication)) {
          return true;
        }
      } catch (_) {
        // Try the next one.
      }
    }
    return open(googleMapsUrl(query));
  }

  /// Microsoft signs in the university's mailboxes by itself, not through
  /// the CAS: only the Outlook app may be already logged in.
  @override
  Future<bool> openOutlook(String webUrl) async {
    try {
      final app = Uri.parse('ms-outlook://');
      if (await launchUrl(app, mode: LaunchMode.externalApplication)) {
        return true;
      }
    } catch (_) {
      // Not installed.
    }
    return open(webUrl);
  }

  /// The maps apps to try, in order. On iOS, Google Maps when installed
  /// (whoever installs it uses it instead of Apple Maps), then Apple Maps;
  /// on Android, the default maps app. The Google Maps web page is the
  /// last resort.
  static List<Uri> _mapApps(String query) {
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        final google = Uri.parse(
          'comgooglemaps://?q=${Uri.encodeQueryComponent(query)}',
        );
        return [
          google,
          Uri.https('maps.apple.com', '/', {'q': query}),
        ];
      case TargetPlatform.android:
        return [Uri.parse('geo:0,0?q=${Uri.encodeQueryComponent(query)}')];
      default:
        return const [];
    }
  }
}

/// The Google Maps web page searching for [query].
String googleMapsUrl(String query) => Uri.https(
  'www.google.com',
  '/maps/search/',
  {'api': '1', 'query': query},
).toString();

@Riverpod(keepAlive: true)
LinkOpener linkOpener(Ref ref) => const UrlLauncherLinkOpener();
