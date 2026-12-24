import '../../../model/token.dart';
import '../mode.dart';

Grammar markdownGrammar() {
  final Mode html = Mode(begin: r'<\/?[A-Za-z_]', end: '>', language: 'xml');
  final Mode link = Mode(
    returnBegin: true,
    variants: <Mode>[
      Mode(begin: r'\[.+?\]\[.*?\]'),
      Mode(
        begin: r'\[.+?\]\(((data|javascript|mailto):|(?:http|ftp)s?:\/\/).*?\)',
      ),
      Mode(begin: r'\[.+?\]\([A-Za-z][A-Za-z0-9+.-]*:\/\/.*?\)'),
      Mode(begin: r'\[.+?\]\([./?&#].*?\)'),
      Mode(begin: r'\[.*?\]\(.*?\)'),
    ],
    contains: <Mode>[
      Mode(begin: r'\[(?=\])'),
      Mode(
        kind: TokenKind.string,
        begin: r'\[',
        end: r'\]',
        excludeBegin: true,
        returnEnd: true,
      ),
      Mode(
        kind: TokenKind.link,
        begin: r'\]\(',
        end: r'\)',
        excludeBegin: true,
        excludeEnd: true,
      ),
      Mode(
        kind: TokenKind.symbol,
        begin: r'\]\[',
        end: r'\]',
        excludeBegin: true,
        excludeEnd: true,
      ),
    ],
  );

  Mode bold(List<Mode> contains) => Mode(
    kind: TokenKind.strong,
    contains: contains,
    variants: <Mode>[
      Mode(begin: r'_{2}(?!\s)', end: '_{2}'),
      Mode(begin: r'\*{2}(?!\s)', end: r'\*{2}'),
    ],
  );
  Mode italic(List<Mode> contains) => Mode(
    kind: TokenKind.emphasis,
    contains: contains,
    variants: <Mode>[
      Mode(begin: r'\*(?![*\s])', end: r'\*'),
      Mode(begin: r'_(?![_\s])', end: '_'),
    ],
  );
  final Mode boldText = bold(<Mode>[
    italic(<Mode>[html, link]),
    html,
    link,
  ]);
  final Mode italicText = italic(<Mode>[
    bold(<Mode>[html, link]),
    html,
    link,
  ]);
  final List<Mode> text = <Mode>[html, link, boldText, italicText];

  return Grammar(
    Mode(
      contains: <Mode>[
        Mode(
          kind: TokenKind.section,
          variants: <Mode>[
            Mode(begin: '^#{1,6}', end: r'$', contains: text),
            Mode(
              begin: r'(?=^.+?\n[=-]{2,}$)',
              contains: <Mode>[
                Mode(begin: r'^[=-]*$'),
                Mode(begin: '^', end: r'\n', contains: text),
              ],
            ),
          ],
        ),
        html,
        Mode(
          kind: TokenKind.bullet,
          begin: '^[ \t]*([*+-]|(\\d+\\.))(?=\\s+)',
          end: r'\s+',
          excludeEnd: true,
        ),
        boldText,
        italicText,
        Mode(kind: TokenKind.quote, begin: r'^>\s+', end: r'$', contains: text),
        Mode(
          kind: TokenKind.code,
          variants: <Mode>[
            Mode(begin: r'(`{3,})[^`](.|\n)*?\1`*[ ]*'),
            Mode(begin: r'(~{3,})[^~](.|\n)*?\1~*[ ]*'),
            Mode(begin: '```', end: r'```+[ ]*$'),
            Mode(begin: '~~~', end: r'~~~+[ ]*$'),
            Mode(begin: '`.+?`'),
            Mode(
              begin: r'(?=^( {4}|\t))',
              contains: <Mode>[Mode(begin: r'^( {4}|\t)', end: r'(\n)$')],
            ),
          ],
        ),
        Mode(begin: r'^[-\*]{3,}', end: r'$'),
        link,
        Mode(
          begin: r'^\[[^\n]+\]:',
          returnBegin: true,
          contains: <Mode>[
            Mode(
              kind: TokenKind.symbol,
              begin: r'\[',
              end: r'\]',
              excludeBegin: true,
              excludeEnd: true,
            ),
            Mode(
              kind: TokenKind.link,
              begin: r':\s*',
              end: r'$',
              excludeBegin: true,
            ),
          ],
        ),
      ],
    ),
  );
}

