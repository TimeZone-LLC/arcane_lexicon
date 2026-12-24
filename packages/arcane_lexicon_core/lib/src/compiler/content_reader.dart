import 'dart:io';

import 'package:json5/json5.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import '../book.dart';
import '../model/block.dart';
import '../model/page.dart';
import '../navigation.dart';
import 'block_builder.dart';
import 'encoder.dart';
import 'icon_names.dart';
import 'text_rules.dart';

/// Compiles a directory of Markdown pages.
///
/// Folders become sections, configured by `_section.json5` or
/// `_section.yaml`. Pages and sections are ordered by their `order`, then by
/// title. Pages with `draft: true` or `hidden: true`, sections with
/// `ignore: true`, and sections without published pages are left out.
/// [rootTitle] is the sidebar heading above the pages outside of any section.
///
/// Throws a [FormatException] that names the file for content it cannot read.
LexiconBook compileBook(Directory content, {String? rootTitle}) {
  if (!content.existsSync()) {
    throw FileSystemException('Missing content directory', content.path);
  }
  final _Folder root = _Reader(content.path).readFolder(content, '');
  final LexiconBook book = LexiconBook(
    NavTree(title: rootTitle, pages: root.pages, sections: root.sections),
  );
  if (book.pages.isEmpty) {
    throw FormatException('No published pages in ${content.path}');
  }
  return book;
}

typedef _Metadata = Map<String, Object?>;

typedef _Folder = ({List<LexiconPage> pages, List<NavSection> sections});

typedef _Ordered<T> = ({int order, String title, T value});

class _Reader {
  final String rootPath;
  final Map<String, String> _sources = <String, String>{};

  _Reader(this.rootPath);

  /// [route] is empty for the content directory itself.
  _Folder readFolder(Directory folder, String route) {
    final List<_Ordered<LexiconPage>> pages = <_Ordered<LexiconPage>>[];
    final List<_Ordered<NavSection>> sections = <_Ordered<NavSection>>[];
    final List<FileSystemEntity> entries = folder.listSync(followLinks: false)
      ..sort(
        (FileSystemEntity a, FileSystemEntity b) => a.path.compareTo(b.path),
      );
    for (final FileSystemEntity entry in entries) {
      final String name = p.basename(entry.path);
      switch (entry) {
        case File() when name.endsWith('.md') && !name.startsWith('_'):
          final _Ordered<LexiconPage>? page = _readPage(entry, route);
          if (page != null) pages.add(page);
        case Directory() when !name.startsWith('.'):
          final _Ordered<NavSection>? section = _readSection(
            entry,
            '$route/$name',
          );
          if (section != null) sections.add(section);
        default:
          continue;
      }
    }
    return (pages: _inOrder(pages), sections: _inOrder(sections));
  }

  _Ordered<NavSection>? _readSection(Directory folder, String route) {
    final _Metadata data = _sectionMetadata(folder);
    if (data['ignore'] == true) return null;
    final _Folder content = readFolder(folder, route);
    if (content.pages.isEmpty && content.sections.isEmpty) return null;
    final String title =
        _text(data['title']) ?? titleFromSlug(p.basename(folder.path));
    return (
      order: _order(data),
      title: title,
      value: NavSection(
        route: route,
        title: title,
        icon: _text(data['icon']),
        collapsed: data['collapsed'] != false,
        pages: content.pages,
        sections: content.sections,
      ),
    );
  }

  _Ordered<LexiconPage>? _readPage(File file, String folderRoute) {
    final String source = p.posix.joinAll(
      p.split(p.relative(file.path, from: rootPath)),
    );
    final (_Metadata data, String body) = _splitFrontmatter(
      file.readAsStringSync().replaceAll('\r\n', '\n'),
      file.path,
    );
    if (data['draft'] == true || data['hidden'] == true) return null;

    final String slug = p.basenameWithoutExtension(file.path);
    final bool isIndex = slug == 'index';
    final String folderPath = folderRoute.isEmpty ? '/' : folderRoute;
    final String route = isIndex ? folderPath : '$folderRoute/$slug';
    final String? other = _sources[route];
    if (other != null) {
      throw FormatException('$source: $other already has the route $route');
    }
    _sources[route] = source;

    final List<Block> blocks = _named(source, () => parseBlocks(body));
    final String title =
        _text(data['title']) ??
        _firstTitle(blocks) ??
        titleFromSlug(isIndex ? p.basename(file.parent.path) : slug);
    return (
      order: _order(data),
      title: title,
      value: LexiconPage(
        route: route,
        title: title,
        description: _text(data['description']),
        icon: _text(data['icon']),
        author: _text(data['author']),
        date: _text(data['date']),
        updated: _text(data['updated']),
        component: _text(data['component']),
        tags: _tags(data['tags']),
        isIndex: isIndex,
        landing: route == '/' || _isLanding(data['landing']),
        pageNav: _boolean(data['pageNav']),
        readingTime: readingTimeOf(body),
        excerpt: excerptOf(body),
        content: encodeBlocks(blocks),
      ),
    );
  }
}

