import 'dart:convert';

/// The files of a new site.
final class Starter {
  /// The name of the Dart package.
  final String package;

  /// What readers see as the name of the site.
  final String name;
  final String description;

  const Starter({
    required this.package,
    required this.name,
    required this.description,
  });

  /// The text of each file by its path in the folder of the site.
  Map<String, String> get files => <String, String>{
    'pubspec.yaml': _pubspec,
    'jaspr_options.yaml': _jasprOptions,
    '.gitignore': _gitignore,
    'lib/site.dart': _site,
    'lib/main.server.dart': _server,
    'lib/main.client.dart': _client,
    'web/styles.css': _styles,
    'content/index.md': _home,
    'content/guide/_section.json5': _section,
    'content/guide/getting-started.md': _page,
  };

  // Every JSON string is a YAML string as well.
  static String _yaml(String text) => jsonEncode(text);

  static String _dart(String text) {
    final String escaped = text
        .replaceAll(r'\', r'\\')
        .replaceAll("'", r"\'")
        .replaceAll(r'$', r'\$')
        .replaceAll('\n', r'\n')
        .replaceAll('\r', r'\r');
    return "'$escaped'";
  }

  String get _pubspec =>
      '''
name: $package
description: ${_yaml(description)}
version: 0.1.0
publish_to: none

environment:
  sdk: ^3.10.0

dependencies:
  arcane_lexicon: ^5.0.0
  arcane_lexicon_core: ^5.0.0
  arcane_ui: ^0.6.0
  jaspr: ^0.23.5

dev_dependencies:
  build_runner: ^2.15.0
  build_web_compilers: ^4.8.5
  jaspr_builder: ^0.23.5
  jaspr_cli: ^0.23.5
  lints: ^6.1.0

jaspr:
  mode: static
  port: 8081
''';

  static const String _jasprOptions = r'''
targets:
  $default:
    auto_apply_builders: false
    builders:
      jaspr_builder|jaspr_web_builder:
        enabled: true
      jaspr_builder|jaspr_server_builder:
        enabled: true
      jaspr_builder|jaspr_styles_builder:
        enabled: false
      jaspr_builder|jaspr_router_builder:
        enabled: false
''';

  static const String _gitignore = '''
.dart_tool/
build/
pubspec_overrides.yaml
web/search-index.json
''';

  String get _site =>
      '''
import 'package:arcane_lexicon/arcane_lexicon.dart';
import 'package:arcane_ui/arcane_ui.dart';

const LexiconColors _colors = LexiconColors(
  page: Color(0xFFFFFFFF),
  surface: Color(0xFFF3F5F4),
  raised: Color(0xFFE6EAE8),
  line: Color(0xFFDBE0DD),
  lineStrong: Color(0xFFB4BCB8),
  controlLine: Color(0xFF75807B),
  text: Color(0xFF16201C),
  muted: Color(0xFF55615C),
  accent: Color(0xFF0F766E),
  accentText: Color(0xFF0B5F58),
  selection: Color(0xFFB9E2DC),
  success: Color(0xFF1B6B3A),
  warning: Color(0xFF8A5300),
  danger: Color(0xFFB3261E),
);

const List<String> _sans = <String>['system-ui', 'sans-serif'];

/// The server and the browser draw the same site.
final LexiconSite site = LexiconSite(
  name: ${_dart(name)},
  look: LexiconLook(
    colors: _colors,
    fonts: const LexiconFonts(body: _sans, heading: _sans),
    dark: false,
  ),
  basePath: const String.fromEnvironment('BASE_URL'),
);
''';

  String get _server =>
      '''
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
        origin: 'https://example.com',
        description: ${_dart(description)},
        children: <Component>[link(rel: 'stylesheet', href: 'styles.css')],
      ),
    ),
  );
}
''';

  static const String _client = '''
import 'package:arcane_lexicon/client.dart';

import 'site.dart';

void main() => runReader(site);
''';

  static const String _styles = '''
@font-face {
  font-family: 'lucide';
  src: url('packages/arcane_ui_jaspr/fonts/lucide.woff2') format('woff2');
  font-display: block;
}
''';

  String get _home =>
      '''
---
title: ${_yaml(name)}
description: ${_yaml(description)}
---

# $name

Every Markdown file in `content/` is a page. This one is `content/index.md`.

- [Getting started](/guide/getting-started)
''';

  static const String _section = '''
{
  title: 'Guide',
  icon: 'book-open',
  order: 1,
  collapsed: false,
}
''';

  static const String _page = '''
---
title: Getting started
description: Pages, folders and links
icon: rocket
order: 1
---

## Pages

Add a Markdown file to a folder in `content/`. The sidebar lists it under its `title`, sorted by its `order`.

## Folders

A folder is a section of the sidebar. Its `_section.json5` sets the title, the icon and the place among other sections.

## Links

Link to a page by its path without the ending: `[Home](/)`.
''';
}
