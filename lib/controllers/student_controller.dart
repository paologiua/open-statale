import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/controllers/source_loader.dart';
import 'package:open_statale/models/student_data.dart';

part 'student_controller.g.dart';

/// The logged-in student's data. Reloads when the session changes.
@Riverpod(keepAlive: true)
class StudentController extends _$StudentController {
  @override
  Future<StudentData> build() async {
    final loggedIn = ref.watch(
      authControllerProvider.select(
        (auth) => auth.value == AuthStatus.loggedIn,
      ),
    );
    if (!loggedIn) throw const SessionExpiredException();

    return loadFromSource(ref, (source) => source.fetchStudentData());
  }

  /// Downloads the data again (pull-to-refresh).
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}