/// HTML and XML. The contents of `style` and `script` stay plain.
Grammar xmlGrammar() {
  const String tagName = r'[\p{L}_](?:[\p{L}0-9_.-]*:)?[\p{L}0-9_.-]*';
  final Mode entity = Mode(
    kind: TokenKind.symbol,
    begin: '&[a-z]+;|&#[0-9]+;|&#x[a-f0-9]+;',
  );
  final List<Mode> metaWords = <Mode>[
    Mode(kind: TokenKind.keyword, begin: '#?[a-z_][a-z1-9_-]+', illegal: r'\n'),
  ];
  final Mode metaKeywords = Mode(begin: r'\s', contains: metaWords);
  final Mode metaGroup = Mode(begin: r'\(', end: r'\)', contains: metaWords);
  final Mode attributes = Mode(
    endsWithParent: true,
    illegal: '<',
    contains: <Mode>[
      Mode(kind: TokenKind.attr, begin: r'[\p{L}0-9._:-]+'),
      Mode(
        begin: r'=\s*',
        contains: <Mode>[
          Mode(
            kind: TokenKind.string,
            endsParent: true,
            variants: <Mode>[
              Mode(begin: '"', end: '"', contains: <Mode>[entity]),
              Mode(begin: "'", end: "'", contains: <Mode>[entity]),
              Mode(begin: r'''[^\s"'=<>`]+'''),
            ],
          ),
        ],
      ),
    ],
  );
  Mode rawElement(String name) => Mode(
    kind: TokenKind.tag,
    begin: '<$name(?=\\s|>)',
    end: '>',
    keywords: <TokenKind, String>{TokenKind.tagName: name},
    contains: <Mode>[attributes],
    starts: Mode(end: '<\\/$name>', returnEnd: true),
  );

  return Grammar(
    ignoreCase: true,
    unicode: true,
    Mode(
      contains: <Mode>[
        Mode(
          kind: TokenKind.meta,
          begin: '<![a-z]',
          end: '>',
          contains: <Mode>[
            metaKeywords,
            doubleQuotedString,
            singleQuotedString,
            metaGroup,
            Mode(
              begin: r'\[',
              end: r'\]',
              contains: <Mode>[
                Mode(
                  kind: TokenKind.meta,
                  begin: '<![a-z]',
                  end: '>',
                  contains: <Mode>[
                    metaKeywords,
                    metaGroup,
                    doubleQuotedString,
                    singleQuotedString,
                  ],
                ),
              ],
            ),
          ],
        ),
        comment(begin: '<!--', end: '-->'),
        Mode(begin: r'<!\[CDATA\[', end: r'\]\]>'),
        entity,
        Mode(
          kind: TokenKind.meta,
          end: r'\?>',
          variants: <Mode>[
            Mode(begin: r'<\?xml', contains: <Mode>[doubleQuotedString]),
            Mode(begin: r'<\?[a-z][a-z0-9]+'),
          ],
        ),
        rawElement('style'),
        rawElement('script'),
        Mode(kind: TokenKind.tag, begin: r'<>|<\/>'),
        Mode(
          kind: TokenKind.tag,
          begin: '<(?=$tagName(?:\\/>|>|\\s))',
          end: r'\/?>',
          contains: <Mode>[
            Mode(kind: TokenKind.tagName, begin: tagName, starts: attributes),
          ],
        ),
        Mode(
          kind: TokenKind.tag,
          begin: '<\\/(?=$tagName>)',
          contains: <Mode>[
            Mode(kind: TokenKind.tagName, begin: tagName),
            Mode(begin: '>', endsParent: true),
          ],
        ),
      ],
    ),
  );
}
