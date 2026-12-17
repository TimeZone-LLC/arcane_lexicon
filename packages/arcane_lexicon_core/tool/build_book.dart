import 'dart:io';

import 'package:arcane_lexicon_core/compiler.dart';
import 'package:args/args.dart';

void main(List<String> arguments) {
  final parser = ArgParser()
    ..addOption('jaspr', help: 'Arcane Jaspr Markdown content directory')
    ..addOption('lexicon', help: 'Lexicon Markdown content directory')
    ..addOption('out', help: 'Destination Dart file')
    ..addFlag('help', abbr: 'h', negatable: false);
  try {
    final options = parser.parse(arguments);
    if (options.flag('help')) {
      stdout.writeln(parser.usage);
      return;
    }
    final sources = {
      for (final name in ['jaspr', 'lexicon'])
        if (options.option(name) case final String path) name: Directory(path),
    };
    final out = options.option('out');
    if (sources.isEmpty ||
        out == null ||
        !out.endsWith('.dart') ||
        options.rest.isNotEmpty) {
      throw FormatException(
        'Supply at least one source and --out <file.dart>.\n${parser.usage}',
      );
    }
    final book = compileBook(sources);
    final source = generateBook(book);
    File(out)
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(source);
    stdout.writeln('Wrote ${book.pages.length} pages to $out');
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exitCode = 64;
  } on FileSystemException catch (error) {
    stderr.writeln(error);
    exitCode = 1;
  }
}
