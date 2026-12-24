import 'dart:async';

import 'package:arcane_lexicon_core/arcane_lexicon_core.dart';

/// Where a reader takes its pages from.
abstract interface class LexiconLibrary {
  /// The navigation. Its pages may lack their content.
  LexiconBook get book;

  /// A page with its content, or null where the site has none at [route].
  FutureOr<LexiconPage?> page(String route);

  /// What search looks through once the reader enters the search field. Until
  /// it is there, search knows the details in [book].
  FutureOr<List<SearchEntry>> searchIndex();
}

/// A library that has the whole book at hand.
final class BookLibrary implements LexiconLibrary {
  @override
  final LexiconBook book;

  const BookLibrary(this.book);

  @override
  LexiconPage? page(String route) => book.page(route);

  @override
  List<SearchEntry> searchIndex() => book.searchIndex;
}
