import 'dart:io';

import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_lexicon_core/compiler.dart';
import 'package:args/args.dart';
import 'package:args/command_runner.dart';
import 'package:path/path.dart' as p;

import 'starter.dart';

/// The exit codes of `sysexits.h`.
abstract final class _Exit {
  static const int usage = 64;
  static const int badContent = 65;
  static const int badBuild = 70;
  static const int cannotCreate = 73;
  static const int notASite = 78;
}

/// The `arcane_lexicon` command, working in the folder [project].
final class LexiconCli {
  final StringSink out;
  final StringSink error;
  final Directory project;

  /// Runs the Jaspr command line and returns its exit code.
  final Future<int> Function(List<String> arguments) jaspr;

  LexiconCli({
    required this.out,
    required this.error,
    required this.project,
    Future<int> Function(List<String> arguments)? jaspr,
  }) : jaspr =
           jaspr ??
           ((List<String> arguments) async {
             final Process process = await Process.start(
               Platform.resolvedExecutable,
               <String>['run', 'jaspr_cli:jaspr', ...arguments],
               workingDirectory: project.path,
               mode: ProcessStartMode.inheritStdio,
             );
             return process.exitCode;
           });

  Future<int> run(List<String> arguments) async {
    final CommandRunner<int> runner = _Runner(this)
      ..addCommand(_Create(this))
      ..addCommand(_Jaspr(this, 'serve', 'Show the site while you write.'))
      ..addCommand(_Build(this))
      ..addCommand(_Index(this))
      ..addCommand(_Book(this))
      ..addCommand(_Jaspr(this, 'clean', 'Delete the output of builds.'))
      ..addCommand(_Doctor(this));
    try {
      return await runner.run(arguments) ?? 0;
    } on UsageException catch (problem) {
      error.writeln(problem);
      return _Exit.usage;
    }
  }

  File file(String path) => File(p.join(project.path, path));

  List<String> get missing => <String>[
    for (final String path in <String>['pubspec.yaml', 'lib/main.server.dart'])
      if (!file(path).existsSync()) path,
    if (!_content.existsSync()) 'content/',
  ];

  Directory get _content => Directory(p.join(project.path, 'content'));

  /// Writes what [encode] makes of the content to the file at [path].
  int write(String path, String Function(LexiconBook book) encode) {
    try {
      final String text = encode(compileBook(_content));
      file(path)
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(text);
      return 0;
    } on FileSystemException catch (problem) {
      error.writeln('${problem.message}: ${problem.path}');
    } on FormatException catch (problem) {
      error.writeln(problem.message);
    }
    return _Exit.badContent;
  }

  /// Writes the file that the search of the site reads.
  int writeIndex() => write(
    'web/search-index.json',
    (LexiconBook book) => encodeSearchIndex(book.searchIndex),
  );
}

final class _Runner extends CommandRunner<int> {
  final LexiconCli cli;

  _Runner(this.cli)
    : super('arcane_lexicon', 'Documentation websites from Markdown files.');

  @override
  void printUsage() => cli.out.writeln(usage);
}

abstract base class _Command extends Command<int> {
  final LexiconCli cli;

  _Command(this.cli);

  @override
  void printUsage() => cli.out.writeln(usage);

  int complain() {
    cli.error.writeln(
      'No documentation site in ${cli.project.path}. '
      'Missing: ${cli.missing.join(', ')}',
    );
    return _Exit.notASite;
  }
}

final class _Create extends _Command {
  _Create(super.cli) {
    argParser
      ..addOption('name', help: 'What the site is called.')
      ..addOption(
        'description',
        help: 'What search engines show for it.',
        defaultsTo: 'Documentation',
      )
      ..addOption('output-dir', help: 'The folder to write to.')
      ..addFlag(
        'force',
        negatable: false,
        help: 'Write into a folder with files, over those of the same name.',
      );
  }

  @override
  String get name => 'create';

  @override
  String get description => 'Start a new site.';

  @override
  String get invocation => '${runner!.executableName} create <package_name>';

