import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:open_statale/data/library/library_json_parser.dart';
import 'package:open_statale/models/library.dart';

import 'library_fixtures.dart';

void main() {
  LibraryCatalog catalog() => LibraryJsonParser.parseCatalog(
    areas: jsonDecode(areasJson),
    roomsByLibrary: roomsByLibrary(),
    shortServices: jsonDecode(shortServicesJson),
    shortAreas: jsonDecode(shortAreasJson),
  );

  LibraryRoom room(int id) => catalog().rooms.firstWhere((r) => r.id == id);

  group('catalog', () {
    test('puts each room in the library that lists it', () {
      const where = {30: 34, 50: 25, 92: 25, 64: 60, 68: 63, 143: 68, 43: 4};
      for (final MapEntry(key: roomId, value: libraryId) in where.entries) {
        expect(room(roomId).libraryId, libraryId, reason: 'room $roomId');
      }
      final bicf = catalog().libraries.firstWhere((l) => l.id == 25);
      expect(bicf.rooms.map((r) => r.libraryName).toSet(), {'Biblioteca BICF'});
    });

    test('lists only libraries with rooms, sorted by name', () {
      final names = catalog().libraries.map((l) => l.name).toList();
      expect(names, [...names]..sort());
      expect(names, isNot(contains('Uffici Direzione SBA - Archivio Tesi')));
      expect(catalog().libraries.every((l) => l.rooms.isNotEmpty), isTrue);
    });

    test('tells booked, free and closed rooms apart', () {
      expect(room(30).access, RoomAccess.booking);
      expect(room(64).access, RoomAccess.booking);
      expect(room(143).access, RoomAccess.free);
      expect(room(50).access, RoomAccess.free);
      expect(room(21).access, RoomAccess.closed);
    });

    test('keeps the Italian notice as text, with its links', () {
      final free = room(143);
      expect(free.description, startsWith('Da giovedì 10/12'));
      expect(free.description, isNot(contains('Starting Thursday')));
      expect(free.description, isNot(contains('<')));
      // The QR pass link is left out: the app generates the pass.
      expect(free.links.any((l) => l.url.contains('servizi_brevi')), isFalse);

      final closed = room(21);
      expect(closed.description, contains('\n'));
      expect(
        closed.links.single.url,
        'https://sba.unimi.it/it/biblioteche/biblioteca-biomedica-di-citta-studi',
      );
    });

    test('reads the booking lengths, shortest first', () {
      expect(room(30).durations.first, const Duration(hours: 1));
      expect(room(30).durations.last, const Duration(hours: 3));
      expect(room(64).seats, 10);
    });

    test('finds the QR access pass', () {
      final pass = catalog().accessPass!;
      expect(pass.id, 176);
      expect(pass.libraryId, 79);
      expect(pass.durations, isEmpty);
    });
  });

  group('schedule', () {
    test('lists the days with free times', () {
      expect(LibraryJsonParser.parseDays(jsonDecode(monthScheduleJson)), [
        DateTime(2026, 12, 18),
        DateTime(2026, 12, 21),
      ]);
      expect(LibraryJsonParser.parseDays(jsonDecode(emptyScheduleJson)), []);
    });

    test('reads the times of a day with their free seats', () {
      final slots = LibraryJsonParser.parseSlots(
        jsonDecode(dayScheduleJson),
        room(64),
      );
      expect(slots.map((s) => s.start.hour * 60 + s.start.minute), [
        540,
        570,
        600,
        960,
      ]);
      expect(slots.first.end, DateTime(2026, 12, 21, 10));
      expect(slots.first.available, 10);
      expect(slots.first.total, 10);
      expect(slots[1].available, 0);
      // Already booked by the user: not bookable again.
      expect(slots[2].available, 0);
      expect(slots.last.available, 3);
      expect(slots.first.room, room(64));
    });
  });

  test('reads a page of bookings and the page count', () {
    final page = LibraryJsonParser.parseReservations(
      jsonDecode(reservationsPage1Json),
    );
    expect(page.lastPage, 2);
    final booking = page.items.single;
    expect(booking.code, '60EA7B');
    expect(booking.roomId, 50);
    expect(booking.roomName, startsWith('BICF- 1° Piano'));
    expect(booking.libraryName, 'Biblioteca BICF');
    expect(booking.seat, 'Posto P1 LM 148');
    expect(booking.repeatId, 3690676);
    expect(booking.end.difference(booking.start), const Duration(minutes: 30));

    final noSeat = LibraryJsonParser.parseReservations(
      jsonDecode(reservationsPage2Json),
    ).items.single;
    expect(noSeat.seat, '');
    expect(noSeat.libraryName, '');
  });

  test('reads a booking just made, with its QR code', () {
    final booking = LibraryJsonParser.parseStored(
      jsonDecode(storeJson),
      room(30),
    );
    expect(booking.code, '7F3A21');
    expect(booking.entryId, 4823771);
    expect(booking.repeatId, 4815533);
    expect(booking.seat, 'Posto 05');
    expect(booking.roomId, 30);
    expect(booking.qrCode!.sublist(1, 4), utf8.encode('PNG'));
  });

  test('reads the entry and QR code of a booking', () {
    final detail = LibraryJsonParser.parseManage(jsonDecode(manageJson));
    expect(detail.entryId, 4823771);
    expect(detail.qrCode, isNotNull);
  });

  test('shows only readable error messages', () {
    expect(
      LibraryJsonParser.parseError({'message': 'Posti esauriti per la fascia'}),
      'Posti esauriti per la fascia',
    );
    expect(LibraryJsonParser.parseError({'message': 'bad_request'}), isNull);
    expect(LibraryJsonParser.parseError('nonsense'), isNull);
  });
}
