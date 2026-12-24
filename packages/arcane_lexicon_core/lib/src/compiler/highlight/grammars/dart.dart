import '../../../model/token.dart';
import '../mode.dart';

const String _keywords =
    'abstract as assert async await base break case catch class const continue '
    'covariant default deferred do dynamic else enum export extends extension '
    'external factory false final finally for Function get hide if implements '
    'import in interface is late library mixin new null on operator part '
    'required rethrow return sealed set show static super switch sync this '
    'throw true try typedef var void when while with yield';

const String _types =
    'Comparable DateTime Duration Function Iterable Iterator List Map Match '
    'Object Pattern RegExp Set Stopwatch String StringBuffer StringSink Symbol '
    'Type Uri bool double int num Element ElementList';

const String _coreNames =
    'Never Null dynamic print document querySelector querySelectorAll window';

Grammar dartGrammar() {
  final Mode expression = Mode(
    kind: TokenKind.subst,
    begin: r'\$\{',
    end: r'\}',
    keywords: const <TokenKind, String>{
      TokenKind.keyword: 'true false null this is new super',
    },
  );
  final List<Mode> interpolated = <Mode>[
    backslashEscape,
    Mode(kind: TokenKind.subst, begin: r'\$[A-Za-z0-9_]+'),
    expression,
  ];
  final Mode string = Mode(
    kind: TokenKind.string,
    variants: <Mode>[
      Mode(begin: "r'''", end: "'''"),
      Mode(begin: 'r"""', end: '"""'),
      Mode(begin: "r'", end: "'", illegal: r'\n'),
      Mode(begin: 'r"', end: '"', illegal: r'\n'),
      Mode(begin: "'''", end: "'''", contains: interpolated),
      Mode(begin: '"""', end: '"""', contains: interpolated),
      Mode(begin: "'", end: "'", illegal: r'\n', contains: interpolated),
      Mode(begin: '"', end: '"', illegal: r'\n', contains: interpolated),
    ],
  );
  expression.contains.addAll(<Mode>[cNumber, string]);

  return Grammar(
    Mode(
      keywordPattern: r'[A-Za-z][A-Za-z0-9_]*\??',
      keywords: <TokenKind, String>{
        TokenKind.keyword: _keywords,
        TokenKind.builtIn:
            '$_types ${_types.replaceAll(' ', '? ')}? $_coreNames',
      },
      contains: <Mode>[
        string,
        comment(begin: r'\/\*\*(?!\/)', end: r'\*\/', language: 'markdown'),
        comment(
          begin: r'\/{3,} ?',
          end: r'$',
          contains: <Mode>[Mode(begin: '.', end: r'$', language: 'markdown')],
        ),
        lineComment,
        blockComment,
        Mode(
          kind: TokenKind.classDeclaration,
          beginKeywords: 'class interface',
          end: r'\{',
          excludeEnd: true,
          contains: <Mode>[
            Mode(beginKeywords: 'extends implements'),
            Mode(kind: TokenKind.title, begin: identifierOrUnderscore),
          ],
        ),
        cNumber,
        Mode(kind: TokenKind.meta, begin: '@[A-Za-z]+'),
        Mode(begin: '=>'),
      ],
    ),
  );
}
