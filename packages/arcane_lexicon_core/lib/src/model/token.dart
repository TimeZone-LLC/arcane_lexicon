/// Meaning of a piece of code. The names follow highlight.js, so its color
/// themes apply through [className].
enum TokenKind {
  attr('a'),
  attribute('A'),
  builtIn('b', 'built_in'),
  bullet('u'),
  classDeclaration('C', 'class'),
  code('o'),
  comment('c'),
  constant('O', 'variable constant_'),
  doctag('d'),
  emphasis('e'),
  function('f'),
  keyword('k'),
  languageVariable('V', 'variable language_'),
  link('h'),
  literal('l'),
  meta('m'),
  number('n'),
  params('p'),
  property('P'),
  punctuation('x'),
  quote('q'),
  regexp('r'),
  section('S'),
  selectorAttr('B', 'selector-attr'),
  selectorClass('D', 'selector-class'),
  selectorId('I', 'selector-id'),
  selectorPseudo('E', 'selector-pseudo'),
  selectorTag('G', 'selector-tag'),
  string('s'),
  strong('g'),
  subst('j'),
  symbol('y'),
  tag('t'),
  tagName('N', 'name'),
  templateVariable('T', 'template-variable'),
  title('i'),
  titleClass('K', 'title class_'),
  titleFunction('F', 'title function_'),
  titleInherited('H', 'title class_ inherited__'),
  type('Y'),
  variable('v');

  /// The letter for this kind in the encoded text of a page.
  final String letter;
  final String? _scope;

  const TokenKind(this.letter, [this._scope]);

  /// CSS class such as `hljs-built_in`. A narrower kind adds a class to that of
  /// the wider one: `hljs-title function_`.
  String get className => 'hljs-${_scope ?? name}';
}

/// A run of code with one meaning.
final class CodeSpan {
  final String text;

  /// Enclosing kinds from the outside in, such as a variable in a string.
  /// Empty for plain text.
  final List<TokenKind> kinds;

  const CodeSpan(this.text, [this.kinds = const <TokenKind>[]]);

  /// The innermost kind, or null for plain text.
  TokenKind? get kind => kinds.lastOrNull;
}
