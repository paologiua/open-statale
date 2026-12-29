import 'package:flutter/widgets.dart';
import 'package:open_statale/models/course_info.dart';
import 'package:flutter_test/flutter_test.dart';

import 'data.dart';
import 'scene.dart';

void main() {
  Future<void> course(S s, CanvasSource src) async {
    await s.open(src);
    await s.tab('Appelli');
    // Not open yet: folded.
    await s.tap('Mostra');
    await s.tap('Ingegneria del software');
    await s.label('Info corso');
    await s.pumpAll();
  }

  scene('course', (s) async {
    await course(s, CanvasSource());
    await s.shot('CorsoPanoramica');
    await s.tab('Programma');
    await s.shot('CorsoProgramma');
    await s.tab('Obiettivi');
    await s.shot('CorsoObiettivi');
  });
  scene('course-year', (s) async {
    await course(s, CanvasSource());
    await s.tap(find.textContaining('2026/27').first);
    await s.shot('CorsoAnno', isTall: false);
  });
  scene('course-missing', (s) async {
    final src = CanvasSource();
    src.teachingCatalog = {
      2026: src.teachingCatalog[2026] ?? const <TeachingHit>[],
    };
    await course(s, src);
    await s.shot('CorsoNonTrovato');
  });
}
