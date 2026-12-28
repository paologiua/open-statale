import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:open_statale/data/unimi_data_source_provider.dart';
import 'package:open_statale/design_system/design_system.dart';
import 'package:open_statale/features/library/library_screen.dart';
import 'package:open_statale/models/library.dart';
import 'package:open_statale/routes.dart';
import 'package:open_statale/services/favorite_libraries_store.dart';

import '../fakes/fake_favorite_libraries_store.dart';
import '../fakes/fake_unimi_data_source.dart';

/// Its bookings come when [bookings] completes.
class _SlowBookings extends FakeUnimiDataSource {
  _SlowBookings() : super(hasSavedSession: true);

  final bookings = Completer<List<LibraryReservation>>();

  @override
  Future<List<LibraryReservation>> fetchLibraryReservations() =>
      bookings.future;
}

void main() {
  Future<void> openRooms(
    WidgetTester tester,
    FakeUnimiDataSource source,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          unimiDataSourceProvider.overrideWithValue(source),
          favoriteLibrariesStoreProvider.overrideWithValue(
            FakeFavoriteLibrariesStore(),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.materialLight,
          builder: (_, child) => FTheme(data: AppTheme.forLight, child: child!),
          routes: routes,
          home: const LibraryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sale'));
    await tester.pumpAndSettle();
  }

  testWidgets('says so when the portal lists no rooms', (tester) async {
    final source = FakeUnimiDataSource(hasSavedSession: true)
      ..libraryCatalog = const LibraryCatalog(libraries: []);
    await openRooms(tester, source);

    expect(find.byType(EmptyState), findsOneWidget);
    expect(find.text('Nessuna sala'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the bookings come in once loaded, not with their skeleton', (
    tester,
  ) async {
    final source = _SlowBookings();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          unimiDataSourceProvider.overrideWithValue(source),
          favoriteLibrariesStoreProvider.overrideWithValue(
            FakeFavoriteLibrariesStore(),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.materialLight,
          builder: (_, child) => FTheme(data: AppTheme.forLight, child: child!),
          home: const LibraryScreen(),
        ),
      ),
    );
    // The skeleton never settles.
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('In programma'), findsNothing);

    source.bookings.complete(const []);
    await tester.pump();
    await tester.pump();
    double opacity() => tester
        .widget<FadeTransition>(
          find
              .ancestor(
                of: find.text('In programma'),
                matching: find.byType(FadeTransition),
              )
              .first,
        )
        .opacity
        .value;
    expect(opacity(), lessThan(0.5));
    await tester.pumpAndSettle();
    expect(opacity(), 1);
  });

  testWidgets('shows the rooms when there are some', (tester) async {
    await openRooms(tester, FakeUnimiDataSource(hasSavedSession: true));

    expect(find.byType(EmptyState), findsNothing);
    expect(find.text(sampleBookableRoom.name), findsOneWidget);
  });
}
