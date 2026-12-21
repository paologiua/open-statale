/// Whether a student can register for an event on a given day.
enum RegistrationStatus { upcoming, open, closed }

/// A lab, seminar or other activity, as listed by the registration service.
class UniEvent {
  const UniEvent({
    required this.title,
    this.date = '',
    this.registrationFrom = '',
    this.registrationTo = '',
    this.available = true,
  });

  final String title;

  /// "dd/MM/yyyy HH:mm", as shown by the service.
  final String date;

  /// The registration period, dd/MM/yyyy.
  final String registrationFrom;
  final String registrationTo;

  /// Whether the student may register: the service lists events of other
  /// degree courses too, with the button disabled.
  final bool available;

  /// Null when the registration period is missing or unreadable. The first
  /// and last day are included.
  RegistrationStatus? registrationStatus({DateTime? today}) {
    final from = _parseDate(registrationFrom);
    final to = _parseDate(registrationTo);
    if (from == null || to == null) return null;
    final now = today ?? DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    if (day.isBefore(from)) return RegistrationStatus.upcoming;
    if (day.isAfter(to)) return RegistrationStatus.closed;
    return RegistrationStatus.open;
  }

  static DateTime? _parseDate(String text) {
    final match = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$').firstMatch(text);
    if (match == null) return null;
    return DateTime(
      int.parse(match.group(3)!),
      int.parse(match.group(2)!),
      int.parse(match.group(1)!),
    );
  }
}
