import 'package:flutter/widgets.dart';
import 'package:open_statale/models/unimi_web_page.dart';
import 'package:open_statale/services/unimi_web_opener.dart';

/// Records the pages the app opens in its web view, for tests.
class FakeUnimiWebOpener implements UnimiWebOpener {
  final opened = <UnimiWebPage>[];
  int cleared = 0;

  @override
  Future<void> open(BuildContext context, UnimiWebPage page) async =>
      opened.add(page);

  @override
  Future<void> clearSession() async => cleared++;
}
