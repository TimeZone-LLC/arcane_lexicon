import '../../../model/token.dart';
import '../mode.dart';

/// INI files, TOML and Java properties.
Grammar iniGrammar() {
  final Mode numbers = Mode(
    kind: TokenKind.number,
    variants: <Mode>[
      Mode(begin: r'([+-]+)?[\d]+_[\d_]+'),
      Mode(begin: r'\b\d+(\.\d+)?'),
    ],
  );
  final Mode comments = comment(
    variants: <Mode>[
      Mode(begin: ';', end: r'$'),
      Mode(begin: '#', end: r'$'),
    ],
  );
  final Mode variables = Mode(
    kind: TokenKind.variable,
    variants: <Mode>[
      Mode(begin: r'\$[\w\d"][\w\d_]*'),
      Mode(begin: r'\$\{(.*?)\}'),
    ],
  );
  final Mode literals = Mode(
    kind: TokenKind.literal,
    begin: r'\bon|off|true|false|yes|no\b',
  );
  final Mode strings = Mode(
    kind: TokenKind.string,
    contains: <Mode>[backslashEscape],
    variants: <Mode>[
      Mode(begin: "'''", end: "'''"),
      Mode(begin: '"""', end: '"""'),
      Mode(begin: '"', end: '"'),
      Mode(begin: "'", end: "'"),
    ],
  );
  final Mode array = Mode(
    begin: r'\[',
    end: r'\]',
    contains: <Mode>[
      comments,
      literals,
      variables,
      strings,
      numbers,
      Mode.self,
    ],
  );
  const String key =
      r'(?:[A-Za-z0-9_-]+|"(\\"|[^"])*"|'
      "'[^']*')";
  return Grammar(
    ignoreCase: true,
    Mode(
      illegal: r'\S',
      contains: <Mode>[
        comments,
        Mode(kind: TokenKind.section, begin: r'\[+', end: r'\]+'),
        Mode(
          kind: TokenKind.attr,
          begin:
              '$key(\\s*\\.\\s*$key)*'
              r'(?=\s*=\s*[^#\s])',
          starts: Mode(
            end: r'$',
            contains: <Mode>[
              comments,
              array,
              literals,
              variables,
              strings,
              numbers,
            ],
          ),
        ),
      ],
    ),
  );
}

Grammar yamlGrammar() {
  const String literals = 'true false yes no null';
  const String tagCharacters = r"[\w#;/?:@&=+$,.~*'()[\]]+";
  const String key = r'\w[\w :\/.-]*';
  const String keyEnd = ':(?=[ \t]|\$)';

  final Mode keys = Mode(
    kind: TokenKind.attr,
    variants: <Mode>[
      Mode(begin: '$key$keyEnd'),
      Mode(begin: '"$key"$keyEnd'),
      Mode(begin: "'$key'$keyEnd"),
    ],
  );
  final Mode templateVariables = Mode(
    kind: TokenKind.templateVariable,
    variants: <Mode>[
      Mode(begin: r'\{\{', end: r'\}\}'),
      Mode(begin: r'%\{', end: r'\}'),
    ],
  );
  Mode strings(String unquoted) => Mode(
    kind: TokenKind.string,
    variants: <Mode>[
      Mode(begin: "'", end: "'"),
      Mode(begin: '"', end: '"'),
      Mode(begin: unquoted),
    ],
    contains: <Mode>[backslashEscape, templateVariables],
  );

  final Mode value = Mode(
    end: ',',
    endsWithParent: true,
    excludeEnd: true,
    keywords: const <TokenKind, String>{TokenKind.keyword: literals},
  );
  final List<Mode> modes = <Mode>[
    keys,
    Mode(kind: TokenKind.meta, begin: r'^---\s*$'),
    Mode(
      kind: TokenKind.string,
      begin: r'[\|>]([1-9]?[+-])?[ ]*\n( +)[^ ][^\n]*\n(\2[^\n]+\n?)*',
    ),
    Mode(
      begin: '<%[%=-]?',
      end: '[%-]?%>',
      language: 'ruby',
      excludeBegin: true,
      excludeEnd: true,
    ),
    for (final String tag in <String>[
      '!\\w+!$tagCharacters',
      '!<$tagCharacters>',
      '!$tagCharacters',
      '!!$tagCharacters',
    ])
      Mode(kind: TokenKind.type, begin: tag),
    Mode(kind: TokenKind.meta, begin: '&$identifierOrUnderscore\$'),
    Mode(kind: TokenKind.meta, begin: '\\*$identifierOrUnderscore\$'),
    Mode(kind: TokenKind.bullet, begin: r'-(?=[ ]|$)'),
    hashComment,
    Mode(
      beginKeywords: literals,
      keywords: const <TokenKind, String>{TokenKind.literal: literals},
    ),
    Mode(
      kind: TokenKind.number,
      begin:
          r'\b[0-9]{4}(-[0-9][0-9]){0,2}'
          r'([Tt \t][0-9][0-9]?(:[0-9][0-9]){2})?'
          r'(\.[0-9]*)?'
          r'([ \t])*(Z|[-+][0-9][0-9]?(:[0-9][0-9])?)?\b',
    ),
    Mode(kind: TokenKind.number, begin: '$cNumberPattern\\b'),
    for (final (String begin, String end) in const <(String, String)>[
      (r'\{', r'\}'),
      (r'\[', r'\]'),
    ])
      Mode(begin: begin, end: end, contains: <Mode>[value], illegal: r'\n'),
  ];
  value.contains
    ..addAll(modes)
    ..add(strings(r'[^\s,{}[\]]+'));
  return Grammar(
    ignoreCase: true,
    Mode(contains: <Mode>[...modes, strings(r'\S+')]),
  );
}

Grammar jsonGrammar() {
  const String literals = 'true false null';
  return Grammar(
    Mode(
      keywords: const <TokenKind, String>{TokenKind.literal: literals},
      illegal: r'\S',
      contains: <Mode>[
        Mode(kind: TokenKind.attr, begin: r'"(\\.|[^\\"\r\n])*"(?=\s*:)'),
        Mode(kind: TokenKind.punctuation, begin: r'[{}[\],:]'),
        doubleQuotedString,
        Mode(kind: TokenKind.literal, beginKeywords: literals),
        cNumber,
        lineComment,
        blockComment,
      ],
    ),
  );
}
