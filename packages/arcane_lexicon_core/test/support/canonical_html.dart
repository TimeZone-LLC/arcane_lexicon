import 'package:html/dom.dart';
import 'package:html/parser.dart';

/// Reduces HTML to what a reader gets: one line per tag or text run, without
/// classes, wrappers, icons and heading anchors, and with whitespace collapsed
/// the way a browser collapses it.
String canonicalHtml(String source) {
  final _Canonicalizer output = _Canonicalizer();
  // Removed before parsing, since a link inside a linked card would make the
  // parser close the card.
  final String text = source.replaceAll(_headingAnchor, '');
  output.visitAll(parseFragment(text).nodes);
  return output.finish();
}

final RegExp _headingAnchor = RegExp('<a class="kb-heading-anchor"[^>]*>#</a>');

final RegExp _alertClass = RegExp(
  r'^(?:markdown-alert|kb-callout)-(note|tip|important|warning|caution|title)$',
);

const Map<String, String> _synonyms = <String, String>{
  'b': 'strong',
  'i': 'em',
  's': 'del',
  'strike': 'del',
};

const Set<String> _lineTags = <String>{
  'a',
  'abbr',
  'code',
  'del',
  'em',
  'kbd',
  'mark',
  'my-tag',
  'badge',
  'small',
  'strong',
  'sub',
  'sup',
  'u',
};

const Set<String> _keptAttributes = <String>{
  'align',
  'alt',
  'checked',
  'color',
  'height',
  'href',
  'id',
  'open',
  'server',
  'src',
  'start',
  'title',
  'width',
};

class _Canonicalizer {
  final List<String> _lines = <String>[];
  final StringBuffer _text = StringBuffer();
  bool _afterSpace = true;

  String finish() {
    _endLine();
    return _lines.join('\n');
  }

  void visitAll(List<Node> nodes) => nodes.forEach(_visit);

  void _visit(Node node) {
    if (node is Text) {
      _addText(node.text);
    } else if (node is Element) {
      _visitElement(node);
    }
  }

  void _addText(String source) {
    String text = source.replaceAll(RegExp(r'[ \t\n\r\f]+'), ' ');
    if (_afterSpace && text.startsWith(' ')) text = text.substring(1);
    if (text.isEmpty) return;
    _afterSpace = text.endsWith(' ');
    _text.write(text);
  }

  /// Writes pending text. The final space survives only before more text.
  void _flushText() {
    if (_text.isEmpty) return;
    _lines.add('"$_text"');
    _text.clear();
  }

  void _endLine() {
    _flushText();
    if (_afterSpace) {
      for (int index = _lines.length - 1; index >= 0; index--) {
        final String line = _lines[index];
        if (line.startsWith('"')) {
          final String trimmed = line.endsWith(' "')
              ? '${line.substring(0, line.length - 2)}"'
              : line;
          if (trimmed == '""') {
            _lines.removeAt(index);
          } else {
            _lines[index] = trimmed;
          }
          break;
        }
        if (!_isLineMarker(line)) break;
      }
    }
    _afterSpace = true;
  }

  bool _isLineMarker(String line) =>
      _lineTags.contains(RegExp(r'^</?([\w-]+)').firstMatch(line)?.group(1));

  void _visitElement(Element element) {
    final Set<String> classes = element.classes;
    final String tag = element.localName!;
    if (tag == 'svg' ||
        tag == 'button' ||
        tag == 'i' && element.attributes.containsKey('style') ||
        classes.contains('kb-color-swatch')) {
      return;
    }
    if (tag == 'pre') return _visitCode(element);
    if (tag == 'br' || tag == 'hr') {
      _endLine();
      _lines.add('<$tag>');
      return;
    }
    if (tag == 'input') {
      // Loose task items hold their checkbox in the first paragraph.
      final bool inParagraph = _lines.lastOrNull == '<p>';
      _lines.insert(
        _lines.length - (inParagraph ? 1 : 0),
        _opening(element, tag),
      );
      return;
    }
    if (tag == 'img') {
      _flushText();
      _lines.add(_opening(element, tag));
      _afterSpace = false;
      return;
    }
    if (tag == 'span' && !element.attributes.containsKey('id') ||
        element.parent?.classes.contains('kb-badge') == true && tag == 'p' ||
        classes.contains('kb-badge') ||
        classes.contains('kb-inline-icon')) {
      return visitAll(element.nodes);
    }
    final bool line =
        _lineTags.contains(_synonyms[tag] ?? tag) &&
        element.querySelector('div, p, ul, ol') == null;
    if (line) {
      _flushText();
    } else {
      _endLine();
    }
    final bool wrapper = _isWrapper(element, tag, classes);
    final String name = _nameOf(element, tag, classes);
    if (!wrapper) _lines.add(_opening(element, name));
    final int start = _lines.length;
    visitAll(element.nodes);
    if (line) {
      _flushText();
    } else {
      _endLine();
    }
    if (wrapper) return;
    if (name == 'p' && _lines.length == start) {
      _lines.removeLast();
    } else {
      _lines.add('</$name>');
    }
  }

  bool _isWrapper(Element element, String tag, Set<String> classes) =>
      !classes.any(_alertClass.hasMatch) &&
      switch (tag) {
        'div' =>
          element.parent?.classes.contains('tabs') == true ||
              classes.any(
                (String name) =>
                    name.startsWith('kb-') ||
                    name.startsWith('tab') ||
                    name.startsWith('arcane-'),
              ),
        'p' =>
          element.text.trim().isEmpty &&
              element.children.length == 1 &&
              element.children.single.localName == 'img',
        _ => false,
      };

  String _nameOf(Element element, String tag, Set<String> classes) {
    for (final String name in classes) {
      final RegExpMatch? alert = _alertClass.firstMatch(name);
      if (alert != null) return 'alert-${alert.group(1)}';
    }
    return _synonyms[tag] ?? tag;
  }

  String _opening(Element element, String name) {
    final StringBuffer line = StringBuffer('<$name');
    final Map<String, String> attributes = <String, String>{
      for (final MapEntry<Object, String> entry in element.attributes.entries)
        if (_keptAttributes.contains(entry.key)) '${entry.key}': entry.value,
    };
    // An empty cell shows no alignment, and 4.0.0 only marks filled ones.
    if (element.text.trim().isEmpty && name == 'td') attributes.remove('align');
    if (name == 'input') attributes['checked'] ??= 'false';
    for (final String key in attributes.keys.toList()..sort()) {
      line.write(' $key=${attributes[key]}');
    }
    line.write('>');
    return '$line';
  }

  void _visitCode(Element pre) {
    _endLine();
    final String language = pre.children.isEmpty
        ? ''
        : pre.children.first.classes
              .where((String name) => name.startsWith('language-'))
              .join();
    _lines
      ..add('<pre $language>')
      ..add(pre.text.trimRight())
      ..add('</pre>');
  }
}
