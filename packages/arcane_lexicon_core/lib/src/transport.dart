import 'dart:convert';

import 'model/page.dart';
import 'navigation.dart';
import 'search.dart';

/// Writes [nav] as compact JSON with the details of every page, but without
/// their content and excerpts. Default values are left out.
String encodeNav(NavTree nav) => jsonEncode(<String, Object?>{
  't': ?nav.title,
  ..._folder(nav.pages, nav.sections),
});

/// Reads the tree that [encodeNav] wrote. Its pages have no blocks until
/// [LexiconPage.withContent] adds them.
NavTree decodeNav(String json) {
  final Map<String, Object?> source = jsonDecode(json) as Map<String, Object?>;
  return NavTree(
    title: source['t'] as String?,
    pages: _readPages(source),
    sections: _readSections(source),
  );
}

Map<String, Object?> _folder(
  List<LexiconPage> pages,
  List<NavSection> sections,
) => <String, Object?>{
  if (pages.isNotEmpty) 'p': pages.map(_page).toList(),
  if (sections.isNotEmpty) 's': sections.map(_section).toList(),
};

Map<String, Object?> _section(NavSection section) => <String, Object?>{
  'r': section.route,
  't': section.title,
  'i': ?section.icon,
  if (!section.collapsed) 'o': 1,
  ..._folder(section.pages, section.sections),
};

Map<String, Object?> _page(LexiconPage page) => <String, Object?>{
  'r': page.route,
  't': page.title,
  'd': ?page.description,
  'i': ?page.icon,
  'a': ?page.author,
  'e': ?page.date,
  'u': ?page.updated,
  'c': ?page.component,
  if (page.tags.isNotEmpty) 'g': page.tags,
  if (page.isIndex) 'x': 1,
  if (page.landing) 'l': 1,
  if (page.pageNav case final bool pageNav) 'n': pageNav ? 1 : 0,
  if (page.readingTime != 1) 'm': page.readingTime,
};

List<Map<String, Object?>> _objects(Object? source) =>
    ((source ?? const <Object?>[]) as List<Object?>)
        .cast<Map<String, Object?>>();

List<NavSection> _readSections(Map<String, Object?> source) => <NavSection>[
  for (final Map<String, Object?> section in _objects(source['s']))
    NavSection(
      route: section['r']! as String,
      title: section['t']! as String,
      icon: section['i'] as String?,
      collapsed: section['o'] != 1,
      pages: _readPages(section),
      sections: _readSections(section),
    ),
];

List<LexiconPage> _readPages(Map<String, Object?> source) => <LexiconPage>[
  for (final Map<String, Object?> page in _objects(source['p']))
    LexiconPage(
      route: page['r']! as String,
      title: page['t']! as String,
      description: page['d'] as String?,
      icon: page['i'] as String?,
      author: page['a'] as String?,
      date: page['e'] as String?,
      updated: page['u'] as String?,
      component: page['c'] as String?,
      tags: ((page['g'] ?? const <Object?>[]) as List<Object?>).cast<String>(),
      isIndex: page['x'] == 1,
      landing: page['l'] == 1,
      pageNav: page['n'] == null ? null : page['n'] == 1,
      readingTime: page['m'] as int? ?? 1,
    ),
];

/// Writes the search index file of a site.
String encodeSearchIndex(List<SearchEntry> entries) =>
    jsonEncode(<String, Object?>{
      'version': 1,
      'count': entries.length,
      'entries': <Map<String, Object?>>[
        for (final SearchEntry entry in entries)
          <String, Object?>{
            'title': entry.title,
            'path': entry.route,
            'category': entry.category,
            'description': ?entry.description,
            'excerpt': ?entry.excerpt,
          },
      ],
    });

/// Reads a search index file. Unknown keys are ignored.
List<SearchEntry> decodeSearchIndex(String json) => <SearchEntry>[
  for (final Map<String, Object?> entry in _objects(
    (jsonDecode(json) as Map<String, Object?>)['entries'],
  ))
    SearchEntry(
      title: entry['title']! as String,
      route: entry['path']! as String,
      category: entry['category']! as String,
      description: entry['description'] as String?,
      excerpt: entry['excerpt'] as String?,
    ),
];
