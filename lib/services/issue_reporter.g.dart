// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'issue_reporter.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(issueReporter)
final issueReporterProvider = IssueReporterProvider._();

final class IssueReporterProvider
    extends $FunctionalProvider<IssueReporter, IssueReporter, IssueReporter>
    with $Provider<IssueReporter> {
  IssueReporterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'issueReporterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$issueReporterHash();

  @$internal
  @override
  $ProviderElement<IssueReporter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  IssueReporter create(Ref ref) {
    return issueReporter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IssueReporter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IssueReporter>(value),
    );
  }
}

String _$issueReporterHash() => r'1dd29dbe62e8d59bcfa0be4defb69a6306b818e8';

@ProviderFor(currentAppInfo)
final currentAppInfoProvider = CurrentAppInfoProvider._();

final class CurrentAppInfoProvider
    extends $FunctionalProvider<AsyncValue<AppInfo>, AppInfo, FutureOr<AppInfo>>
    with $FutureModifier<AppInfo>, $FutureProvider<AppInfo> {
  CurrentAppInfoProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentAppInfoProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentAppInfoHash();

  @$internal
  @override
  $FutureProviderElement<AppInfo> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<AppInfo> create(Ref ref) {
    return currentAppInfo(ref);
  }
}

String _$currentAppInfoHash() => r'0d20433ea0db1353e11077e13ea13ff5456a77c8';
