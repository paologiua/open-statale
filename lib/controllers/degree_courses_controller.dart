import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:open_statale/controllers/source_loader.dart';
import 'package:open_statale/services/degree_course_store.dart';

part 'degree_courses_controller.g.dart';

/// The degree courses of the university by code ("F94" → "Informatica
/// (Classe LM-18)"). Kept once downloaded, also on the device.
@riverpod
Future<Map<String, String>> degreeCourses(Ref ref) async {
  final store = ref.read(degreeCourseStoreProvider);
  final degrees = await loadFromSource(ref, (s) => s.fetchDegreeCourses());
  await store.save(degrees);
  ref.keepAlive();
  return degrees;
}

/// The degree courses by code, from the device when it has all of [codes],
/// else downloaded. Throws if they can't be downloaded.
Future<Map<String, String>> degreeCoursesFor(Ref ref, Set<String> codes) async {
  final saved = await ref.read(degreeCourseStoreProvider).load();
  if (codes.every(saved.containsKey)) return saved;
  // Watched, not read: a provider only read is disposed before it loads.
  return ref.watch(degreeCoursesProvider.future);
}
