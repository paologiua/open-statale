import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_statale/controllers/auth_controller.dart';
import 'package:open_statale/data/unimi_data_source.dart';
import 'package:open_statale/diagnostics/diagnostics_log.dart';
import 'package:open_statale/controllers/source_loader.dart';
import 'package:open_statale/models/profile_data.dart';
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
    final log = DiagnosticsLog.shared;
    if (!loggedIn) {
      log.personal = const [];
      throw const SessionExpiredException();
    }

    final data = await loadFromSource(
      ref,
      (source) => source.fetchStudentData(),
    );
    log.personal = personalStrings(data.profile);
    return data;
  }

  /// Downloads the data again (pull-to-refresh).
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }
}

/// What of [profile] must never be in a problem report: the name, word by
/// word, the student number, the mail, the addresses and the phone numbers.
/// Tax codes and long numbers are found anyway.
List<String> personalStrings(ProfileData profile) => [
  profile.name,
  ...profile.name.split(RegExp(r'\s+')),
  profile.serialNumber,
  profile.email,
  profile.residence,
  profile.domicile,
  profile.residencePhoneNumber,
  profile.domicilePhoneNumber,
  profile.mobilePhoneNumber,
];
