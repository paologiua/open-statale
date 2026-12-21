// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'events_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The labs, seminars and other events of the registration service.

@ProviderFor(events)
final eventsProvider = EventsProvider._();

/// The labs, seminars and other events of the registration service.

final class EventsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<UniEvent>>,
          List<UniEvent>,
          FutureOr<List<UniEvent>>
        >
    with $FutureModifier<List<UniEvent>>, $FutureProvider<List<UniEvent>> {
  /// The labs, seminars and other events of the registration service.
  EventsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'eventsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$eventsHash();

  @$internal
  @override
  $FutureProviderElement<List<UniEvent>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<UniEvent>> create(Ref ref) {
    return events(ref);
  }
}

String _$eventsHash() => r'f79a9c4a1d4a8d0e19f30d4c3fb78ca1e26aad75';
