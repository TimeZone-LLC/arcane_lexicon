import 'dart:convert';

import '../book.dart';
import '../model/page.dart';
import '../navigation.dart';

/// Writes [book] as a Dart library with one `book` variable. The text depends
/// on the content alone, without timestamps or local paths.
String generateBook(LexiconBook book) {
  final _Writer writer = _Writer()
    ..line('// GENERATED CODE - DO NOT MODIFY BY HAND')
    ..line()
    ..line("import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';")
    ..line()
    ..line('// dart format off')
    ..open('final LexiconBook book = LexiconBook(NavTree(')
    ..field('title', book.nav.title)
    ..pages(book.nav.pages)
    ..sections(book.nav.sections)
    ..close('));');
  return writer.finish();
}

/// A JSON string is a Dart string literal once `$` is escaped.
String _literal(String text) => jsonEncode(text).replaceAll(r'$', r'\$');

class _Writer {
  final StringBuffer _output = StringBuffer();
  int _depth = 0;

  String finish() => _output.toString();

  void line([String text = '']) =>
      _output.writeln(text.isEmpty ? '' : '${'  ' * _depth}$text');

  void open(String text) {
    line(text);
    _depth++;
  }

  void close(String text) {
    _depth--;
    line(text);
  }

  void field(String name, String? value) {
    if (value != null) line('$name: ${_literal(value)},');
  }

  void pages(List<LexiconPage> pages) {
    if (pages.isEmpty) return;
    open('pages: <LexiconPage>[');
    pages.forEach(_page);
    close('],');
  }

  void sections(List<NavSection> sections) {
    if (sections.isEmpty) return;
    open('sections: <NavSection>[');
    sections.forEach(_section);
    close('],');
  }

  void _section(NavSection section) {
    open('NavSection(');
    field('route', section.route);
    field('title', section.title);
    field('icon', section.icon);
    if (!section.collapsed) line('collapsed: false,');
    pages(section.pages);
    sections(section.sections);
    close('),');
  }

  void _page(LexiconPage page) {
    open('LexiconPage(');
    field('route', page.route);
    field('title', page.title);
    field('description', page.description);
    field('icon', page.icon);
    field('author', page.author);
    field('date', page.date);
    field('updated', page.updated);
    field('component', page.component);
    if (page.tags.isNotEmpty) {
      line('tags: <String>[${page.tags.map(_literal).join(', ')}],');
    }
    if (page.isIndex) line('isIndex: true,');
    if (page.landing) line('landing: true,');
    if (page.pageNav case final bool pageNav) line('pageNav: $pageNav,');
    line('readingTime: ${page.readingTime},');
    field('excerpt', page.excerpt);
    field('content', page.content);
    close('),');
  }
}
