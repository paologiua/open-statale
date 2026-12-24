// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'exam_sessions_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The exams of the study plan still to take, with their sessions.

@ProviderFor(planExams)
final planExamsProvider = PlanExamsProvider._();

/// The exams of the study plan still to take, with their sessions.

final class PlanExamsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PlanExam>>,
          List<PlanExam>,
          FutureOr<List<PlanExam>>
        >
    with $FutureModifier<List<PlanExam>>, $FutureProvider<List<PlanExam>> {
  /// The exams of the study plan still to take, with their sessions.
  PlanExamsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'planExamsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$planExamsHash();

  @$internal
  @override
  $FutureProviderElement<List<PlanExam>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PlanExam>> create(Ref ref) {
    return planExams(ref);
  }
}

String _$planExamsHash() => r'011aea049681ea74ee74f7a4684d7539d3db979c';

/// The exams of the degree course not passed yet: in the plan and not.

@ProviderFor(degreeExams)
final degreeExamsProvider = DegreeExamsProvider._();

/// The exams of the degree course not passed yet: in the plan and not.

final class DegreeExamsProvider
    extends
        $FunctionalProvider<
          AsyncValue<({List<PlanExam> others, List<PlanExam> plan})>,
          ({List<PlanExam> others, List<PlanExam> plan}),
          FutureOr<({List<PlanExam> others, List<PlanExam> plan})>
        >
    with
        $FutureModifier<({List<PlanExam> others, List<PlanExam> plan})>,
        $FutureProvider<({List<PlanExam> others, List<PlanExam> plan})> {
  /// The exams of the degree course not passed yet: in the plan and not.
  DegreeExamsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'degreeExamsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$degreeExamsHash();

  @$internal
  @override
  $FutureProviderElement<({List<PlanExam> others, List<PlanExam> plan})>
  $createElement($ProviderPointer pointer) => $FutureProviderElement(pointer);

  @override
  FutureOr<({List<PlanExam> others, List<PlanExam> plan})> create(Ref ref) {
    return degreeExams(ref);
  }
}

String _$degreeExamsHash() => r'930d4c823f4b31cebe75abff0bd3f02a8f8244aa';

/// The sessions of one exam, with registration window, time and place. Kept
/// until the logout once they are whole, so that opening the exam again
/// doesn't ask the site for them.

@ProviderFor(examSessions)
final examSessionsProvider = ExamSessionsFamily._();

/// The sessions of one exam, with registration window, time and place. Kept
/// until the logout once they are whole, so that opening the exam again
/// doesn't ask the site for them.

final class ExamSessionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ExamSession>>,
          List<ExamSession>,
          FutureOr<List<ExamSession>>
        >
    with
        $FutureModifier<List<ExamSession>>,
        $FutureProvider<List<ExamSession>> {
  /// The sessions of one exam, with registration window, time and place. Kept
  /// until the logout once they are whole, so that opening the exam again
  /// doesn't ask the site for them.
  ExamSessionsProvider._({
    required ExamSessionsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'examSessionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$examSessionsHash();

  @override
  String toString() {
    return r'examSessionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<ExamSession>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ExamSession>> create(Ref ref) {
    final argument = this.argument as String;
    return examSessions(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ExamSessionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$examSessionsHash() => r'7d55525288faecd12de92754cf9c0fc27bba379f';

/// The sessions of one exam, with registration window, time and place. Kept
/// until the logout once they are whole, so that opening the exam again
/// doesn't ask the site for them.

final class ExamSessionsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<ExamSession>>, String> {
  ExamSessionsFamily._()
    : super(
        retry: null,
        name: r'examSessionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The sessions of one exam, with registration window, time and place. Kept
  /// until the logout once they are whole, so that opening the exam again
  /// doesn't ask the site for them.

  ExamSessionsProvider call(String examCode) =>
      ExamSessionsProvider._(argument: examCode, from: this);

  @override
  String toString() => r'examSessionsProvider';
}

/// The exam sessions the student has registered for, with their summary.

@ProviderFor(confirmedRegistrations)
final confirmedRegistrationsProvider = ConfirmedRegistrationsProvider._();

/// The exam sessions the student has registered for, with their summary.

final class ConfirmedRegistrationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ConfirmedRegistration>>,
          List<ConfirmedRegistration>,
          FutureOr<List<ConfirmedRegistration>>
        >
    with
        $FutureModifier<List<ConfirmedRegistration>>,
        $FutureProvider<List<ConfirmedRegistration>> {
  /// The exam sessions the student has registered for, with their summary.
  ConfirmedRegistrationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'confirmedRegistrationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$confirmedRegistrationsHash();

  @$internal
  @override
  $FutureProviderElement<List<ConfirmedRegistration>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ConfirmedRegistration>> create(Ref ref) {
    return confirmedRegistrations(ref);
  }
}

String _$confirmedRegistrationsHash() =>
    r'4db9e37a106fbd8a4df722afe9da2a418247cdc4';

/// The published results of the exams and of the intermediate tests.

@ProviderFor(examResults)
final examResultsProvider = ExamResultsProvider._();

/// The published results of the exams and of the intermediate tests.

final class ExamResultsProvider
    extends
        $FunctionalProvider<
          AsyncValue<ExamResults>,
          ExamResults,
          FutureOr<ExamResults>
        >
    with $FutureModifier<ExamResults>, $FutureProvider<ExamResults> {
  /// The published results of the exams and of the intermediate tests.
  ExamResultsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'examResultsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$examResultsHash();

  @$internal
  @override
  $FutureProviderElement<ExamResults> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ExamResults> create(Ref ref) {
    return examResults(ref);
  }
}

String _$examResultsHash() => r'ca69753af2b0f57fb6053a880738c2b9d57683d8';

/// The PDF receipt of a registration, downloaded while it is shown.

@ProviderFor(registrationReceipt)
final registrationReceiptProvider = RegistrationReceiptFamily._();

/// The PDF receipt of a registration, downloaded while it is shown.

final class RegistrationReceiptProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List>,
          Uint8List,
          FutureOr<Uint8List>
        >
    with $FutureModifier<Uint8List>, $FutureProvider<Uint8List> {
  /// The PDF receipt of a registration, downloaded while it is shown.
  RegistrationReceiptProvider._({
    required RegistrationReceiptFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'registrationReceiptProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$registrationReceiptHash();

  @override
  String toString() {
    return r'registrationReceiptProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<Uint8List> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Uint8List> create(Ref ref) {
    final argument = this.argument as (String, String);
    return registrationReceipt(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is RegistrationReceiptProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$registrationReceiptHash() =>
    r'374b6010b032683c06c1189a7c3cb87cd65c25f5';

/// The PDF receipt of a registration, downloaded while it is shown.

final class RegistrationReceiptFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Uint8List>, (String, String)> {
  RegistrationReceiptFamily._()
    : super(
        retry: null,
        name: r'registrationReceiptProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The PDF receipt of a registration, downloaded while it is shown.

  RegistrationReceiptProvider call(String examCode, String date) =>
      RegistrationReceiptProvider._(argument: (examCode, date), from: this);

  @override
  String toString() => r'registrationReceiptProvider';
}
