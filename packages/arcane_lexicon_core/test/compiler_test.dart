import 'dart:convert';
import 'dart:io';

import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_lexicon_core/compiler.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'support/content_folder.dart';

LexiconBook _compile(Map<String, String> files, {String? rootTitle}) =>
    compileBook(writeContent(files), rootTitle: rootTitle);

List<String> _routes(LexiconBook book) =>
    book.pages.map((LexiconPage page) => page.route).toList();

Matcher _failsWith(String text) => throwsA(
  isA<FormatException>().having(
    (FormatException error) => error.message,
    'message',
    contains(text),
  ),
);

void main() {
  test('orders pages and sections by order, then by title', () {
    final LexiconBook book = _compile(<String, String>{
      'zebra.md': '---\ntitle: apple\n---\n',
      'apple.md': '---\ntitle: Zebra\n---\n',
      'last.md': '---\ntitle: Aardvark\norder: 1000\n---\n',
      'first.md': '---\ntitle: Zoo\norder: 1\n---\n',
      'b/page.md': 'Text',
      'a/page.md': 'Text',
      'c/page.md': 'Text',
      'c/_section.json5': '{order: 1, title: "Zoo"} // comment',
      'a/nested/page.md': 'Text',
    });
    expect(_routes(book), <String>[
      '/first',
      '/zebra',
      '/apple',
      '/last',
      '/c/page',
      '/a/page',
      '/a/nested/page',
      '/b/page',
    ]);
  });

  test('places an index page by its own order', () {
    final LexiconBook book = _compile(<String, String>{
      'guide/index.md': '---\ntitle: Zebra\n---\n',
      'guide/page.md': '---\ntitle: Apple\n---\n',
    });
    expect(_routes(book), <String>['/guide/page', '/guide']);
    expect(book.section('/guide')!.index!.title, 'Zebra');
  });

  test('leaves out what is not published', () {
    final LexiconBook book = _compile(<String, String>{
      'page.md': 'Text',
      '_partial.md': 'Text',
      'draft.md': '---\ndraft: true\n---\nText',
      'hidden.md': '---\nhidden: true\n---\nText',
      'notes.txt': 'Text',
      '.git/page.md': 'Text',
      'ignored/page.md': 'Text',
      'ignored/_section.json5': '{ignore: true}',
      'drafts/page.md': '---\ndraft: true\n---\nText',
    });
    expect(_routes(book), <String>['/page']);
    expect(book.nav.sections, isEmpty);
  });

  test('reads section settings from JSON5 before YAML', () {
    final LexiconBook book = _compile(<String, String>{
      'one/page.md': 'Text',
      'one/_section.json5':
          '{title: "First", icon: "rocket", collapsed: false}',
      'one/_section.yaml': 'title: Ignored',
      'two/page.md': 'Text',
      'two/_section.yaml': 'title: Second\norder: 1',
      'plain-folder_name/page.md': 'Text',
    }, rootTitle: 'Pages');
    expect(book.nav.title, 'Pages');
    expect(
      book.nav.sections.map((NavSection section) => section.title),
      <String>['Second', 'First', 'Plain Folder Name'],
    );
    final NavSection first = book.section('/one')!;
    expect(first.icon, '\u{e286}');
    expect(first.collapsed, isFalse);
    expect(book.section('/two')!.collapsed, isTrue);
  });

  test('reads page settings', () {
    final LexiconPage page = _compile(<String, String>{
      'page.md': '''
---
title: "Title: with colon"
description: About it
icon: rocket
author: Somebody
date: 2026-01-02
updated: 2026-02-03
component: button
tags: [one, 2]
landing: yes
pageNav: "false"
---

# Heading
''',
    }).pages.single;
    expect(page.title, 'Title: with colon');
    expect(page.description, 'About it');
    expect(page.icon, '\u{e286}');
    expect(page.author, 'Somebody');
    expect(page.date, '2026-01-02');
    expect(page.updated, '2026-02-03');
    expect(page.component, 'button');
    expect(page.tags, <String>['one', '2']);
    expect(page.landing, isTrue);
    expect(page.pageNav, isFalse);
    expect(page.opensWithTitle, isTrue);
  });

  test('takes a missing title from the text or the file name', () {
    final LexiconBook book = _compile(<String, String>{
      'one.md': '```\n# Code\n```\n\n# The *real* title\n',
      'my-server_guide.md': 'Text',
      'some-folder/index.md': 'Text',
    });
    expect(book.page('/one')!.title, 'The real title');
    expect(book.page('/my-server_guide')!.title, 'My Server Guide');
    expect(book.page('/some-folder')!.title, 'Some Folder');
  });

  test('splits tags written as text', () {
    final LexiconBook book = _compile(<String, String>{
      'page.md': '---\ntags: one, two words,\n---\n',
    });
    expect(book.pages.single.tags, <String>['one', 'two words']);
  });

  test('counts reading time without code', () {
    int minutes(String text) =>
        _compile(<String, String>{'page.md': text}).pages.single.readingTime;
    expect(minutes(''), 1);
    expect(minutes('word ' * 200), 1);
    expect(minutes('word ' * 201), 2);
    expect(minutes('```\n${'word ' * 900}\n```'), 1);
  });

  test('writes an excerpt without markup', () {
    String? excerpt(String text) =>
        _compile(<String, String>{'page.md': text}).pages.single.excerpt;
    expect(
      excerpt(
        '# Title\n\nSome **bold** [link](/x) and `code`.\n\n'
        '```yaml\nkey: value\n```\n\n<!-- note -->\n\n| a | b |\n| - | - |',
      ),
      'Title Some bold link and code . a b',
    );
    expect(excerpt('```\nonly code\n```'), isNull);
    final String long = excerpt('word ' * 300)!;
    expect(long, hasLength(600));
    expect(long, endsWith('word wo...'));
    expect(excerpt('is ' * 300), endsWith('is is...'));
  });

  test('accepts Windows line endings', () {
    final LexiconPage page = _compile(<String, String>{
      'page.md': '---\r\ntitle: Title\r\n---\r\nOne\r\ntwo\r\n',
    }).pages.single;
    expect(page.title, 'Title');
    expect(textOfBlocks(page.blocks), 'One two');
  });

  test('names the file in errors', () {
    expect(
      () => _compile(<String, String>{'a/bad.md': '---\ntitle: [\n---\n'}),
      _failsWith('bad.md'),
    );
    expect(
      () => _compile(<String, String>{'open.md': '---\ntitle: x\n'}),
      _failsWith('open.md: Unclosed frontmatter'),
    );
    expect(
      () => _compile(<String, String>{'list.md': '---\n- a\n---\n'}),
      _failsWith('Expected a map with string keys'),
    );
    expect(
      () => _compile(<String, String>{
        'a/page.md': 'Text',
        'a/_section.json5': '{title: }',
      }),
      _failsWith('_section.json5'),
    );
    expect(
      () => _compile(<String, String>{'tabs.md': '<Tabs>\n</Tabs>'}),
      _failsWith('tabs.md'),
    );
  });

  test('names the file of an unknown icon', () {
    expect(
      () => _compile(<String, String>{'a.md': '---\nicon: rockett\n---\n'}),
      _failsWith('a.md: Unknown icon "rockett"'),
    );
    expect(
      () => _compile(<String, String>{'b.md': '<Card icon="rockett" />'}),
      _failsWith('b.md: Unknown icon "rockett"'),
    );
    expect(
      () => _compile(<String, String>{
        'c/page.md': 'Text',
        'c/_section.json5': '{icon: "rockett"}',
      }),
      _failsWith('_section.json5: Unknown icon "rockett"'),
    );
  });

  test('rejects two pages with one route', () {
    expect(
      () => _compile(<String, String>{
        'guide.md': 'Text',
        'guide/index.md': 'Text',
      }),
      _failsWith('/guide'),
    );
  });

  test('rejects a directory without pages', () {
    expect(
      () => _compile(<String, String>{}),
      _failsWith('No published pages'),
    );
    expect(
      () => compileBook(Directory('/does/not/exist')),
      throwsA(isA<FileSystemException>()),
    );
  });

  test('generates the same book as Dart source', () async {
    final Directory content = writeContent(<String, String>{
      'index.md':
          '---\ntitle: "Say \\"\$hi\\""\npageNav: true\n---\nText \\\$x',
      'guide/index.md':
          '---\norder: 1\ntags: [a, b]\n---\n# Guide\n\n<SectionIndex />',
      'guide/page.md': '```yaml\na: "\${b}" \\n\n```',
      'guide/_section.json5': '{collapsed: false, icon: "book"}',
    });
    final LexiconBook book = compileBook(content, rootTitle: 'Root');
    final String source = generateBook(book);
    expect(generateBook(compileBook(content, rootTitle: 'Root')), source);
    expect(source, isNot(contains(content.path)));

    final File program = File(p.join(content.path, 'program.dart'))
      ..writeAsStringSync('''
$source

void main() => print(describe(book));

String describe(LexiconBook book) => <Object?>[
  book.nav.title,
  for (final NavSection section in book.nav.sections)
    <Object?>[section.route, section.title, section.icon, section.collapsed],
  for (final LexiconPage page in book.pages)
    <Object?>[
      page.route, page.title, page.description, page.tags, page.isIndex,
      page.landing, page.pageNav, page.readingTime, page.excerpt, page.content,
      for (final CodeBlock code in page.blocks.whereType<CodeBlock>())
        code.spans.map((CodeSpan span) => span.kind).toList(),
    ],
].join('\\n');
''');
    final ProcessResult result =
        await Process.run(Platform.resolvedExecutable, <String>[
          '--packages=${p.absolute('.dart_tool', 'package_config.json')}',
          program.path,
        ]);
    expect(result.stderr, isEmpty);
    expect(
      LineSplitter.split(result.stdout as String),
      <Object?>[
        'Root',
        <Object?>['/guide', 'Guide', book.section('/guide')!.icon, false],
        for (final LexiconPage page in book.pages)
          <Object?>[
            page.route,
            page.title,
            page.description,
            page.tags,
            page.isIndex,
            page.landing,
            page.pageNav,
            page.readingTime,
            page.excerpt,
            page.content,
            if (page.route == '/guide/page')
              <TokenKind?>[
                TokenKind.attr,
                null,
                TokenKind.string,
                null,
                TokenKind.string,
              ],
          ],
      ].map((Object? line) => '$line'),
    );
  }, timeout: const Timeout(Duration(minutes: 2)));
}
