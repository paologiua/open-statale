// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'degree_courses_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The degree courses of the university by code ("F94" → "Informatica
/// (Classe LM-18)"). Kept once downloaded, also on the device.

@ProviderFor(degreeCourses)
final degreeCoursesProvider = DegreeCoursesProvider._();

/// The degree courses of the university by code ("F94" → "Informatica
/// (Classe LM-18)"). Kept once downloaded, also on the device.

final class DegreeCoursesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, String>>,
          Map<String, String>,
          FutureOr<Map<String, String>>
        >
    with
        $FutureModifier<Map<String, String>>,
        $FutureProvider<Map<String, String>> {
  /// The degree courses of the university by code ("F94" → "Informatica
  /// (Classe LM-18)"). Kept once downloaded, also on the device.
  DegreeCoursesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'degreeCoursesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$degreeCoursesHash();

  @$internal
  @override
  $FutureProviderElement<Map<String, String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Map<String, String>> create(Ref ref) {
    return degreeCourses(ref);
  }
}

String _$degreeCoursesHash() => r'6cf981399d7523cfca31d545d087b89c4c128be5';
