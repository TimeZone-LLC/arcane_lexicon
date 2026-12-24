import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:arcane_lexicon/arcane_lexicon.dart';
import 'package:arcane_lexicon/client.dart';
import 'package:arcane_ui_jaspr/styled.dart';
import 'package:jaspr/client.dart';
import 'package:stream_channel/stream_channel.dart';
import 'package:test/test.dart';
import 'package:web/web.dart' as web;

import 'live_reader.dart';
import 'sample_site.dart';

/// The pages of the sample site as its server draws them.
final class SiteServer {
  final StreamChannel<Object?> _channel = spawnHybridUri(
    'support/site_server.dart',
  );
  late final StreamIterator<Object?> _answers = StreamIterator<Object?>(
    _channel.stream,
  );
  final Map<String, String> _pages = <String, String>{};

  /// The page at [route], or one with [markdown] on a site without others.
  Future<String> page(
    String route, {
    String basePath = '',
    String? markdown,
  }) async {
    final String name = '$basePath $route $markdown';
    if (_pages[name] case final String page) return page;
    _channel.sink.add(<String?>[basePath, route, markdown]);
    await _answers.moveNext();
    return _pages[name] = _answers.current! as String;
  }
}

/// Puts [html] on screen at [address], as if the browser had loaded it.
void receive(String html, String address) {
  freshVisit(address);
  final web.Document sent = web.DOMParser().parseFromString(
    html.toJS,
    'text/html',
  );
  final String titleBefore = web.document.title;
  web.document.title = sent.title;
  const String tags = 'head > :is(meta, link[rel="canonical"])';
  final web.NodeList head = sent.querySelectorAll(tags);
  for (int i = 0; i < head.length; i++) {
    web.document.head!.append(web.document.importNode(head.item(i)!, true));
  }
  final web.HTMLElement body = web.document.body!;
  final web.NodeList parts = sent.body!.childNodes;
  for (int i = 0; i < parts.length; i++) {
    final web.Node part = parts.item(i)!;
    if (part.isA<web.HTMLScriptElement>() &&
        !(part as web.HTMLScriptElement).hasAttribute('type')) {
      // A script from a parser of its own would not run.
      body.append(web.HTMLScriptElement()..text = part.text);
    } else {
      body.append(web.document.importNode(part, true));
    }
  }
  addTearDown(() {
    web.document.title = titleBefore;
    body.replaceChildren(<web.Node>[].toJS);
    for (final String rest in <String>[tags, 'head > style']) {
      final web.NodeList found = web.document.querySelectorAll(rest);
      for (int i = 0; i < found.length; i++) {
        (found.item(i)! as web.Element).remove();
      }
    }
  });
}

/// Starts the reader on the page that [receive] has put on screen, like
/// `runReader` does. The test can end this one.
WebLibrary start({String basePath = ''}) {
  final LexiconSite site = sampleSite(basePath: basePath);
  final WebLibrary library = WebLibrary(site, web.document);
  final ClientAppBinding app = runApp(
    StyledApp(
      child: LexiconReader(
        site: site,
        library: library,
        page: library.first,
        onPage: library.describe,
      ),
    ),
    attachTo: '#reader',
  );
  addTearDown(app.detachRootComponent);
  return library;
}

/// Answers what the page fetches with [files]. The result lists what it has
/// asked for, the newest last.
List<String> network(Map<String, String> files) {
  final List<String> asked = <String>[];
  final JSAny? before = globalContext['fetch'];
  addTearDown(() => globalContext['fetch'] = before);
  globalContext['fetch'] = ((String address) {
    asked.add(address);
    final String? file = files[address];
    return Future<web.Response>.value(
      web.Response(
        (file ?? 'Page not found').toJS,
        web.ResponseInit(status: file == null ? 404 : 200),
      ),
    ).toJS;
  }).toJS;
  return asked;
}

/// Takes the network away.
void offline() {
  final JSAny? before = globalContext['fetch'];
  addTearDown(() => globalContext['fetch'] = before);
  globalContext['fetch'] = ((String _) => Future<web.Response>.error(
    'offline',
  ).toJS).toJS;
}

/// What a page says about itself in its head.
Map<String, String> headTags() {
  final web.NodeList found = web.document.querySelectorAll(
    'head > :is(meta[name], meta[property], link[rel="canonical"])',
  );
  final Map<String, String> tags = <String, String>{
    'title': web.document.title,
  };
  for (int i = 0; i < found.length; i++) {
    final web.Element tag = found.item(i)! as web.Element;
    final String name =
        tag.getAttribute('name') ??
        tag.getAttribute('property') ??
        tag.getAttribute('rel')!;
    expect(tags, isNot(contains(name)), reason: 'one $name is enough');
    tags[name] = tag.getAttribute('content') ?? tag.getAttribute('href')!;
  }
  return tags;
}
