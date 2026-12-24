/// Runs the reader in the browser on the pages that a server has sent.
library;

import 'dart:async';
import 'dart:js_interop';

import 'package:arcane_ui_jaspr/styled.dart';
import 'package:jaspr/client.dart' show Jaspr, runApp;
import 'package:web/web.dart' as web;

import 'arcane_lexicon.dart';
import 'src/transfer.dart';

/// Takes over the page on screen. [site] is the one that the server drew.
void runReader(LexiconSite site) {
  Jaspr.initializeApp();
  final WebLibrary library = WebLibrary(site, web.document);
  runApp(
    StyledApp(
      child: LexiconReader(
        site: site,
        library: library,
        page: library.first,
        onPage: library.describe,
      ),
    ),
    attachTo: '#${TransferIds.reader}',
  );
}

typedef _FoundPage = ({LexiconPage page, String title, List<web.Node> tags});

/// Reads the pages of a site from their addresses.
final class WebLibrary implements LexiconLibrary {
  /// What a page says about itself in its head.
  static const String _headTags =
      'meta[name="description"],link[rel="canonical"],'
      'meta[property^="og:"],meta[name^="twitter:"]';

  final LexiconSite site;
  @override
  final LexiconBook book;

  /// The page that the server has sent.
  late final LexiconPage first;
  final Map<String, _FoundPage> _pages = <String, _FoundPage>{};
  Future<List<SearchEntry>>? _loading;
  List<SearchEntry>? _searchIndex;

  WebLibrary(this.site, web.Document document)
    : book = LexiconBook(decodeNav(_textIn(document, TransferIds.nav))) {
    first = _read(document)!;
  }

  static String _textIn(web.Document document, String id) =>
      document.getElementById(id)?.textContent ?? '';

  LexiconPage? _read(web.Document document) {
    final String? route = document
        .getElementById(TransferIds.page)
        ?.getAttribute(TransferIds.route);
    final LexiconPage? page = route == null
        ? null
        : book.page(route)?.withContent(_textIn(document, TransferIds.page));
    if (page != null) {
      _pages[page.route] = (
        page: page,
        title: document.title,
        tags: <web.Node>[
          for (final web.Element tag in _tagsOf(document)) tag.cloneNode(true),
        ],
      );
    }
    return page;
  }

  @override
  FutureOr<LexiconPage?> page(String route) {
    if (_pages[route]?.page case final LexiconPage page) return page;
    // The browser itself opens what is no page of the site.
    return book.page(route) == null ? null : _fetch(route);
  }

  Future<LexiconPage?> _fetch(String route) async {
    final String? html = await _get(site.addressOf(route));
    if (html == null) return null;
    return _read(web.DOMParser().parseFromString(html.toJS, 'text/html'));
  }

  @override
  FutureOr<List<SearchEntry>> searchIndex() =>
      _searchIndex ?? (_loading ??= _loadIndex());

  Future<List<SearchEntry>> _loadIndex() async {
    final String? json = await _get('${site.basePath}/search-index.json');
    if (json == null) {
      _loading = null;
      return book.searchIndex;
    }
    return _searchIndex = decodeSearchIndex(json);
  }

  /// The text of a file, or null where the site does not give it.
  static Future<String?> _get(String address) async {
    try {
      final web.Response response = await web.window.fetch(address.toJS).toDart;
      return response.ok ? (await response.text().toDart).toDart : null;
    } on Object {
      return null;
    }
  }

  /// Gives the browser tab the title of [page], and the head its description.
  void describe(LexiconPage page) {
    final _FoundPage? found = _pages[page.route];
    if (found == null) return;
    for (final web.Element tag in _tagsOf(web.document)) {
      tag.remove();
    }
    for (final web.Node tag in found.tags) {
      web.document.head!.append(tag);
    }
    web.document.title = found.title;
  }

  static List<web.Element> _tagsOf(web.Document document) {
    final web.NodeList found = document.querySelectorAll(
      'head :is($_headTags)',
    );
    return <web.Element>[
      for (int i = 0; i < found.length; i++) found.item(i)! as web.Element,
    ];
  }
}
