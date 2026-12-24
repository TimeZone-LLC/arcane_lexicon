/// Build-time tools that read Markdown content. Applications import
/// `arcane_lexicon_core.dart` and ship the compiled book.
library;

export 'src/compiler/block_builder.dart' show parseBlocks;
export 'src/compiler/content_reader.dart' show compileBook;
export 'src/compiler/encoder.dart' show encodeBlocks;
export 'src/compiler/generator.dart' show generateBook;
export 'src/compiler/highlight/highlight.dart' show highlightCode;
