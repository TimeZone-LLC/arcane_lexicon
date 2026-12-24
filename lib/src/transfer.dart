/// The ids of what a page hands from the server to the browser.
abstract final class TransferIds {
  /// The element around the reader.
  static const String reader = 'reader';

  /// The navigation as `encodeNav` writes it.
  static const String nav = 'lexicon-nav';

  /// The blocks of the page, with its route in the attribute [route].
  static const String page = 'lexicon-page';
  static const String route = 'data-route';
}
