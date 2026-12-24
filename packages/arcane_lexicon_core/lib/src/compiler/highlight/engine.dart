import '../../model/token.dart';
import 'mode.dart';

/// Finds a grammar by the name in [Mode.language].
typedef GrammarLookup = CompiledMode? Function(String name);

const String _anywhere = r'\B|\b';

typedef _Expression = RegExp Function(String pattern);

int _groupsIn(String pattern, _Expression expression) =>
    expression('$pattern|').firstMatch('')!.groupCount;

/// A mode with its expressions ready, within a given parent.
class CompiledMode {
  final Mode source;
  final Grammar _grammar;
  final CompiledMode? _parent;

  final String _begin;
  final Map<String, TokenKind> _keywords = <String, TokenKind>{};
  late final RegExp _keywordPattern = _expression(source.keywordPattern);
  late final RegExp _end = _expression(source.end ?? _anywhere);

  /// Modes that do not depend on their parent are compiled once, which also
  /// ends the recursion of modes that contain themselves.
  final Map<Mode, CompiledMode> _shared;

  /// Text that [Mode.endsAsBegun] waits for.
  String? _begun;

  CompiledMode(Grammar grammar)
    : this._(grammar.root, grammar, null, Map<Mode, CompiledMode>.identity());

  CompiledMode._(this.source, this._grammar, this._parent, this._shared)
    : _begin = switch (source) {
        Mode(:final String beginKeywords) =>
          '\\b(${beginKeywords.replaceAll(' ', '|')})(?!\\.)(?=\\b|\\s)',
        Mode(:final List<(String, TokenKind?)> parts) =>
          parts.map(((String, TokenKind?) part) => '(${part.$1})').join(),
        _ => source.begin ?? _anywhere,
      } {
    final Keywords keywords =
        source.keywords ??
        <TokenKind, String>{TokenKind.keyword: ?source.beginKeywords};
    for (final MapEntry<TokenKind, String> entry in keywords.entries) {
      for (final String word in entry.value.split(' ')) {
        _keywords[_folded(word)] = entry.key;
      }
    }
  }

  String _folded(String word) =>
      _grammar.ignoreCase ? word.toLowerCase() : word;

  RegExp _expression(String pattern) => RegExp(
    pattern,
    multiLine: true,
    caseSensitive: !_grammar.ignoreCase,
    unicode: _grammar.unicode,
  );

  /// The groups of [Mode.parts] in [_begin].
  late final List<(int, TokenKind?)> _parts = _groupsOfParts();

  List<(int, TokenKind?)> _groupsOfParts() {
    final List<(int, TokenKind?)> groups = <(int, TokenKind?)>[];
    int group = 1;
    for (final (String pattern, TokenKind? kind) in source.parts!) {
      groups.add((group, kind));
      group += _groupsIn(pattern, _expression) + 1;
    }
    return groups;
  }

  /// Expression that ends the mode, including the parent's if it can end both.
  late final String _terminator = _parent == null
      ? ''
      : <String>[
          source.end ?? (source.endsWithParent ? '' : _anywhere),
          if (source.endsWithParent) _parent._terminator,
        ].where((String pattern) => pattern.isNotEmpty).join('|');

  CompiledMode _child(Mode mode, CompiledMode? parent) => mode.dependsOnParent
      ? CompiledMode._(mode, _grammar, parent, _shared)
      : _shared.putIfAbsent(
          mode,
          () => CompiledMode._(mode, _grammar, parent, _shared),
        );

  late final List<CompiledMode> _contains = <CompiledMode>[
    for (final Mode mode in source.contains)
      if (identical(mode, Mode.self))
        this
      else
        for (final Mode variant in mode.expanded) _child(variant, this),
  ];

  late final CompiledMode? _starts = source.starts == null
      ? null
      : _child(source.starts!, _parent);

  late final _Matcher _matcher = _Matcher(<_Rule>[
    for (final CompiledMode mode in _contains)
      _Rule(_RuleType.begin, mode._begin, mode),
    if (_terminator.isNotEmpty) _Rule(_RuleType.end, _terminator),
    if (source.illegal case final String illegal)
      _Rule(_RuleType.illegal, illegal),
  ], _expression);

  bool get _hasEnd => source.end != null || !source.endsWithParent;
}

enum _RuleType { begin, end, illegal }

class _Rule {
  final _RuleType type;
  final String pattern;
  final CompiledMode? mode;

  const _Rule(this.type, this.pattern, [this.mode]);
}

class _Match {
  final _Rule rule;
  final RegExpMatch _found;

  /// The group around the rule.
  final int _group;

  const _Match(this.rule, this._found, this._group);

  int get start => _found.start;
  int get end => _found.end;
  String get text => _found.group(0)!;

  /// What a group within the rule has matched.
  String? group(int number) => _found.group(_group + number);
}

