import '../../model/token.dart';

/// Words that [Mode.keywords] marks.
typedef Keywords = Map<TokenKind, String>;

/// One lexical state of a grammar, in the terms of highlight.js 11.9: text
/// from a match of [begin] to a match of [end], within which only the modes in
/// [contains] can start.
class Mode {
  final TokenKind? kind;

  /// Null matches the empty string.
  final String? begin;
  final String? end;

  /// Expressions that start the mode one after the other in place of [begin],
  /// each with the kind of its text. What has no kind belongs to the mode
  /// around this one.
  final List<(String, TokenKind?)>? parts;

  /// Whether the code from `start` to `end`, a match of [begin], starts the mode.
  final bool Function(String code, int start, int end)? accepts;

  /// Grows after construction where modes contain each other.
  final List<Mode> contains;

  /// Alternatives that replace this mode. Each takes over what it leaves out.
  final List<Mode> variants;
  final Keywords? keywords;
  final String keywordPattern;

  /// Space-separated words that start the mode and are its keywords.
  final String? beginKeywords;

  /// Text that cannot occur here. It is passed over in one step.
  final String? illegal;

  /// Leave the match of [begin] or [end] outside of the mode.
  final bool excludeBegin;
  final bool excludeEnd;

  /// Read the match of [begin] or [end] again in the next mode.
  final bool returnBegin;
  final bool returnEnd;

  /// Leave all text to the mode around this one.
  final bool skip;

  /// End together with the mode around this one, or end it as well.
  final bool endsWithParent;
  final bool endsParent;

  /// Mode that follows this one.
  final Mode? starts;

  /// Grammar for the text of this mode.
  final String? language;

  /// Match [begin] only at the start of the code.
  final bool onlyAtStart;

  /// End only at the text that the first group of [begin] matched.
  final bool endsAsBegun;

  Mode({
    this.kind,
    this.begin,
    this.end,
    this.parts,
    this.accepts,
    List<Mode>? contains,
    this.variants = const <Mode>[],
    this.keywords,
    this.keywordPattern = r'\w+',
    this.beginKeywords,
    this.illegal,
    this.excludeBegin = false,
    this.excludeEnd = false,
    this.returnBegin = false,
    this.returnEnd = false,
    this.skip = false,
    this.endsWithParent = false,
    this.endsParent = false,
    this.starts,
    this.language,
    this.onlyAtStart = false,
    this.endsAsBegun = false,
  }) : contains = contains ?? <Mode>[];

  /// Stands for the mode whose [contains] lists it.
  static final Mode self = Mode();

  late final List<Mode> expanded = variants.isEmpty
      ? <Mode>[this]
      : variants.map(_merge).toList();

  Mode _merge(Mode variant) => Mode(
    kind: variant.kind ?? kind,
    begin: variant.begin ?? begin,
    end: variant.end ?? end,
    contains: variant.contains.isEmpty ? contains : variant.contains,
    keywords: keywords,
    keywordPattern: keywordPattern,
    illegal: variant.illegal ?? illegal,
    excludeBegin: excludeBegin,
    excludeEnd: excludeEnd,
    returnBegin: returnBegin,
    returnEnd: returnEnd,
    endsWithParent: endsWithParent,
    endsParent: endsParent,
    starts: starts,
    language: language,
  );

  bool get dependsOnParent =>
      endsWithParent || (starts?.dependsOnParent ?? false);
}

final class Grammar {
  final Mode root;
  final bool ignoreCase;
  final bool unicode;

  const Grammar(this.root, {this.ignoreCase = false, this.unicode = false});
}

const String identifier = r'[a-zA-Z]\w*';
const String identifierOrUnderscore = r'[a-zA-Z_]\w*';

final Mode backslashEscape = Mode(begin: r'\\[\s\S]');

final Mode singleQuotedString = Mode(
  kind: TokenKind.string,
  begin: "'",
  end: "'",
  illegal: r'\n',
  contains: <Mode>[backslashEscape],
);

final Mode doubleQuotedString = Mode(
  kind: TokenKind.string,
  begin: '"',
  end: '"',
  illegal: r'\n',
  contains: <Mode>[backslashEscape],
);

final Mode decimalNumber = Mode(
  kind: TokenKind.number,
  begin: r'\b\d+(\.\d+)?',
);

const String cNumberPattern =
    r'(-?)(\b0[xX][a-fA-F0-9]+|(\b\d+(\.\d*)?|\.\d+)([eE][-+]?\d+)?)';

final Mode cNumber = Mode(kind: TokenKind.number, begin: cNumberPattern);

/// A comment. Three words in a row are plain comment text, so that nothing in
/// them counts as a marker such as `TODO:`.
Mode comment({
  String? begin,
  String? end,
  List<Mode> contains = const <Mode>[],
  List<Mode> variants = const <Mode>[],
  String? language,
}) => Mode(
  kind: TokenKind.comment,
  begin: begin,
  end: end,
  variants: variants,
  language: language,
  contains: <Mode>[
    ...contains,
    Mode(
      kind: TokenKind.doctag,
      begin: '[ ]*(?=(TODO|FIXME|NOTE|BUG|OPTIMIZE|HACK|XXX):)',
      end: '(TODO|FIXME|NOTE|BUG|OPTIMIZE|HACK|XXX):',
      excludeBegin: true,
    ),
    Mode(
      begin:
          '[ ]+((?:I|a|is|so|us|to|at|if|in|it|on|'
          "[A-Za-z]+['](d|ve|re|ll|t|s|n)|[A-Za-z]+[-][a-z]+|"
          r'[A-Za-z][a-z]{2,})[.]?[:]?([.][ ]|[ ])){3}',
    ),
  ],
);

final Mode hashComment = comment(begin: '#', end: r'$');
final Mode lineComment = comment(begin: '//', end: r'$');
final Mode blockComment = comment(begin: r'/\*', end: r'\*/');
