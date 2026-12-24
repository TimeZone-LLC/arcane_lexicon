import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';

import 'block_html.dart';
import 'canonical_html.dart';

/// Everything a reader sees on one page, as lines of text per area.
typedef SiteView = Map<String, List<String>>;

SiteView viewOfBook(LexiconBook book, LexiconPage page) {
  final ({LexiconPage? previous, LexiconPage? next}) neighbors = book.neighbors(
    page,
  );
  return <String, List<String>>{
    'header': <String>[
      if (page.showsHeader) ...<String>[page.title, ?page.description],
    ],
    'details': <String>[
      if (!page.landing) ...<String>[
        '${page.readingTime} min read',
        ?page.author,
        ?page.date,
      ],
    ],
    'article': canonicalHtml(blocksToHtml(page.blocks, book: book)).split('\n'),
    'contents': <String>[
      for (final ContentsEntry entry in page.contents) ...<String>[
        '${entry.title} #${entry.id}',
        for (final ContentsEntry child in entry.children)
          '  ${child.title} #${child.id}',
      ],
    ],
    'breadcrumbs': <String>[
      for (final Breadcrumb crumb in book.breadcrumbs(page))
        '${crumb.label} ${crumb.route ?? ''}'.trimRight(),
    ],
    'neighbors': <String>[
      if (page.showsPageNav()) ...<String>[
        if (neighbors.previous case final LexiconPage page)
          'previous ${page.title} ${page.route}',
        if (neighbors.next case final LexiconPage page)
          'next ${page.title} ${page.route}',
      ],
    ],
    'sidebar': _sidebarOfBook(book, page),
  };
}

List<String> _sidebarOfBook(LexiconBook book, LexiconPage current) {
  String line(LexiconPage page, String label, String? semanticLabel) =>
      _link(label, page.route, semanticLabel, page == current);

  List<String> section(NavSection value) => <String>[
    '${value.isOpenFor(current.route) ? 'open' : 'closed'} ${value.title}',
    for (final LexiconPage page in value.pages)
      '  ${line(page, value.labelOf(page), value.semanticLabelOf(page))}',
    for (final NavSection nested in value.sections)
      ...section(nested).map((String text) => '  $text'),
  ];

  return <String>[
    if (book.nav.title case final String title) 'heading $title',
    for (final LexiconPage page in book.nav.pages)
      line(page, book.nav.labelOf(page), null),
    for (final NavSection value in book.nav.sections) ...section(value),
  ];
}

String _link(String label, String route, String? semantic, bool current) =>
    <String>[
      label,
      route,
      if (semantic != null) '"$semantic"',
      if (current) 'current',
    ].join(' ');
