// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'library_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The libraries with their reading rooms and the QR access pass.

@ProviderFor(libraryCatalog)
final libraryCatalogProvider = LibraryCatalogProvider._();

/// The libraries with their reading rooms and the QR access pass.

final class LibraryCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<LibraryCatalog>,
          LibraryCatalog,
          FutureOr<LibraryCatalog>
        >
    with $FutureModifier<LibraryCatalog>, $FutureProvider<LibraryCatalog> {
  /// The libraries with their reading rooms and the QR access pass.
  LibraryCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryCatalogProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryCatalogHash();

  @$internal
  @override
  $FutureProviderElement<LibraryCatalog> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<LibraryCatalog> create(Ref ref) {
    return libraryCatalog(ref);
  }
}

String _$libraryCatalogHash() => r'afb8f0a3560e99ebab87015348d970fe27ebeccd';

/// The days with free times for a booking of [duration] in [room].

@ProviderFor(libraryDays)
final libraryDaysProvider = LibraryDaysFamily._();

/// The days with free times for a booking of [duration] in [room].

final class LibraryDaysProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<DateTime>>,
          List<DateTime>,
          FutureOr<List<DateTime>>
        >
    with $FutureModifier<List<DateTime>>, $FutureProvider<List<DateTime>> {
  /// The days with free times for a booking of [duration] in [room].
  LibraryDaysProvider._({
    required LibraryDaysFamily super.from,
    required (LibraryRoom, Duration) super.argument,
  }) : super(
         retry: null,
         name: r'libraryDaysProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$libraryDaysHash();

  @override
  String toString() {
    return r'libraryDaysProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<DateTime>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<DateTime>> create(Ref ref) {
    final argument = this.argument as (LibraryRoom, Duration);
    return libraryDays(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is LibraryDaysProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$libraryDaysHash() => r'06bb35925e560fa8f0a700f995f187c377e88f51';

/// The days with free times for a booking of [duration] in [room].

final class LibraryDaysFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<DateTime>>,
          (LibraryRoom, Duration)
        > {
  LibraryDaysFamily._()
    : super(
        retry: null,
        name: r'libraryDaysProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The days with free times for a booking of [duration] in [room].

  LibraryDaysProvider call(LibraryRoom room, Duration duration) =>
      LibraryDaysProvider._(argument: (room, duration), from: this);

  @override
  String toString() => r'libraryDaysProvider';
}

/// The times of [day] at which a booking of [duration] in [room] can start.

@ProviderFor(librarySlots)
final librarySlotsProvider = LibrarySlotsFamily._();

/// The times of [day] at which a booking of [duration] in [room] can start.

final class LibrarySlotsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LibrarySlot>>,
          List<LibrarySlot>,
          FutureOr<List<LibrarySlot>>
        >
    with
        $FutureModifier<List<LibrarySlot>>,
        $FutureProvider<List<LibrarySlot>> {
  /// The times of [day] at which a booking of [duration] in [room] can start.
  LibrarySlotsProvider._({
    required LibrarySlotsFamily super.from,
    required (LibraryRoom, DateTime, Duration) super.argument,
  }) : super(
         retry: null,
         name: r'librarySlotsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$librarySlotsHash();

  @override
  String toString() {
    return r'librarySlotsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<LibrarySlot>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<LibrarySlot>> create(Ref ref) {
    final argument = this.argument as (LibraryRoom, DateTime, Duration);
    return librarySlots(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is LibrarySlotsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$librarySlotsHash() => r'55ae27ec7ddf5e1c6a7bebf2c02d6aad68e6fce9';

/// The times of [day] at which a booking of [duration] in [room] can start.

final class LibrarySlotsFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<LibrarySlot>>,
          (LibraryRoom, DateTime, Duration)
        > {
  LibrarySlotsFamily._()
    : super(
        retry: null,
        name: r'librarySlotsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The times of [day] at which a booking of [duration] in [room] can start.

  LibrarySlotsProvider call(
    LibraryRoom room,
    DateTime day,
    Duration duration,
  ) => LibrarySlotsProvider._(argument: (room, day, duration), from: this);

  @override
  String toString() => r'librarySlotsProvider';
}

/// The bookings of the student, newest first.

@ProviderFor(libraryReservations)
final libraryReservationsProvider = LibraryReservationsProvider._();

/// The bookings of the student, newest first.

final class LibraryReservationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LibraryReservation>>,
          List<LibraryReservation>,
          FutureOr<List<LibraryReservation>>
        >
    with
        $FutureModifier<List<LibraryReservation>>,
        $FutureProvider<List<LibraryReservation>> {
  /// The bookings of the student, newest first.
  LibraryReservationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryReservationsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryReservationsHash();

  @$internal
  @override
  $FutureProviderElement<List<LibraryReservation>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<LibraryReservation>> create(Ref ref) {
    return libraryReservations(ref);
  }
}

String _$libraryReservationsHash() =>
    r'd0f8f6b278b683bc1170370c45420d2f993df22c';

/// [reservation] with its QR code.

@ProviderFor(libraryReservationDetail)
final libraryReservationDetailProvider = LibraryReservationDetailFamily._();

/// [reservation] with its QR code.

final class LibraryReservationDetailProvider
    extends
        $FunctionalProvider<
          AsyncValue<LibraryReservation>,
          LibraryReservation,
          FutureOr<LibraryReservation>
        >
    with
        $FutureModifier<LibraryReservation>,
        $FutureProvider<LibraryReservation> {
  /// [reservation] with its QR code.
  LibraryReservationDetailProvider._({
    required LibraryReservationDetailFamily super.from,
    required LibraryReservation super.argument,
  }) : super(
         retry: null,
         name: r'libraryReservationDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$libraryReservationDetailHash();

  @override
  String toString() {
    return r'libraryReservationDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<LibraryReservation> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<LibraryReservation> create(Ref ref) {
    final argument = this.argument as LibraryReservation;
    return libraryReservationDetail(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LibraryReservationDetailProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$libraryReservationDetailHash() =>
    r'8a1eacd459ab2ca54f64b73e1239ad0f47a3a7df';

/// [reservation] with its QR code.

final class LibraryReservationDetailFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<LibraryReservation>,
          LibraryReservation
        > {
  LibraryReservationDetailFamily._()
    : super(
        retry: null,
        name: r'libraryReservationDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// [reservation] with its QR code.

  LibraryReservationDetailProvider call(LibraryReservation reservation) =>
      LibraryReservationDetailProvider._(argument: reservation, from: this);

  @override
  String toString() => r'libraryReservationDetailProvider';
}

/// The PDF of [reservation], downloaded while it is shown.

@ProviderFor(libraryReservationPdf)
final libraryReservationPdfProvider = LibraryReservationPdfFamily._();

/// The PDF of [reservation], downloaded while it is shown.

final class LibraryReservationPdfProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List>,
          Uint8List,
          FutureOr<Uint8List>
        >
    with $FutureModifier<Uint8List>, $FutureProvider<Uint8List> {
  /// The PDF of [reservation], downloaded while it is shown.
  LibraryReservationPdfProvider._({
    required LibraryReservationPdfFamily super.from,
    required LibraryReservation super.argument,
  }) : super(
         retry: null,
         name: r'libraryReservationPdfProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$libraryReservationPdfHash();

  @override
  String toString() {
    return r'libraryReservationPdfProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Uint8List> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Uint8List> create(Ref ref) {
    final argument = this.argument as LibraryReservation;
    return libraryReservationPdf(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LibraryReservationPdfProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$libraryReservationPdfHash() =>
    r'178a17b2bdc809bb6f19429b6f65e0ef49228470';

/// The PDF of [reservation], downloaded while it is shown.

final class LibraryReservationPdfFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Uint8List>, LibraryReservation> {
  LibraryReservationPdfFamily._()
    : super(
        retry: null,
        name: r'libraryReservationPdfProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The PDF of [reservation], downloaded while it is shown.

  LibraryReservationPdfProvider call(LibraryReservation reservation) =>
      LibraryReservationPdfProvider._(argument: reservation, from: this);

  @override
  String toString() => r'libraryReservationPdfProvider';
}

/// What changes bookings: each action refreshes the lists it affects.
/// Kept alive: it holds no state, and an action outlives the widget that
/// started it (Riverpod 3 disposes a provider nobody listens to).

@ProviderFor(LibraryActions)
final libraryActionsProvider = LibraryActionsProvider._();

/// What changes bookings: each action refreshes the lists it affects.
/// Kept alive: it holds no state, and an action outlives the widget that
/// started it (Riverpod 3 disposes a provider nobody listens to).
final class LibraryActionsProvider
    extends $NotifierProvider<LibraryActions, void> {
  /// What changes bookings: each action refreshes the lists it affects.
  /// Kept alive: it holds no state, and an action outlives the widget that
  /// started it (Riverpod 3 disposes a provider nobody listens to).
  LibraryActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'libraryActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$libraryActionsHash();

  @$internal
  @override
  LibraryActions create() => LibraryActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$libraryActionsHash() => r'646b145c318b80eb638c2be9fc6dd03312057cd8';

/// What changes bookings: each action refreshes the lists it affects.
/// Kept alive: it holds no state, and an action outlives the widget that
/// started it (Riverpod 3 disposes a provider nobody listens to).

abstract class _$LibraryActions extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