/// Searches for the first match among rules. After a match was turned down,
/// the search resumes at the same position with the rules after it.
class _Matcher {
  final List<_Rule> _rules;
  final _Expression _expression;
  final Map<int, _JoinedRules> _joined = <int, _JoinedRules>{};
  int _firstRule = 0;

  _Matcher(this._rules, this._expression);

  bool get isResuming => _firstRule != 0;

  void considerAll() => _firstRule = 0;

  _JoinedRules _from(int first) => _joined.putIfAbsent(
    first,
    () => _JoinedRules(_rules.skip(first).toList(), _expression),
  );

  _Match? search(String code, int start) {
    (int, _Match)? found = _from(_firstRule).search(code, start);
    if (isResuming && found?.$2.start != start) {
      found = _from(0).search(code, start + 1);
    }
    if (found == null) return null;
    _firstRule += found.$1 + 1;
    final int beginRules = _rules
        .where((_Rule rule) => rule.type == _RuleType.begin)
        .length;
    if (_firstRule == beginRules) considerAll();
    return found.$2;
  }
}

/// Several rules in one expression, each in a group of its own.
class _JoinedRules {
  final List<_Rule> _rules;
  final List<int> _groups = <int>[];
  late final RegExp _pattern;

  _JoinedRules(this._rules, _Expression expression) {
    int group = 1;
    final List<String> parts = <String>[];
    for (final _Rule rule in _rules) {
      _groups.add(group);
      parts.add('(${_shiftReferences(rule.pattern, group)})');
      group += _groupsIn(rule.pattern, expression) + 1;
    }
    _pattern = expression(parts.join('|'));
  }

  (int, _Match)? search(String code, int start) {
    if (_rules.isEmpty || start > code.length) return null;
    final RegExpMatch? match = _pattern.allMatches(code, start).firstOrNull;
    if (match == null) return null;
    final int position = _groups.indexWhere(
      (int group) => match.group(group) != null,
    );
    return (position, _Match(_rules[position], match, _groups[position]));
  }

  static final RegExp _reference = RegExp(
    r'\[(?:[^\\\]]|\\.)*\]|\\([1-9][0-9]*)|\\.',
  );

  static String _shiftReferences(String pattern, int offset) =>
      pattern.replaceAllMapped(_reference, (Match match) {
        final String? number = match.group(1);
        return number == null
            ? match.group(0)!
            : '\\${int.parse(number) + offset}';
      });
}

/// An open mode. The outermost frame belongs to the grammar itself.
class _Frame {
  final CompiledMode mode;
  final _Frame? parent;

  const _Frame(this.mode, this.parent);
}

/// Collects spans and joins neighbors of the same kind.
class SpanOutput {
  final List<CodeSpan> spans = <CodeSpan>[];

  void add(String text, List<TokenKind> kinds) {
    if (text.isEmpty) return;
    if (spans.isNotEmpty && _same(spans.last.kinds, kinds)) {
      spans.last = CodeSpan(spans.last.text + text, spans.last.kinds);
    } else {
      spans.add(CodeSpan(text, List<TokenKind>.unmodifiable(kinds)));
    }
  }

  static bool _same(List<TokenKind> a, List<TokenKind> b) {
    if (a.length != b.length) return false;
    for (int index = 0; index < a.length; index++) {
      if (a[index] != b[index]) return false;
    }
    return true;
  }
}

/// One pass over [_code] with one grammar.
class Highlighter {
  final String _code;
  final GrammarLookup _lookup;
  final SpanOutput _output;
  final List<TokenKind> _kinds;
  final Map<String, _Frame> _embedded = <String, _Frame>{};

  _Frame _top;
  String _buffer = '';

  Highlighter(CompiledMode grammar, this._code, this._lookup, this._output)
    : _kinds = <TokenKind>[],
      _top = _Frame(grammar, null);

  Highlighter._embedded(
    this._top,
    this._code,
    this._lookup,
    this._output,
    List<TokenKind> outer,
  ) : _kinds = <TokenKind>[...outer, ..._openKinds(_top)];

  static List<TokenKind> _openKinds(_Frame top) => <TokenKind>[
    if (top.parent case final _Frame parent) ...<TokenKind>[
      ..._openKinds(parent),
      ?top.mode.source.kind,
    ],
  ];

