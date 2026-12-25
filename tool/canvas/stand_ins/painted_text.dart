import 'package:flutter/painting.dart';

/// Set by the export to read the texts drawn by painters.
bool Function(TextPainter, Canvas, Offset)? textHook;

void paintText(TextPainter text, Canvas canvas, Offset offset) {
  if (textHook?.call(text, canvas, offset) ?? false) return;
  text.paint(canvas, offset);
}
