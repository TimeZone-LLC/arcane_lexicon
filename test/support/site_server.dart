import 'dart:async';

import 'package:arcane_lexicon/arcane_lexicon.dart';
import 'package:arcane_lexicon/server.dart';
import 'package:jaspr/server.dart';
import 'package:stream_channel/stream_channel.dart';

import 'sample_site.dart';

/// Answers a folder and an address in it with the page that a server sends.
/// With Markdown behind them, that is the only page of the site.
void hybridMain(StreamChannel<Object?> channel) {
  Jaspr.initializeApp();
  channel.stream.listen((Object? message) async {
    final List<Object?> request = message! as List<Object?>;
    final String basePath = request[0]! as String;
    final String route = request[1]! as String;
    final String? markdown = request[2] as String?;
    final Handler handler = ServerApp.createTestHandler(
      (Request _, FutureOr<Response> Function(SetupFunction) render) => render(
        (ServerAppBinding server) => server
          ..initializeOptions(Jaspr.options)
          ..attachRootComponent(
            LexiconPages(
              site: sampleSite(basePath: basePath),
              book: markdown == null
                  ? sampleBook()
                  : LexiconBook(
                      NavTree(
                        pages: <LexiconPage>[
                          samplePage(route, 'Hives', markdown),
                        ],
                      ),
                    ),
              head: const SiteHead(
                origin: 'https://hive.example.com',
                description: 'How to keep bees.',
                themeColor: '#ffaa00',
              ),
            ),
          ),
      ),
      fileHandler: (Request _) => Response.notFound(''),
    );
    final Response response = await handler(
      Request('GET', Uri.parse('http://hive.test$route')),
    );
    channel.sink.add(await response.readAsString());
  });
}
