import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';
import 'package:test/test.dart';

void main() {
  const home = LexiconPage(id: 'jaspr', title: 'Home', body: 'Button examples');
  const guide = LexiconPage(
    id: 'jaspr/docs',
    title: 'Guide',
    body: 'Notes',
    isIndex: true,
  );
  const button = LexiconPage(
    id: 'jaspr/docs/button',
    title: 'Button',
    description: 'Trigger an action',
    section: 'Components',
    component: 'action-button',
    tags: ['primary'],
    body: 'Choose a style.',
  );
  const grouping = LexiconPage(
    id: 'jaspr/docs/button-group',
    title: 'Button group',
    body: 'Choose a style.',
  );
  const example = LexiconPage(
    id: 'lexicon/guide/a page',
    title: 'Example',
    body: 'Example',
  );
  final book = LexiconBook(const [home, guide, grouping, button, example]);

  test(
    'search ranks metadata ahead of prose and keeps reading order on ties',
    () {
      expect(book.search('  BUTTon '), [button, grouping, home]);
      expect(book.search('action_button'), [button]);
      expect(book.search('primary choose components'), [button]);
      expect(book.search('trigger missing'), isEmpty);
      expect(book.search('choose'), [grouping, button]);
      expect(book.search(' '), book.pages);
    },
  );

  test(
    'page IDs are unique and the page list cannot change under the index',
    () {
      final input = [home];
      final snapshot = LexiconBook(input);
      input.clear();
      expect(snapshot.pages, [home]);
      expect(() => snapshot.pages.clear(), throwsUnsupportedError);
      expect(() => LexiconBook(const [home, home]), throwsArgumentError);
    },
  );

  test('resolve uses directory context and respects collection roots', () {
    expect(book.resolve(guide, './button.md#usage'), button);
    expect(book.resolve(button, 'button-group.html?lang=en'), grouping);
    expect(book.resolve(button, './index.md'), guide);
    expect(book.resolve(button, '../index.md'), home);
    expect(book.resolve(button, '/'), home);
    expect(book.resolve(button, '#style'), button);
    expect(book.resolve(button, '/arcane_jaspr/docs/'), guide);
    expect(book.resolve(button, '/arcane_lexicon/guide/a%20page'), example);
    expect(book.resolve(example, '/guide/a%20page'), example);
    expect(book.resolve(example, '/jaspr/docs/button'), button);
    for (final href in [
      '//example.com/docs',
      'https://example.com/docs',
      'mailto:help@example.com',
      '../../jaspr',
      '/missing',
      '/docs%2Fbutton',
      '/%ff',
    ]) {
      expect(book.resolve(button, href), isNull, reason: href);
    }
  });
}
