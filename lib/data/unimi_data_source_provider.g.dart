// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'unimi_data_source_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The single place where the data source implementation is chosen.
/// Swap [ScrapingUnimiDataSource] for an API-based one here.

@ProviderFor(unimiDataSource)
final unimiDataSourceProvider = UnimiDataSourceProvider._();

/// The single place where the data source implementation is chosen.
/// Swap [ScrapingUnimiDataSource] for an API-based one here.

final class UnimiDataSourceProvider
    extends
        $FunctionalProvider<UnimiDataSource, UnimiDataSource, UnimiDataSource>
    with $Provider<UnimiDataSource> {
  /// The single place where the data source implementation is chosen.
  /// Swap [ScrapingUnimiDataSource] for an API-based one here.
  UnimiDataSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unimiDataSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unimiDataSourceHash();

  @$internal
  @override
  $ProviderElement<UnimiDataSource> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UnimiDataSource create(Ref ref) {
    return unimiDataSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UnimiDataSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UnimiDataSource>(value),
    );
  }
}

String _$unimiDataSourceHash() => r'755d33020b975247ecaf2e8cae71f4aafe2e177d';
