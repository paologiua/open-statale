import 'dart:typed_data';
import 'dart:ui';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

part 'file_sharer.g.dart';

/// Hands a file to the system share sheet, where it can be saved to Files,
/// sent or printed. Replaceable in tests.
abstract interface class FileSharer {
  /// [origin] is where the sheet points from on iPad, in global coordinates.
  Future<void> sharePdf(Uint8List bytes, {required String name, Rect? origin});
}

class SharePlusFileSharer implements FileSharer {
  const SharePlusFileSharer();

  @override
  Future<void> sharePdf(
    Uint8List bytes, {
    required String name,
    Rect? origin,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: 'application/pdf', name: name)],
        fileNameOverrides: [name],
        sharePositionOrigin: origin,
      ),
    );
  }
}

@Riverpod(keepAlive: true)
FileSharer fileSharer(Ref ref) => const SharePlusFileSharer();
