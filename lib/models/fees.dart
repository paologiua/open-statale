/// One line of the tuition fees table.
class Fee {
  const Fee({
    required this.reason,
    required this.installment,
    required this.due,
    required this.paid,
    required this.toPay,
    this.paymentDate = '',
  });

  /// E.g. "CONTRIB. REGIONE LOMBARDIA".
  final String reason;
  final String installment;

  /// Amounts in euro.
  final double due;
  final double paid;
  final double toPay;

  /// dd-MM-yyyy, empty while unpaid.
  final String paymentDate;

  bool get isPaid => toPay <= 0;
}

/// Tuition fees of the current academic year.
class Fees {
  const Fees({
    this.academicYear = '',
    this.items = const [],
    this.messages = const [],
    this.available = true,
  });

  static const empty = Fees();

  /// The portal didn't show them: there may be some to pay.
  static const unavailable = Fees(available: false);

  final bool available;

  /// E.g. "2026 - 2027".
  final String academicYear;
  final List<Fee> items;

  /// Notes from the office, e.g. when the next installment can be paid.
  final List<String> messages;

  double get toPay => items.fold(0, (sum, fee) => sum + fee.toPay);

  /// The first "scadenza dd/MM/yyyy" mentioned in [messages], if any.
  String get nextDeadline {
    for (final message in messages) {
      final match = RegExp(
        r'scadenza\D{0,20}(\d{2}/\d{2}/\d{4})',
        caseSensitive: false,
      ).firstMatch(message);
      if (match != null) return match.group(1)!;
    }
    return '';
  }
}
