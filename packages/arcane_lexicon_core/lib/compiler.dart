/// File-based build tools. Import arcane_lexicon_core.dart in the application.
library;

import 'dart:convert';
import 'dart:io';

import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:json5/json5.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

/// Compile each directory into a separate namespace, in map iteration order.
/// Indexes come first, then pages and subsections ordered by metadata and title.
LexiconBook compileBook(Map<String, Directory> sources) {
  final pages = <LexiconPage>[];
  for (final entry in sources.entries) {
    final name = entry.key;
    if (!RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(name)) {
      throw FormatException('Invalid collection name "$name"');
    }
    final directory = entry.value;
    if (!directory.existsSync()) {
      throw FileSystemException('Missing content directory', directory.path);
    }
    final title = switch (name) {
      'jaspr' => 'Arcane Jaspr',
      'lexicon' => 'Arcane Lexicon',
      _ => _label(name),
    };
    pages.addAll(_readSection(directory, name, title).pages);
  }
  if (pages.isEmpty) throw const FormatException('No visible Markdown pages.');
  final ids = <String>{};
  for (final page in pages) {
    if (!ids.add(page.id)) {
      throw FormatException('Duplicate page ID: ${page.id}');
    }
  }
  return LexiconBook(pages);
}

typedef _Metadata = Map<String, Object?>;
typedef _Group = ({
  int order,
  String title,
  String id,
  List<LexiconPage> pages,
});

String _label(String slug) => slug
    .split(RegExp(r'[-_ ]+'))
    .where((word) => word.isNotEmpty)
    .map((word) => word[0].toUpperCase() + word.substring(1))
    .join(' ');

_Metadata _parse(String input, String path, {bool json5 = false}) {
  try {
    final Object? value = json5 ? JSON5.parse(input) : loadYaml(input);
    if (value == null) return {};
    if (value is Map && value.keys.every((key) => key is String)) {
      return Map<String, Object?>.from(value);
    }
    throw const FormatException('Expected a map with string keys');
  } on Exception catch (error) {
    throw FormatException('$path: $error');
  }
}

_Metadata _sectionMetadata(Directory dir) {
  for (final ext in ['json5', 'yaml', 'yml']) {
    final file = File(p.join(dir.path, '_section.$ext'));
    if (file.existsSync()) {
      return _parse(file.readAsStringSync(), file.path, json5: ext == 'json5');
    }
  }
  return {};
}

int _order(_Metadata data) => int.tryParse(data['order'].toString()) ?? 999;

String? _text(Object? value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

_Group _readSection(Directory dir, String id, String fallback) {
  final meta = _sectionMetadata(dir);
  final title = _text(meta['title']) ?? fallback;
  final pages = <LexiconPage>[];
  final section = (order: _order(meta), title: title, id: id, pages: pages);
  if (meta['ignore'] == true) return section;
  final files = <_Group>[];
  final children = <_Group>[];
  for (final entity in dir.listSync(followLinks: false)) {
    final name = p.basename(entity.path);
    if (name.startsWith('.')) continue;
    if (entity is Directory) {
      children.add(_readSection(entity, '$id/$name', _label(name)));
    } else if (entity is File &&
        name.endsWith('.md') &&
        !name.startsWith('_')) {
      final slug = p.basenameWithoutExtension(name);
      final item = _readPage(entity, id, title, slug);
      if (item == null) continue;
      if (slug == 'index') {
        pages.addAll(item.pages);
      } else {
        files.add(item);
      }
    }
  }
  int compare(_Group a, _Group b) {
    final order = a.order.compareTo(b.order);
    if (order != 0) return order;
    final byTitle = a.title.toLowerCase().compareTo(b.title.toLowerCase());
    return byTitle == 0 ? a.id.compareTo(b.id) : byTitle;
  }

  files.sort(compare);
  children.sort(compare);
  for (final group in [...files, ...children]) {
    pages.addAll(group.pages);
  }
  return section;
}

final _delimiter = RegExp(r'^---[ \t]*$', multiLine: true);
final _heading = RegExp(r'^#\s+(.+)$', multiLine: true);

_Group? _readPage(File file, String parent, String section, String slug) {
  var body = file.readAsStringSync().replaceAll('\r\n', '\n');
  _Metadata data = {};
  final first = _delimiter.matchAsPrefix(body);
  if (first != null) {
    final end = _delimiter.allMatches(body, first.end).firstOrNull;
    if (end == null) {
      throw FormatException('${file.path}: Unclosed frontmatter');
    }
    data = _parse(body.substring(first.end, end.start), file.path);
    body = body.substring(end.end);
    if (body.startsWith('\n')) body = body.substring(1);
  }
  if (data['draft'] == true || data['hidden'] == true || body.trim().isEmpty) {
    return null;
  }
  final index = slug == 'index';
  final id = index ? parent : '$parent/$slug';
  final title =
      _text(data['title']) ??
      _text(_heading.firstMatch(body)?.group(1)) ??
      (index ? section : _label(slug));
  final tags = data['tags'];
  final page = LexiconPage(
    id: id,
    title: title,
    section: section,
    body: body,
    description: _text(data['description']) ?? '',
    author: _text(data['author']),
    date: _text(data['date']),
    component: _text(data['component']),
    icon: _text(data['icon']),
    tags: tags is List
        ? List.unmodifiable(tags.map((tag) => tag.toString()))
        : const [],
    isIndex: index,
  );
  return (order: _order(data), title: title, id: id, pages: [page]);
}

// A JSON string is a valid Dart double-quoted literal after escaping '$'.
String _literal(String text) => jsonEncode(text).replaceAll(r'$', r'\$');

/// Emit importable Dart source, without timestamps or local file paths.
String generateBook(LexiconBook book) {
  final output = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND')
    ..writeln()
    ..writeln("import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';")
    ..writeln()
    ..writeln('// dart format off')
    ..writeln('final LexiconBook book = LexiconBook(const [');
  for (final page in book.pages) {
    void field(String key, String value) =>
        output.writeln('    $key: ${_literal(value)},');
    output.writeln('  LexiconPage(');
    field('id', page.id);
    field('title', page.title);
    field('description', page.description);
    if (page.author case final String value) field('author', value);
    if (page.date case final String value) field('date', value);
    field('section', page.section);
    if (page.component case final String value) field('component', value);
    if (page.icon case final String value) field('icon', value);
    if (page.isIndex) output.writeln('    isIndex: true,');
    if (page.tags.isNotEmpty) {
      output.writeln('    tags: [${page.tags.map(_literal).join(', ')}],');
    }
    field('body', page.body);
    output.writeln('  ),');
  }
  output.writeln(']);');
  return output.toString();
}
