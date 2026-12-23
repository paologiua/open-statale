import 'package:open_statale/services/link_opener.dart';

/// Records the links the app asks to open, for tests.
class FakeLinkOpener implements LinkOpener {
  FakeLinkOpener({this.succeeds = true});

  /// What [open] returns.
  bool succeeds;
  final opened = <String>[];

  /// Queries passed to [openMap].
  final maps = <String>[];

  @override
  Future<bool> openMap(String query) async {
    maps.add(query);
    return succeeds;
  }

  /// Web addresses passed to [openOutlook].
  final mailboxes = <String>[];

  @override
  Future<bool> openOutlook(String webUrl) async {
    mailboxes.add(webUrl);
    return succeeds;
  }

  @override
  Future<bool> open(String url) async {
    opened.add(url);
    return succeeds;
  }
}
