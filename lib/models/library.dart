import 'dart:typed_data';

import 'package:open_statale/models/rome_time.dart';
import 'package:open_statale/models/notice.dart';

/// How a reading room can be used today, as its description on the booking
/// portal says.
enum RoomAccess {
  /// A seat must be booked.
  booking,

  /// Free access with the Carta La Statale or a QR access pass: no booking.
  free,

  /// Closed, for example for works.
  closed,
}

/// The libraries and their reading rooms on prenotabiblio.sba.unimi.it,
/// with the service that issues the QR access pass.
class LibraryCatalog {
  const LibraryCatalog({required this.libraries, this.accessPass});

  /// Sorted by name, each with at least one room.
  final List<Library> libraries;

  /// "Accesso tramite QR Code", null if the portal doesn't offer it.
  final LibraryRoom? accessPass;

  Iterable<LibraryRoom> get rooms => libraries.expand((l) => l.rooms);
}

/// A library ("area" on the portal).
class Library {
  const Library({
    required this.id,
    required this.name,
    this.address = '',
    this.rooms = const [],
  });

  final int id;
  final String name;
  final String address;

  /// Sorted by name.
  final List<LibraryRoom> rooms;

  Library withRooms(List<LibraryRoom> rooms) =>
      Library(id: id, name: name, address: address, rooms: rooms);
}

/// A reading room or other bookable service ("servizio" on the portal).
class LibraryRoom {
  const LibraryRoom({
    required this.id,
    required this.name,
    this.libraryId,
    this.libraryName = '',
    this.description = '',
    this.links = const [],
    this.durations = const [],
    this.seats = 0,
    this.access = RoomAccess.booking,
  });

  final int id;
  final String name;

  /// The library it is in, as the portal lists it.
  final int? libraryId;
  final String libraryName;

  /// Plain text of the notice of the room, "" if there is none.
  final String description;

  /// Links of the notice, such as the page of the library.
  final List<NoticeLink> links;

  /// The lengths a booking can have, shortest first. Empty for the access
  /// pass, which lasts until closing time.
  final List<Duration> durations;

  final int seats;
  final RoomAccess access;

  bool get canBook => access == RoomAccess.booking;

  LibraryRoom inLibrary(Library library) => LibraryRoom(
    id: id,
    name: name,
    libraryId: library.id,
    libraryName: library.name,
    description: description,
    links: links,
    durations: durations,
    seats: seats,
    access: access,
  );

  @override
  bool operator ==(Object other) =>
      other is LibraryRoom && other.id == id && other.libraryId == libraryId;

  @override
  int get hashCode => Object.hash(id, libraryId);
}

/// A time at which a seat of [room] can be booked.
class LibrarySlot {
  const LibrarySlot({
    required this.room,
    required this.start,
    required this.end,
    this.available = 0,
    this.total = 0,
  });

  final LibraryRoom room;
  final DateTime start;
  final DateTime end;

  /// Free seats out of [total].
  final int available;
  final int total;

  Duration get duration => end.difference(start);

  @override
  bool operator ==(Object other) =>
      other is LibrarySlot &&
      other.room == room &&
      other.start == start &&
      other.end == end;

  @override
  int get hashCode => Object.hash(room, start, end);
}

/// A booking of the student: a seat in a room, or a QR access pass.
class LibraryReservation {
  const LibraryReservation({
    required this.code,
    required this.start,
    required this.end,
    this.roomId,
    this.roomName = '',
    this.libraryName = '',
    this.seat = '',
    this.status = '',
    this.repeatId,
    this.entryId,
    this.qrCode,
  });

  /// The booking code shown under the QR code, such as "EA3A76".
  final String code;
  final DateTime start;
  final DateTime end;
  final int? roomId;
  final String roomName;
  final String libraryName;

  /// The seat assigned, such as "Posto 12". "" if there is none.
  final String seat;

  /// As the portal writes it: "CONFERMATA"...
  final String status;

  /// Needed for the calendar file.
  final int? repeatId;

  /// Needed for the PDF: known right after booking, loaded otherwise.
  final int? entryId;

  /// PNG of the QR code to show at the entrance, when already loaded.
  final Uint8List? qrCode;

  /// [now] is the clock in Rome, like [end].
  bool isOver({DateTime? now}) => !end.isAfter(now ?? romeNow());

  LibraryReservation withDetail({int? entryId, Uint8List? qrCode}) =>
      LibraryReservation(
        code: code,
        start: start,
        end: end,
        roomId: roomId,
        roomName: roomName,
        libraryName: libraryName,
        seat: seat,
        status: status,
        repeatId: repeatId,
        entryId: entryId ?? this.entryId,
        qrCode: qrCode ?? this.qrCode,
      );

  @override
  bool operator ==(Object other) =>
      other is LibraryReservation && other.code == code;

  @override
  int get hashCode => code.hashCode;
}
