import 'dart:convert';
import 'dart:io';

import 'package:arcane_lexicon_core/compiler.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory root;
  void put(String relative, String text) {
    File(p.join(root.path, relative))
      ..createSync(recursive: true)
      ..writeAsStringSync(text);
  }

  setUp(() => root = Directory.systemTemp.createTempSync('lexicon_core_'));
  tearDown(() => root.deleteSync(recursive: true));

  test('frontmatter, section metadata, ordering and publication flags', () {
    put('index.md', '# My guide\n');
    put('abc/_section.yaml', 'title: Later\norder: 2');
    put('abc/good-name.md', 'Plain Markdown');
    put('z/_section.json5', "{ // comment\n title: 'Start', order: 1, }");
    put('z/_section.yaml', 'title: Ignored alternate\norder: 3');
    put('z/a.md', '---\ntitle: Later\norder: 2\n---\n# A');
    put(
      'z/z.md',
      '---\r\ntitle: First\r\norder: 1\r\ntags: [new]\r\n---\r\n# Z',
    );
    put('z/index.md', 'Overview');
    put('ignored/_section.yaml', 'ignore: true');
    for (final path in ['_template.md', '.hidden/abc.md', 'ignored/a.md']) {
      put(path, '# Skip');
    }
    put('draft.md', '---\ndraft: true\n---\nDraft');
    put('hidden.md', '---\nhidden: true\n---\nHidden');
    put('redirect.md', '---\nredirect: /z\n---\n');
    final book = compileBook({'kb': root});
    expect(book.pages.map((page) => page.id), [
      'kb',
      'kb/z',
      'kb/z/z',
      'kb/z/a',
      'kb/abc/good-name',
    ]);
    expect(book.pages.map((page) => page.title), [
      'My guide',
      'Start',
      'First',
      'Later',
      'Good Name',
    ]);
    expect(book.pages.last.section, 'Later');
    final first = book.search('new').single;
    expect(first.body, '# Z');
    expect(first.section, 'Start');
    expect(book.resolve(book.pages[1], 'z.md'), first);
  });

  test('icons are trimmed and omitted when absent or blank', () {
    put('index.md', '---\nicon: "  book-open  "\n---\nGuide');
    put('a.md', '---\nicon: "   "\n---\nEmpty');
    put('b.md', 'No metadata');
    final book = compileBook({'kb': root});
    expect(book.pages.map((page) => page.icon), ['book-open', null, null]);
    expect('icon:'.allMatches(generateBook(book)), hasLength(1));
  });

  test('absent or blank author and date are omitted', () {
    put('index.md', '---\nauthor: "   "\ndate: ""\n---\nGuide');
    put('a.md', 'No metadata');
    final book = compileBook({'kb': root});
    for (final page in book.pages) {
      expect(page.author, isNull);
      expect(page.date, isNull);
    }
    final generated = generateBook(book);
    expect(generated, isNot(contains('author:')));
    expect(generated, isNot(contains('date:')));
  });

  test(
    'invalid metadata and conflicting routes fail with useful diagnostics',
    () {
      put('index.md', '---\ntitle: Bad');
      expect(
        () => compileBook({'book': root}),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('index.md'),
          ),
        ),
      );
      put('index.md', 'Book');
      put('one.md', 'One');
      put('one/index.md', 'Also one');
      expect(
        () => compileBook({'book': root}),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('book/one'),
          ),
        ),
      );
    },
  );

  test(
    'generated code imports on the Dart VM with literal Markdown intact',
    () async {
      const body = r'''A "$price" label, backslash \ and a literal \n.
[Home](/) • 日本語 🪄
''';
      put(
        'index.md',
        '---\ntitle: Home\ncomponent: button\nicon: pointer\ndescription: Shown here\n'
            'author: "  Arcane Arts  "\ndate: 2025-01-11\n---\n$body',
      );
      final generated = generateBook(compileBook({'jaspr': root}));
      expect(generated, generateBook(compileBook({'jaspr': root})));
      put('docs.dart', generated);
      put('read.dart', '''
import 'dart:convert';
import 'docs.dart';

void main() {
  final page = book.pages.single;
  print(jsonEncode([
    page.id, page.component, page.icon, page.description, page.author, page.date, page.body,
  ]));
}
''');
      final config = p.absolute('.dart_tool', 'package_config.json');
      final result = await Process.run(Platform.resolvedExecutable, [
        '--packages=$config',
        p.join(root.path, 'read.dart'),
      ]);
      expect(result.exitCode, 0, reason: result.stderr.toString());
      expect(jsonDecode(result.stdout as String), [
        'jaspr',
        'button',
        'pointer',
        'Shown here',
        'Arcane Arts',
        '2025-01-11',
        body,
      ]);
    },
  );
}
