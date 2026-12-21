import 'package:open_statale/services/degree_course_store.dart';

class FakeDegreeCourseStore implements DegreeCourseStore {
  FakeDegreeCourseStore([this.degrees = const {}]);

  Map<String, String> degrees;

  @override
  Future<Map<String, String>> load() async => degrees;

  @override
  Future<void> save(Map<String, String> degrees) async =>
      this.degrees = degrees;
}
