// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'student_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The logged-in student's data. Reloads when the session changes.

@ProviderFor(StudentController)
final studentControllerProvider = StudentControllerProvider._();

/// The logged-in student's data. Reloads when the session changes.
final class StudentControllerProvider
    extends $AsyncNotifierProvider<StudentController, StudentData> {
  /// The logged-in student's data. Reloads when the session changes.
  StudentControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'studentControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$studentControllerHash();

  @$internal
  @override
  StudentController create() => StudentController();
}

String _$studentControllerHash() => r'c5672aaf950643f861755c7187f8ff8969b05d21';

/// The logged-in student's data. Reloads when the session changes.

abstract class _$StudentController extends $AsyncNotifier<StudentData> {
  FutureOr<StudentData> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<StudentData>, StudentData>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<StudentData>, StudentData>,
              AsyncValue<StudentData>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
