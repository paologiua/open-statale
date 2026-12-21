/// Status lines from the portal home page.
class StudentStatus {
  const StudentStatus({
    this.badge = '',
    this.partTime = '',
    this.hasPendingResults = false,
    this.pendingResults = const [],
  });

  static const empty = StudentStatus();

  /// The "Carta La Statale" sentence, e.g. "Il tuo badge ... è attivo ...".
  final String badge;

  /// The part-time sentence, e.g. "Non risultano iscrizioni a tempo
  /// parziale.".
  final String partTime;

  /// Whether some exam results wait to be accepted or rejected.
  final bool hasPendingResults;

  /// What the portal lists about them, when it can be read.
  final List<String> pendingResults;

  bool? get badgeActive => badge.isEmpty
      ? null
      : RegExp(r'\battiv[oa]\b', caseSensitive: false).hasMatch(badge) &&
            !RegExp(r'\bnon\b', caseSensitive: false).hasMatch(badge);

  bool? get fullTime =>
      partTime.isEmpty ? null : partTime.toLowerCase().contains('non risulta');
}
