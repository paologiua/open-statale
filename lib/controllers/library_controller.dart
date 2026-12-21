import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:open_statale/controllers/source_loader.dart';
import 'package:open_statale/models/library.dart';
import 'package:open_statale/services/favorite_libraries_store.dart';

part 'library_controller.g.dart';

/// The libraries with their reading rooms and the QR access pass.
@riverpod
Future<LibraryCatalog> libraryCatalog(Ref ref) =>
    loadFromSource(ref, (source) => source.fetchLibraryCatalog());

/// The days with free times for a booking of [duration] in [room].
@riverpod
Future<List<DateTime>> libraryDays(
  Ref ref,
  LibraryRoom room,
  Duration duration,
) => loadFromSource(ref, (source) => source.fetchLibraryDays(room, duration));

/// The times of [day] at which a booking of [duration] in [room] can start.
@riverpod
Future<List<LibrarySlot>> librarySlots(
  Ref ref,
  LibraryRoom room,
  DateTime day,
  Duration duration,
) => loadFromSource(
  ref,
  (source) => source.fetchLibrarySlots(room, day, duration),
);

/// The bookings of the student, newest first.
@riverpod
Future<List<LibraryReservation>> libraryReservations(Ref ref) =>
    loadFromSource(ref, (source) => source.fetchLibraryReservations());

/// [reservation] with its QR code.
@riverpod
Future<LibraryReservation> libraryReservationDetail(
  Ref ref,
  LibraryReservation reservation,
) => reservation.qrCode != null
    ? Future.value(reservation)
    : loadFromSource(
        ref,
        (source) => source.fetchLibraryReservationDetail(reservation),
      );

/// The PDF of [reservation], downloaded while it is shown.
@riverpod
Future<Uint8List> libraryReservationPdf(
  Ref ref,
  LibraryReservation reservation,
) => loadFromSource(
  ref,
  (source) => source.fetchLibraryReservationPdf(reservation),
);

/// What changes bookings: each action refreshes the lists it affects.
/// Kept alive: it holds no state, and an action outlives the widget that
/// started it (Riverpod 3 disposes a provider nobody listens to).
@Riverpod(keepAlive: true)
class LibraryActions extends _$LibraryActions {
  @override
  void build() {}

  Future<LibraryReservation> book(
    LibrarySlot slot, {
    required String recaptchaToken,
  }) async {
    final booking = await loadFromSource(
      ref,
      (source) => source.bookLibrarySeat(slot, recaptchaToken: recaptchaToken),
    );
    _bookingsChanged();
    return booking;
  }

  Future<LibraryReservation> createAccessPass(
    LibraryRoom pass, {
    required String recaptchaToken,
  }) async {
    final booking = await loadFromSource(
      ref,
      (source) =>
          source.createLibraryAccessPass(pass, recaptchaToken: recaptchaToken),
    );
    _bookingsChanged();
    return booking;
  }

  Future<void> cancel(LibraryReservation reservation) async {
    await loadFromSource(
      ref,
      (source) => source.cancelLibraryReservation(reservation),
    );
    _bookingsChanged();
  }

  void _bookingsChanged() {
    ref
      ..invalidate(libraryReservationsProvider)
      ..invalidate(libraryDaysProvider)
      ..invalidate(librarySlotsProvider);
  }
}

/// The libraries the student starred, shown first. They stay on the device
/// after a logout: they are a preference, not personal data.
class FavoriteLibraries extends AsyncNotifier<Set<int>> {
  @override
  Future<Set<int>> build() => ref.read(favoriteLibrariesStoreProvider).load();

  Future<void> toggle(int libraryId) async {
    final current = state.value ?? await future;
    final next = current.contains(libraryId)
        ? ({...current}..remove(libraryId))
        : {...current, libraryId};
    state = AsyncData(next);
    await ref.read(favoriteLibrariesStoreProvider).save(next);
  }
}

final favoriteLibrariesProvider =
    AsyncNotifierProvider<FavoriteLibraries, Set<int>>(FavoriteLibraries.new);
