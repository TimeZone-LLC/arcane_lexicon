import '../../../model/token.dart';
import '../mode.dart';

const String _keywords =
    'as in of if for while finally var new function do return void else break '
    'catch instanceof with throw case default try switch continue typeof '
    'delete let yield const class debugger async await static import from '
    'export extends';
const String _typedKeywords =
    'type namespace interface public private protected implements declare '
    'abstract readonly enum override';
const String _literals = 'true false null undefined NaN Infinity';
const String _globals =
    'setInterval setTimeout clearInterval clearTimeout require exports eval '
    'isFinite isNaN parseFloat parseInt decodeURI decodeURIComponent encodeURI '
    'encodeURIComponent escape unescape';
const String _classes =
    'Object Function Boolean Symbol Math Date Number BigInt String RegExp '
    'Array Float32Array Float64Array Int8Array Uint8Array Uint8ClampedArray '
    'Int16Array Int32Array Uint16Array Uint32Array BigInt64Array '
    'BigUint64Array Set Map WeakSet WeakMap ArrayBuffer SharedArrayBuffer '
    'Atomics DataView JSON Promise Generator GeneratorFunction AsyncFunction '
    'Reflect Proxy Intl WebAssembly Error EvalError InternalError RangeError '
    'ReferenceError SyntaxError TypeError URIError';
const String _types =
    'any void number boolean string object never symbol bigint unknown';
const String _variables =
    'arguments this super console window document localStorage sessionStorage '
    'module global';

const String _name = r'[A-Za-z$_][0-9A-Za-z$_]*';

/// Parentheses with up to two more levels of them inside.
const String _parentheses = r'\([^()]*(\([^()]*(\([^()]*\)[^()]*)*\)[^()]*)*\)';
const String _arrowFunction = '($_parentheses|$identifierOrUnderscore)\\s*=>';

/// What can stand before a value.
const String _beforeValue =
    r'!|!=|!==|%|%=|&|&&|&=|\*|\*=|\+|\+=|,|-|-=|/=|/|:|;|<<|<<=|<=|<|===|==|='
    r'|>>>=|>>=|>=|>>>|>>|>|\?|\[|\{|\(|\^|\^=|\||\|=|\|\||~';

const String _digits = '[0-9](_?[0-9])*';
const String _integer = '0|[1-9](_?[0-9])*|0[0-7]*[89][0-9]*';
const String _fraction = '\\.($_digits)';

const String _tagStart = r'<[A-Za-z0-9\\._:-]+';
const String _tagEnd = r'\/[A-Za-z0-9\\._:-]+>|\/>';
final RegExp _typeParameter = RegExp(r'\s*=|\s+extends\s+');

/// Whether the `<name` from [start] to [end] opens an element of JSX. It can be
/// a type parameter or a comparison as well.
bool _opensElement(String code, int start, int end) {
  if (code.startsWith(RegExp('[<,]'), end)) return false;
  if (code.startsWith('>', end) &&
      !code.contains('</${code.substring(start + 1, end)}', end)) {
    return false;
  }
  return _typeParameter.matchAsPrefix(code, end) == null;
}

/// JavaScript with JSX.
Grammar javascriptGrammar() => _scriptGrammar(typed: false);

Grammar typescriptGrammar() => _scriptGrammar(typed: true);

