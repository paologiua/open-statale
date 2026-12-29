/// Status lines from the portal home page.
class StudentStatus {
  const StudentStatus({
    this.badge = '',
    this.partTime = '',
    this.pendingResults = const [],
  });

  static const empty = StudentStatus();

  /// The "Carta La Statale" sentence, e.g. "Il tuo badge ... è attivo ...".
  final String badge;

  /// The part-time sentence, e.g. "Non risultano iscrizioni a tempo
  /// parziale.".
  final String partTime;

  /// The exam results that wait to be accepted or rejected, as the portal
  /// lists them.
  final List<String> pendingResults;

  bool? get badgeActive => badge.isEmpty
      ? null
      : RegExp(r'\battiv[oa]\b', caseSensitive: false).hasMatch(badge) &&
            !RegExp(r'\bnon\b', caseSensitive: false).hasMatch(badge);

  bool? get fullTime =>
      partTime.isEmpty ? null : partTime.toLowerCase().contains('non risulta');
}
