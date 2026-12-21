/// A link found in a notice: an attachment (often a PDF) or a web page.
class NoticeLink {
  const NoticeLink({required this.label, required this.url});

  final String label;

  /// Absolute URL.
  final String url;

  bool get isPdf =>
      Uri.tryParse(url)?.path.toLowerCase().endsWith('.pdf') ?? false;
}

/// A notice for enrolled students ("Avvisi").
class Notice {
  const Notice({
    required this.title,
    this.body = '',
    this.url = '',
    this.date = '',
    this.links = const [],
  });

  final String title;
  final String body;

  /// Its own page on www.unimi.it, empty if there is none.
  final String url;

  /// dd/MM/yyyy, empty if the notice has no date.
  final String date;

  /// Attachments and links shown with the notice.
  final List<NoticeLink> links;

  /// Whether the detail page has more than the summary.
  bool get hasDetail => url.isNotEmpty || links.isNotEmpty;
}

/// The full text of a notice, from its page on www.unimi.it.
class NoticeDetail {
  const NoticeDetail({
    required this.title,
    this.date = '',
    this.paragraphs = const [],
    this.links = const [],
  });

  final String title;

  /// As written on the page, e.g. "Venerdì, 4 Dicembre, 2026".
  final String date;
  final List<String> paragraphs;

  /// Links in the text and attached documents.
  final List<NoticeLink> links;
}