  void run() {
    int position = 0;
    bool resuming = false;
    _Match? previous;
    while (true) {
      final _Matcher matcher = _top.mode._matcher;
      if (!resuming) matcher.considerAll();
      resuming = false;
      final _Match? match = matcher.search(_code, position);
      if (match == null) break;
      _buffer += _code.substring(position, match.start);
      position = match.start;

      // A mode that would end where it began takes one character instead.
      if (previous?.rule.type == _RuleType.begin &&
          match.rule.type == _RuleType.end &&
          previous!.start == match.start &&
          match.text.isEmpty) {
        position = _pass(position);
        continue;
      }
      previous = match;
      switch (match.rule.type) {
        case _RuleType.begin when !_mayBegin(match):
          if (_top.mode._matcher.isResuming) {
            resuming = true;
          } else {
            _buffer += match.text[0];
            position++;
          }
        case _RuleType.begin:
          position += _begin(match);
        case _RuleType.end:
          final int? length = _finish(match);
          if (length == null) _buffer += match.text;
          position += length ?? match.text.length;
        case _RuleType.illegal when match.text.isEmpty:
          position = _pass(position);
        case _RuleType.illegal:
          _buffer += match.text;
          position += match.text.length;
      }
    }
    if (position < _code.length) _buffer += _code.substring(position);
    _flush();
  }

  /// Takes the character at [position] and returns the place after it.
  int _pass(int position) {
    if (position < _code.length) _buffer += _code[position];
    return position + 1;
  }

  bool _mayBegin(_Match match) {
    final Mode mode = match.rule.mode!.source;
    if (mode.onlyAtStart && match.start != 0) return false;
    if (mode.accepts?.call(_code, match.start, match.end) == false) {
      return false;
    }
    return mode.beginKeywords == null ||
        match.start == 0 ||
        _code[match.start - 1] != '.';
  }

  int _begin(_Match match) {
    final CompiledMode mode = match.rule.mode!;
    final Mode source = mode.source;
    if (source.endsAsBegun) mode._begun = match.group(1);
    if (source.excludeBegin || source.skip) _buffer += match.text;
    if (!source.skip) _flush();
    if (source.parts != null) {
      for (final (int group, TokenKind? kind) in mode._parts) {
        final String text = match.group(group)!;
        if (kind == null) {
          _addWithKeywords(text);
        } else {
          _output.add(text, <TokenKind>[..._kinds, kind]);
        }
      }
    } else if (!source.returnBegin && !source.excludeBegin && !source.skip) {
      _buffer = match.text;
    }
    _open(mode);
    return source.returnBegin ? 0 : match.text.length;
  }

  void _open(CompiledMode mode) {
    if (mode.source.kind case final TokenKind kind) _kinds.add(kind);
    _top = _Frame(mode, _top);
  }

  /// Closes the modes that end at [match]. Null when none does.
  int? _finish(_Match match) {
    final _Frame? ending = _endingFrame(match);
    if (ending == null) return null;
    final Mode source = _top.mode.source;
    if (!source.returnEnd && !source.excludeEnd) _buffer += match.text;
    if (!source.skip) _flush();
    if (source.excludeEnd) _buffer = match.text;
    final _Frame? outer = ending.parent;
    while (!identical(_top, outer)) {
      if (_top.mode.source.kind != null) _kinds.removeLast();
      _top = _top.parent!;
    }
    if (ending.mode._starts case final CompiledMode next) _open(next);
    return source.returnEnd ? 0 : match.text.length;
  }

  _Frame? _endingFrame(_Match match) {
    final String rest = _code.substring(match.start);
    _Frame? frame = _top;
    while (frame != null && frame.parent != null) {
      final CompiledMode mode = frame.mode;
      final bool ends =
          mode._hasEnd &&
          mode._end.matchAsPrefix(rest) != null &&
          (!mode.source.endsAsBegun || mode._begun == match.group(1));
      if (ends) {
        while (frame!.mode.source.endsParent) {
          frame = frame.parent;
        }
        return frame;
      }
      if (!mode.source.endsWithParent) return null;
      frame = frame.parent;
    }
    return null;
  }

  void _flush() {
    final String text = _buffer;
    _buffer = '';
    if (text.isEmpty) return;
    final String? language = _top.mode.source.language;
    final CompiledMode? embedded = language == null ? null : _lookup(language);
    if (embedded != null) {
      final Highlighter inner = Highlighter._embedded(
        _embedded[language!] ?? _Frame(embedded, null),
        text,
        _lookup,
        _output,
        _kinds,
      )..run();
      _embedded[language] = inner._top;
    } else if (_top.mode._keywords.isEmpty) {
      _output.add(text, _kinds);
    } else {
      _addWithKeywords(text);
    }
  }

  void _addWithKeywords(String text) {
    final CompiledMode mode = _top.mode;
    int written = 0;
    for (final Match word in mode._keywordPattern.allMatches(text)) {
      final TokenKind? kind = mode._keywords[mode._folded(word.group(0)!)];
      if (kind == null) continue;
      _output
        ..add(text.substring(written, word.start), _kinds)
        ..add(word.group(0)!, <TokenKind>[..._kinds, kind]);
      written = word.end;
    }
    _output.add(text.substring(written), _kinds);
  }
}
