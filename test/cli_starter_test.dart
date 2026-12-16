import 'dart:io';

import 'package:arcane_lexicon/src/cli/arcane_lexicon_cli.dart';
import 'package:test/test.dart';
import 'package:yaml/yaml.dart';

void main() {
  late Directory output;

  setUp(() async {
    output = await Directory.systemTemp.createTemp('lexicon-starter-');
  });

  tearDown(() async {
    await output.delete(recursive: true);
  });

  for (final (theme, version) in [
    ('Ascii', '^2.0.0'),
    ('Minimalism', '^1.0.0'),
  ]) {
    test('$theme starter resolves its published renderer', () async {
      final String id = theme.toLowerCase();
      final int result = await const ArcaneLexiconCli().run(<String>[
        'create',
        'sample_docs',
        '--theme',
        id,
        '--output-dir',
        output.path,
      ]);
      expect(result, 0);
      final YamlMap manifest =
          loadYaml(await File('${output.path}/pubspec.yaml').readAsString())
              as YamlMap;
      final YamlMap dependencies = manifest['dependencies'] as YamlMap;
      expect(dependencies['arcane_lexicon'], '^4.0.0');
      expect(dependencies['arcane_jaspr_$id'], version);
      expect(manifest.containsKey('dependency_overrides'), isFalse);
      final String server = await File(
        '${output.path}/lib/main.server.dart',
      ).readAsString();
      expect(
        server,
        contains("import 'package:arcane_jaspr_$id/arcane_jaspr_$id.dart';"),
      );
      expect(server, contains('stylesheet: const ${theme}Stylesheet()'));
    });
  }

  test('default starter remains Shadcn', () async {
    final int result = await const ArcaneLexiconCli().run(<String>[
      'create',
      'sample_docs',
      '--output-dir',
      output.path,
    ]);
    expect(result, 0);
    final String server = await File(
      '${output.path}/lib/main.server.dart',
    ).readAsString();
    expect(
      server,
      contains(
        'stylesheet: const ShadcnStylesheet(theme: ShadcnTheme.midnight)',
      ),
    );
  });
}