List<T> _inOrder<T>(List<_Ordered<T>> entries) {
  entries.sort((_Ordered<T> a, _Ordered<T> b) {
    final int byOrder = a.order.compareTo(b.order);
    return byOrder != 0
        ? byOrder
        : a.title.toLowerCase().compareTo(b.title.toLowerCase());
  });
  return entries.map((_Ordered<T> entry) => entry.value).toList();
}

String? _firstTitle(List<Block> blocks) => blocks
    .whereType<HeadingBlock>()
    .where((HeadingBlock heading) => heading.level == 1)
    .map((HeadingBlock heading) => _text(heading.text))
    .firstOrNull;

T _named<T>(String source, T Function() read) {
  try {
    return read();
  } on Exception catch (error) {
    final Object reason = error is FormatException && error.source == null
        ? error.message
        : error;
    throw FormatException('$source: $reason');
  }
}

final RegExp _delimiter = RegExp(r'^---[ \t]*$', multiLine: true);

(_Metadata, String) _splitFrontmatter(String text, String path) {
  final Match? opening = _delimiter.matchAsPrefix(text);
  if (opening == null) return (const <String, Object?>{}, text);
  final Match? closing = _delimiter.allMatches(text, opening.end).firstOrNull;
  if (closing == null) throw FormatException('$path: Unclosed frontmatter');
  return (
    _metadata(path, text.substring(opening.end, closing.start), loadYaml),
    text.substring(closing.end),
  );
}

_Metadata _sectionMetadata(Directory folder) {
  const Map<String, Object? Function(String)> parsers =
      <String, Object? Function(String)>{
        '_section.json5': _parseJson5,
        '_section.yaml': loadYaml,
      };
  for (final MapEntry<String, Object? Function(String)> entry
      in parsers.entries) {
    final File file = File(p.join(folder.path, entry.key));
    if (file.existsSync()) {
      return _metadata(file.path, file.readAsStringSync(), entry.value);
    }
  }
  return const <String, Object?>{};
}

Object? _parseJson5(String source) => JSON5.parse(source) as Object?;

_Metadata _metadata(
  String path,
  String source,
  Object? Function(String source) parse,
) => _named(path, () {
  final Object? value = parse(source);
  if (value == null) return const <String, Object?>{};
  if (value is Map && value.keys.every((Object? key) => key is String)) {
    return <String, Object?>{
      ...Map<String, Object?>.from(value),
      if (_text(value['icon']) case final String name) 'icon': iconNamed(name),
    };
  }
  throw const FormatException('Expected a map with string keys');
});

int _order(_Metadata data) => int.tryParse('${data['order']}') ?? 999;

String? _text(Object? value) {
  final String text = value?.toString().trim() ?? '';
  return text.isEmpty ? null : text;
}

List<String> _tags(Object? value) => switch (value) {
  final List<Object?> list => <String>[for (final Object? tag in list) '$tag'],
  final String text => <String>[
    for (final String tag in text.split(','))
      if (tag.trim().isNotEmpty) tag.trim(),
  ],
  _ => const <String>[],
};

bool _isLanding(Object? value) =>
    value == true ||
    value is String &&
        const <String>{
          'true',
          'yes',
          'landing',
        }.contains(value.trim().toLowerCase());

bool? _boolean(Object? value) => switch (value) {
  final bool flag => flag,
  final String text => switch (text.trim().toLowerCase()) {
    'true' => true,
    'false' => false,
    _ => null,
  },
  _ => null,
};
