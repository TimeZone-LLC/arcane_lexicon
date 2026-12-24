import 'dart:io';

import 'package:arcane_lexicon/server.dart';
import 'package:arcane_lexicon_core/compiler.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

import 'site.dart';

void main() {
  Jaspr.initializeApp();
  runApp(
    LexiconPages(
      site: site,
      book: compileBook(Directory('content')),
      head: const SiteHead(
        origin: 'https://timezone-llc.github.io',
        description: 'Documentation websites from Markdown files.',
        themeColor: '#FBF9F4',
        children: <Component>[link(rel: 'stylesheet', href: 'styles.css')],
      ),
    ),
  );
}
