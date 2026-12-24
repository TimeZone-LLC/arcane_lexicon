@TestOn('vm')
library;

import 'dart:io';

import 'package:arcane_lexicon/src/cli/arcane_lexicon_cli.dart';
import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_lexicon_core/compiler.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

void main() {
  late Directory output;
  late StringBuffer said;
  late List<List<String>> built;
  late int Function() onBuild;

  Future<int> run(List<String> arguments, {Directory? from}) => LexiconCli(
    out: said,
    error: said,
    project: from ?? output,
    jaspr: (List<String> arguments) async {
      built.add(arguments);
      return onBuild();
    },
  ).run(arguments);

  String read(String path) =>
      File(p.join(output.path, path)).readAsStringSync();

  setUp(() async {
    output = await Directory.systemTemp.createTemp('lexicon-starter-');
    said = StringBuffer();
    built = <List<String>>[];
    onBuild = () => 0;
  });

  tearDown(() => output.delete(recursive: true));

  Future<int> create([List<String> options = const <String>[]]) => run(<String>[
    'create',
    'sample_docs',
    '--output-dir',
    output.path,
    ...options,
  ]);

  group('create', () {
    test('writes a site for the packages it needs', () async {
      expect(await create(), 0);

      final YamlMap manifest = loadYaml(read('pubspec.yaml')) as YamlMap;
      final YamlMap dependencies = manifest['dependencies'] as YamlMap;
      expect(manifest['name'], 'sample_docs');
      expect(dependencies.keys, <String>[
        'arcane_lexicon',
        'arcane_lexicon_core',
        'arcane_ui',
        'jaspr',
      ]);
      expect(dependencies['arcane_lexicon'], '^5.0.0');
      expect(manifest.containsKey('dependency_overrides'), isFalse);
      expect(loadYaml(read('jaspr_options.yaml')), isA<YamlMap>());
      expect(read('lib/site.dart'), contains("name: 'Sample Docs'"));
      expect(read('content/index.md'), contains('\n# Sample Docs\n'));
      expect(read('web/styles.css'), contains("font-family: 'lucide'"));
    });

    test('writes pages that the compiler reads', () async {
      await create();

      final LexiconBook book = compileBook(
        Directory(p.join(output.path, 'content')),
      );

      expect(
        <String>[for (final LexiconPage page in book.pages) page.route],
        <String>['/', '/guide/getting-started'],
      );
      expect(book.page('/')!.title, 'Sample Docs');
    });

    test('keeps quotes, dollar signs and line breaks in names', () async {
      const String name = r"Bee's $5 \ docs";
      await create(<String>['--name', name, '--description', "It's\nhere"]);

      expect(read('lib/site.dart'), contains(r"name: 'Bee\'s \$5 \\ docs'"));
      expect(read('lib/main.server.dart'), contains(r"'It\'s\nhere'"));
      final YamlMap manifest = loadYaml(read('pubspec.yaml')) as YamlMap;
      expect(manifest['description'], "It's\nhere");
      final LexiconBook book = compileBook(
        Directory(p.join(output.path, 'content')),
      );
      expect(book.page('/')!.title, name);
      expect(book.page('/')!.description, "It's\nhere");
    });

    test('leaves a folder with files alone unless forced', () async {
      final File own = File(p.join(output.path, 'pubspec.yaml'))
        ..writeAsStringSync('name: mine\n');

      expect(await create(), 73);
      expect(own.readAsStringSync(), 'name: mine\n');
      expect(output.listSync(), hasLength(1));

      expect(await create(<String>['--force']), 0);
      expect(own.readAsStringSync(), startsWith('name: sample_docs\n'));
    });

    test('rejects names that are no package names', () async {
      for (final String name in <String>['My-Docs', '9docs', 'docs_']) {
        expect(await run(<String>['create', name]), 64, reason: name);
      }
      expect(said.toString(), contains('snake_case'));
    });

    test('rejects options it does not have', () async {
      expect(await create(<String>['--theme', 'neon']), 64);
      expect(output.listSync(), isEmpty);
    });
  });

  group('index', () {
    test('writes the search file of the published pages', () async {
      await create();

      expect(await run(<String>['index']), 0);

      expect(
        read('web/search-index.json'),
        encodeSearchIndex(
          compileBook(Directory(p.join(output.path, 'content'))).searchIndex,
        ),
      );
    });

    test('names the file that it cannot read', () async {
      await create();
      File(
        p.join(output.path, 'content', 'broken.md'),
      ).writeAsStringSync('---\ntitle: [\n---\nText\n');

      expect(await run(<String>['index']), 65);

      expect(said.toString(), contains('broken.md'));
    });
  });

  group('book', () {
    test('writes the pages as Dart code for an app', () async {
      await create();

      expect(await run(<String>['book', '--out', 'lib/book.dart']), 0);

      expect(
        read('lib/book.dart'),
        generateBook(compileBook(Directory(p.join(output.path, 'content')))),
      );
    });

    test('needs a Dart file to write to', () async {
      await create();

      expect(await run(<String>['book']), 64);
      expect(await run(<String>['book', '--out', 'book.json']), 64);
    });

    test('only needs the content', () async {
      File(p.join(output.path, 'content', 'index.md'))
        ..parent.createSync()
        ..writeAsStringSync('# Bees\n');

      expect(await run(<String>['book', '--out', 'book.dart']), 0);
      expect(read('book.dart'), contains('Bees'));
    });
  });

  group('doctor', () {
    test('passes for a new site', () async {
      await create();

      expect(await run(<String>['doctor']), 0);
    });

    test('names what is missing', () async {
      expect(await run(<String>['doctor']), 78);
      expect(said.toString(), contains('pubspec.yaml'));
      expect(said.toString(), contains('content'));
      expect(said.toString(), contains('lib/main.server.dart'));
    });

    test('stops a build outside of a site', () async {
      expect(await run(<String>['build']), 78);
    });
  });

  group('build', () {
    const List<String> files = <String>['main.client.dart.js', 'styles.css'];

    void finish(Iterable<String> written) {
      final Directory site = Directory(p.join(output.path, 'build/jaspr'))
        ..createSync(recursive: true);
      File(
        p.join(site.path, '.build.manifest'),
      ).writeAsStringSync(files.join('\n'));
      for (final String name in written) {
        File(p.join(site.path, name)).writeAsStringSync('');
      }
    }

    test('writes the search file and hands its options to Jaspr', () async {
      await create();
      onBuild = () {
        expect(read('web/search-index.json'), isNotEmpty);
        finish(files);
        return 0;
      };
      expect(await run(<String>['build', '--dart-define=BASE_URL=/a']), 0);
      expect(built, <List<String>>[
        <String>['build', '--dart-define=BASE_URL=/a'],
      ]);
    });

    test('runs again after a first build that lost its files', () async {
      await create();
      onBuild = () {
        finish(files.take(built.length));
        return 0;
      };
      expect(await run(<String>['build']), 0);
      expect(built, hasLength(2));
    });

    test('fails when files stay away', () async {
      await create();
      onBuild = () {
        finish(<String>['main.client.dart.js']);
        return 0;
      };
      expect(await run(<String>['build']), 70);
      expect(built, hasLength(2));
      expect(said.toString(), contains('styles.css'));
    });

    test('ends with the exit code of Jaspr', () async {
      await create();
      onBuild = () => 1;
      expect(await run(<String>['build']), 1);
      expect(built, hasLength(1));
    });
  });

  test('explains itself without a command', () async {
    expect(await run(const <String>[]), 0);
    for (final String command in <String>[
      'create',
      'serve',
      'build',
      'index',
      'book',
      'clean',
      'doctor',
    ]) {
      expect(said.toString(), contains(command));
    }
    expect(await run(<String>['publish']), 64);
  });
}
