import 'dart:convert';
import 'dart:io';

import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:arcane_lexicon_core/compiler.dart';
import 'package:test/test.dart';

import 'support/block_html.dart';

List<(String, String)> _pairs(CodeBlock block) => <(String, String)>[
  for (final CodeSpan span in block.spans) (span.text, '${span.kinds}'),
];

void main() {
  final List<Map<String, Object?>> samples =
      (jsonDecode(File('test/data/markdown_samples.json').readAsStringSync())
              as List<Object?>)
          .cast<Map<String, Object?>>();

  for (final Map<String, Object?> sample in samples) {
    test('reads back what it wrote for ${sample['name']}', () {
      final List<Block> blocks = parseBlocks(sample['markdown']! as String);
      final String encoded = encodeBlocks(blocks);
      final List<Block> decoded = decodeBlocks(encoded);
      expect(blocksToHtml(decoded), blocksToHtml(blocks));
      expect(encodeBlocks(decoded), encoded);
    });
  }

  test('writes plain text without decoration', () {
    expect(
      encodeBlocks(parseBlocks('- one\n- **two**')),
      '[["ul",["one"],[["t",["b","two"]]]]]',
    );
  });

  group('writes the runs of code', () {
    List<Block> code(String language, String text) =>
        parseBlocks('```$language\n$text\n```');

    test('as length and kind behind the language', () {
      expect(
        encodeBlocks(code('yaml', 'port: 25565 # default')),
        r'[["pre","port: 25565 # default","yaml","5a1.5n1.9c"]]',
      );
    });

    test('with the kinds from the outside in', () {
      final CodeBlock decoded =
          decodeBlocks(encodeBlocks(code('dart', r"a('b ${c.d} e');"))).single
              as CodeBlock;
      expect(_pairs(decoded), <(String, String)>[
        ('a(', '${<TokenKind>[]}'),
        ("'b ", '${<TokenKind>[TokenKind.string]}'),
        (r'${c.d}', '${<TokenKind>[TokenKind.string, TokenKind.subst]}'),
        (" e'", '${<TokenKind>[TokenKind.string]}'),
        (');', '${<TokenKind>[]}'),
      ]);
    });

    test('but none for text that is plain to its end', () {
      expect(
        encodeBlocks(code('text', 'plain text')),
        '[["pre","plain text","text"]]',
      );
      expect(
        encodeBlocks(code('dart', 'final a = b;')),
        '[["pre","final a = b;","dart","5k"]]',
      );
      final CodeBlock decoded =
          decodeBlocks('[["pre","final a = b;","dart","5k"]]').single
              as CodeBlock;
      expect(decoded.spans.last.text, ' a = b;');
      expect(decoded.spans.last.kinds, isEmpty);
    });

    test('that fit every sample of highlight.js', () {
      final List<Map<String, Object?>> samples =
          (jsonDecode(
                    File('test/data/highlight_samples.json').readAsStringSync(),
                  )
                  as List<Object?>)
              .cast<Map<String, Object?>>();
      for (final Map<String, Object?> sample in samples) {
        final String text = sample['code']! as String;
        final CodeBlock block = CodeBlock(
          text,
          spans: highlightCode(text, language: sample['language'] as String?),
        );
        final CodeBlock decoded =
            decodeBlocks(encodeBlocks(<Block>[block])).single as CodeBlock;
        expect(_pairs(decoded), _pairs(block));
      }
    });

    test('and knows every kind by a letter of its own', () {
      expect(<String>{
        for (final TokenKind kind in TokenKind.values) kind.letter,
      }, hasLength(TokenKind.values.length));
      expect(
        TokenKind.values.map((TokenKind kind) => kind.letter),
        everyElement(matches(RegExp(r'^[a-zA-Z]$'))),
      );
    });
  });

  test('rejects unknown codes', () {
    expect(() => decodeBlocks('[["pre","a","b","1?"]]'), throwsFormatException);
    expect(() => decodeBlocks('[["nope"]]'), throwsFormatException);
    expect(() => decodeBlocks('[["p",["nope"]]]'), throwsFormatException);
  });
}
