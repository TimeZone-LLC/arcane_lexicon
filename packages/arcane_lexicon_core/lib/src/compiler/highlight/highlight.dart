import '../../model/token.dart';
import 'engine.dart';
import 'grammars/bash.dart';
import 'grammars/config.dart';
import 'grammars/css.dart';
import 'grammars/dart.dart';
import 'grammars/markup.dart';
import 'grammars/script.dart';
import 'mode.dart';

/// Splits [source] into spans that together give the text again. An unknown
/// or missing [language] gives a single plain span.
List<CodeSpan> highlightCode(String source, {String? language}) {
  final CompiledMode? grammar = language == null ? null : _lookup(language);
  if (grammar == null) {
    return source.isEmpty ? const <CodeSpan>[] : <CodeSpan>[CodeSpan(source)];
  }
  final SpanOutput output = SpanOutput();
  Highlighter(grammar, source, _lookup, output).run();
  return output.spans;
}

/// Grammars are compiled on first use.
final Map<String, CompiledMode> _compiled = <String, CompiledMode>{};

CompiledMode? _lookup(String language) {
  final (String, Grammar Function())? found = switch (language.toLowerCase()) {
    // Sites register properties files under the INI grammar.
    'ini' || 'toml' || 'properties' => ('ini', iniGrammar),
    'yaml' || 'yml' => ('yaml', yamlGrammar),
    'json' => ('json', jsonGrammar),
    'bash' || 'sh' => ('bash', bashGrammar),
    'css' => ('css', cssGrammar),
    'dart' => ('dart', dartGrammar),
    'javascript' ||
    'js' ||
    'jsx' ||
    'mjs' ||
    'cjs' => ('javascript', javascriptGrammar),
    'markdown' || 'md' || 'mkdown' || 'mkd' => ('markdown', markdownGrammar),
    'typescript' ||
    'ts' ||
    'tsx' ||
    'mts' ||
    'cts' => ('typescript', typescriptGrammar),
    'xml' || 'html' || 'xhtml' || 'svg' => ('xml', xmlGrammar),
    _ => null,
  };
  if (found == null) return null;
  final (String name, Grammar Function() build) = found;
  return _compiled.putIfAbsent(name, () => CompiledMode(build()));
}
