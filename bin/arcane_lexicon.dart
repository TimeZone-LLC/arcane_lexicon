import 'dart:io';

import 'package:arcane_lexicon/src/cli/arcane_lexicon_cli.dart';

Future<void> main(List<String> arguments) async {
  exitCode = await LexiconCli(
    out: stdout,
    error: stderr,
    project: Directory.current,
  ).run(arguments);
}
