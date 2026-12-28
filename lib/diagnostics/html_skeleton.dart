import 'package:beautiful_soup_dart/beautiful_soup.dart';

import 'diagnostics_log.dart';

/// The tags of [html], one per line and indented by depth, with only their
/// id and classes: no text, no links, no form values. It shows how a page
/// is built, to see what changed when it no longer reads, without anything
/// of the student in it. At most [maxLength] characters.
///
/// Runs of siblings that look the same are written once, with how many
/// there are ("tr ×12").
String htmlSkeleton(String html, {int maxDepth = 14, int maxLength = 4000}) {
  final root = BeautifulSoup(html).body;
  if (root == null) return '';
  final out = StringBuffer();
  void visit(Bs4Element element, int depth) {
    if (out.length > maxLength || depth > maxDepth) return;
    final children = [
      for (final child in element.children)
        if (!_skipped.contains(child.name)) child,
    ];
    for (var i = 0; i < children.length; i++) {
      final child = children[i];
      final label = _label(child);
      var same = 1;
      while (i + same < children.length &&
          _label(children[i + same]) == label) {
        same++;
      }
      out.writeln('${'  ' * depth}$label${same > 1 ? ' ×$same' : ''}');
      visit(child, depth + 1);
      i += same - 1;
    }
  }

  visit(root, 0);
  final text = out.toString();
  return text.length > maxLength ? '${text.substring(0, maxLength)}…' : text;
}

const _skipped = {'script', 'style', 'svg', 'noscript', 'template', 'br'};

String _label(Bs4Element element) {
  final id = element.id.trim();
  final classes = element.className
      .split(RegExp(r'\s+'))
      .where((c) => c.isNotEmpty)
      .take(3);
  // Ids and classes made from data (a student number, a row id) go too.
  return sanitize(
    [
      element.name ?? '?',
      if (id.isNotEmpty) '#$id',
      for (final c in classes) '.$c',
    ].join(),
  );
}
