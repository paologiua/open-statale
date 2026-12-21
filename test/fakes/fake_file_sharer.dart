import 'dart:typed_data';
import 'dart:ui';

import 'package:open_statale/services/file_sharer.dart';

/// Records the files the app asks to share, for tests.
class FakeFileSharer implements FileSharer {
  final shared = <(String, Uint8List)>[];

  @override
  Future<void> sharePdf(
    Uint8List bytes, {
    required String name,
    Rect? origin,
  }) async => shared.add((name, bytes));
}