Grammar _scriptGrammar({required bool typed}) {
  final Keywords keywords = <TokenKind, String>{
    TokenKind.keyword: typed ? '$_keywords $_typedKeywords' : _keywords,
    TokenKind.literal: _literals,
    TokenKind.builtIn: '$_globals $_classes${typed ? ' $_types' : ''}',
    TokenKind.languageVariable: _variables,
  };
  Mode code({
    TokenKind? kind,
    required String begin,
    required String end,
    bool excludesEnds = false,
    List<Mode>? contains,
  }) => Mode(
    kind: kind,
    begin: begin,
    end: end,
    excludeBegin: excludesEnds,
    excludeEnd: excludesEnds,
    keywords: keywords,
    keywordPattern: _name,
    contains: contains,
  );

  // Strings and the code in them.
  final Mode substitution = code(
    kind: TokenKind.subst,
    begin: r'\$\{',
    end: r'\}',
  );
  Mode template(String tag, [String? language]) => Mode(
    begin: '$tag`',
    starts: Mode(
      end: '`',
      language: language,
      contains: <Mode>[backslashEscape, substitution],
    ),
  );
  final List<Mode> comments = <Mode>[
    comment(
      begin: r'\/\*\*(?!\/)',
      end: r'\*/',
      contains: <Mode>[
        Mode(
          begin: '(?=@[A-Za-z]+)',
          contains: <Mode>[
            Mode(kind: TokenKind.doctag, begin: '@[A-Za-z]+'),
            Mode(
              kind: TokenKind.type,
              begin: r'\{',
              end: r'\}',
              excludeBegin: true,
              excludeEnd: true,
            ),
            Mode(
              kind: TokenKind.variable,
              begin: '$_name(?=\\s*(-)|\$)',
              endsParent: true,
            ),
            Mode(begin: r'(?=[^\n])\s'),
          ],
        ),
      ],
    ),
    blockComment,
    lineComment,
  ];
  final Mode number = Mode(
    kind: TokenKind.number,
    variants: <Mode>[
      Mode(
        begin:
            '(\\b($_integer)(($_fraction)|\\.)?|($_fraction))'
            '[eE][+-]?($_digits)\\b',
      ),
      Mode(begin: '\\b($_integer)\\b(($_fraction)\\b|\\.)?|($_fraction)\\b'),
      Mode(begin: r'\b(0|[1-9](_?[0-9])*)n\b'),
      Mode(begin: r'\b0[xX][0-9a-fA-F](_?[0-9a-fA-F])*n?\b'),
      Mode(begin: r'\b0[bB][0-1](_?[0-1])*n?\b'),
      Mode(begin: r'\b0[oO][0-7](_?[0-7])*n?\b'),
      Mode(begin: r'\b0[0-7]+n?\b'),
    ],
  );
  final List<Mode> values = <Mode>[
    singleQuotedString,
    doubleQuotedString,
    template('html', 'xml'),
    template('css', 'css'),
    template('gql'),
    Mode(
      kind: TokenKind.string,
      begin: '`',
      end: '`',
      contains: <Mode>[backslashEscape, substitution],
    ),
  ];
  final List<Mode> numbers = <Mode>[Mode(begin: r'\$\d+'), number];
  final List<Mode> inBraces = <Mode>[...values, ...numbers];
  substitution.contains.addAll(<Mode>[
    ...inBraces,
    code(begin: r'\{', end: r'\}', contains: <Mode>[Mode.self, ...inBraces]),
  ]);

  // Functions and classes.
  final List<Mode> inParentheses = <Mode>[
    ...comments,
    ...substitution.contains,
  ];
  final Mode decorator = Mode(kind: TokenKind.meta, begin: '@$_name');
  final Mode parameters = code(
    kind: TokenKind.params,
    begin: r'\(',
    end: r'\)',
    excludesEnds: true,
    contains: <Mode>[
      ...inParentheses,
      code(
        begin: r'\(',
        end: r'\)',
        contains: <Mode>[Mode.self, ...inParentheses],
      ),
      if (typed) decorator,
    ],
  );
  final Mode className = Mode(
    kind: TokenKind.titleClass,
    begin:
        r'\bJSON|\b[A-Z][a-z]+([A-Z][a-z]*|\d)*'
        r'|\b[A-Z]{2,}([A-Z][a-z]+|\d)+([A-Z][a-z]*)*'
        r'|\b[A-Z]{2,}[a-z]+([A-Z][a-z]+|\d)*([A-Z][a-z]*)*',
  );
  Mode shebang(String begin) =>
      Mode(kind: TokenKind.meta, begin: begin, end: r'$', onlyAtStart: true);

  // JSX.
  final Mode innerElement = Mode(
    begin: _tagStart,
    end: _tagEnd,
    skip: true,
    contains: <Mode>[Mode.self],
  );
  Mode element(
    String begin, {
    String? end,
    bool Function(String code, int start, int end)? accepts,
  }) => Mode(
    begin: begin,
    end: end,
    accepts: accepts,
    language: 'xml',
    contains: <Mode>[innerElement],
  );

  return Grammar(
    Mode(
      keywords: keywords,
      keywordPattern: _name,
      illegal: r'#(?![$_A-z])',
      contains: <Mode>[
        shebang(typed ? r'^#![ ]*\/' : r'^#![ ]*\/.*\bnode\b.*'),
        Mode(
          kind: TokenKind.meta,
          begin: typed
              ? r'''^\s*['"]use strict['"]'''
              : r'''^\s*['"]use (strict|asm)['"]''',
        ),
        ...values,
        ...comments,
        ...numbers,
        className,
        Mode(kind: TokenKind.attr, begin: '$_name(?=:)'),
        Mode(
          parts: const <(String, TokenKind?)>[
            ('const|var|let', TokenKind.keyword),
            (r'\s+', null),
            (_name, TokenKind.titleFunction),
            (r'\s*', null),
            (r'=\s*', null),
            (r'(async\s*)?', null),
            ('(?=$_arrowFunction)', null),
          ],
          contains: <Mode>[parameters],
        ),
        Mode(
          begin: '($_beforeValue|\\b(case|return|throw)\\b)\\s*',
          keywords: const <TokenKind, String>{
            TokenKind.keyword: 'return throw case',
          },
          contains: <Mode>[
            ...comments,
            Mode(
              kind: TokenKind.regexp,
              begin: r'\/(?=[^/\n]*\/)',
              end: r'\/[gimuy]*',
              contains: <Mode>[
                backslashEscape,
                Mode(
                  begin: r'\[',
                  end: r'\]',
                  contains: <Mode>[backslashEscape],
                ),
              ],
            ),
            Mode(
              kind: TokenKind.function,
              begin: _arrowFunction,
              end: r'\s*=>',
              returnBegin: true,
              contains: <Mode>[
                Mode(kind: TokenKind.params, begin: identifierOrUnderscore),
                Mode(begin: r'\(\s*\)', skip: true),
                parameters,
              ],
            ),
            Mode(begin: ','),
            Mode(begin: r'\s+'),
            element('<>', end: '</>'),
            element(r'<[A-Za-z0-9\\._:-]+\s*\/>'),
            element(_tagStart, end: _tagEnd, accepts: _opensElement),
          ],
        ),
        for (final List<(String, TokenKind?)> parts
            in const <List<(String, TokenKind?)>>[
              <(String, TokenKind?)>[
                ('function', TokenKind.keyword),
                (r'\s+', null),
                (_name, TokenKind.titleFunction),
                (r'(?=\s*\()', null),
              ],
              <(String, TokenKind?)>[
                ('function', TokenKind.keyword),
                (r'\s*(?=\()', null),
              ],
            ])
          Mode(parts: parts, illegal: '%', contains: <Mode>[parameters]),
        Mode(beginKeywords: 'while if switch catch for'),
        Mode(
          begin: '\\b(?!function)$identifierOrUnderscore$_parentheses\\s*\\{',
          returnBegin: true,
          contains: <Mode>[
            parameters,
            Mode(kind: TokenKind.titleFunction, begin: _name),
          ],
        ),
        Mode(begin: r'\.\.\.'),
        Mode(
          kind: TokenKind.property,
          begin: '\\.(?=$_name(?![0-9A-Za-z\$_(]))',
          end: _name,
          excludeBegin: true,
          keywords: const <TokenKind, String>{TokenKind.keyword: 'prototype'},
        ),
        Mode(begin: '\\\$$_name'),
        Mode(
          parts: const <(String, TokenKind?)>[
            (r'\bconstructor(?=\s*\()', TokenKind.titleFunction),
          ],
          contains: <Mode>[parameters],
        ),
        Mode(
          kind: TokenKind.titleFunction,
          begin:
              '\\b(?!${_globals.replaceAll(' ', '|')}|super|import)'
              '$_name(?=\\()',
        ),
        Mode(kind: TokenKind.constant, begin: r'\b[A-Z][A-Z_0-9]+\b'),
        Mode(
          parts: const <(String, TokenKind?)>[
            ('class', TokenKind.keyword),
            (r'\s+', null),
            (_name, TokenKind.titleClass),
            (r'\s+', null),
            ('extends', TokenKind.keyword),
            (r'\s+', null),
            ('$_name(\\.$_name)*', TokenKind.titleInherited),
          ],
        ),
        Mode(
          parts: const <(String, TokenKind?)>[
            ('class', TokenKind.keyword),
            (r'\s+', null),
            (_name, TokenKind.titleClass),
          ],
        ),
        Mode(
          parts: const <(String, TokenKind?)>[
            ('get|set', TokenKind.keyword),
            (r'\s+', null),
            (_name, TokenKind.titleFunction),
            (r'(?=\()', null),
          ],
          contains: <Mode>[
            Mode(begin: r'\(\)'),
            parameters,
          ],
        ),
        Mode(begin: r'\$[(.]'),
        if (typed) ...<Mode>[
          decorator,
          Mode(
            beginKeywords: 'namespace',
            end: r'\{',
            excludeEnd: true,
            contains: <Mode>[className],
          ),
          Mode(
            beginKeywords: 'interface',
            end: r'\{',
            excludeEnd: true,
            keywords: const <TokenKind, String>{
              TokenKind.keyword: 'interface extends',
              TokenKind.builtIn: _types,
            },
            contains: <Mode>[className],
          ),
        ],
      ],
    ),
  );
}