  static final RegExp _packageName = RegExp(r'^[a-z][a-z0-9_]*[a-z0-9]$');

  @override
  Future<int> run() async {
    if (argResults!.rest.length != 1) {
      usageException('Name one package.');
    }
    final String package = argResults!.rest.single;
    if (!_packageName.hasMatch(package)) {
      usageException('"$package" is not in snake_case, as in my_docs.');
    }
    final Directory folder = Directory(
      p.join(cli.project.path, argResults!.option('output-dir') ?? package),
    );
    final bool force = argResults!.flag('force');
    if (!force && folder.existsSync() && folder.listSync().isNotEmpty) {
      cli.error.writeln(
        '${folder.path} has files. Add --force to write to it.',
      );
      return _Exit.cannotCreate;
    }
    final Starter starter = Starter(
      package: package,
      name: argResults!.option('name') ?? _titleOf(package),
      description: argResults!.option('description')!,
    );
    for (final MapEntry<String, String> file in starter.files.entries) {
      File(p.join(folder.path, file.key))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(file.value);
    }
    cli.out.writeln('''
Wrote ${p.normalize(folder.path)}

  cd ${p.normalize(folder.path)}
  dart pub get
  dart run arcane_lexicon serve''');
    return 0;
  }

  static String _titleOf(String package) => package
      .split('_')
      .where((String word) => word.isNotEmpty)
      .map((String word) => '${word[0].toUpperCase()}${word.substring(1)}')
      .join(' ');
}

/// Hands its arguments to the Jaspr command of the same name.
base class _Jaspr extends _Command {
  @override
  final String name;
  @override
  final String description;

  @override
  final ArgParser argParser = ArgParser.allowAnything();

  _Jaspr(super.cli, this.name, this.description);

  @override
  Future<int> run() async {
    if (cli.missing.isNotEmpty) return complain();
    if (name != 'clean') {
      final int written = cli.writeIndex();
      if (written != 0) return written;
    }
    return cli.jaspr(<String>[name, ...argResults!.arguments]);
  }
}

/// The build of Jaspr can end while its build daemon, woken by the files that
/// the first build generates in lib/, has just emptied the output folder. By
/// the second run these files are there, and the daemon rests.
final class _Build extends _Jaspr {
  _Build(LexiconCli cli)
    : super(cli, 'build', 'Write the finished site to build/.');

  @override
  Future<int> run() async {
    for (int i = 0; i < 2; i++) {
      final int code = await super.run();
      if (code != 0 || _lost.isEmpty) return code;
    }
    cli.error.writeln('The build ended without ${_lost.join(', ')}.');
    return _Exit.badBuild;
  }

  /// The files that the build daemon lists and that are not there.
  List<String> get _lost {
    const String site = 'build/jaspr';
    final File list = cli.file('$site/.build.manifest');
    return <String>[
      if (!list.existsSync())
        site
      else
        for (final String name in list.readAsLinesSync())
          if (!cli.file('$site/$name').existsSync()) name,
    ];
  }
}

final class _Index extends _Command {
  _Index(super.cli);

  @override
  String get name => 'index';

  @override
  String get description =>
      'Write web/search-index.json, as serve and build do.';

  @override
  int run() => cli.missing.isEmpty ? cli.writeIndex() : complain();
}

final class _Book extends _Command {
  _Book(super.cli) {
    argParser.addOption(
      'out',
      valueHelp: 'lib/book.dart',
      help: 'The Dart file to write to.',
    );
  }

  @override
  String get name => 'book';

  @override
  String get description => 'Write the pages as Dart code for a Flutter app.';

  @override
  int run() {
    final String? path = argResults!.option('out');
    if (path == null || !path.endsWith('.dart')) {
      usageException('Name a Dart file with --out.');
    }
    return cli.write(path, generateBook);
  }
}

final class _Doctor extends _Command {
  _Doctor(super.cli);

  @override
  String get name => 'doctor';

  @override
  String get description => 'Look for the files that a site needs.';

  @override
  int run() {
    if (cli.missing.isNotEmpty) return complain();
    cli.out.writeln('All files are there.');
    return 0;
  }
}
