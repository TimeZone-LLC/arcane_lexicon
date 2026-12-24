import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:arcane_lexicon/arcane_lexicon.dart';
import 'package:arcane_ui/arcane_ui.dart' show ValueChanged;
import 'package:arcane_ui_jaspr/styled.dart';
import 'package:jaspr_test/client_test.dart';
import 'package:web/web.dart' as web;

import 'sample_site.dart';

/// Waits until the browser has drawn [count] frames.
Future<void> frames([int count = 2]) async {
  for (int i = 0; i < count; i++) {
    final Completer<void> drawn = Completer<void>();
    web.window.requestAnimationFrame(((JSNumber _) => drawn.complete()).toJS);
    await drawn.future;
  }
}

/// Polls each frame until [holds] is true.
Future<void> until(bool Function() holds, {String? reason}) async {
  final Stopwatch time = Stopwatch()..start();
  while (!holds()) {
    if (time.elapsed > const Duration(seconds: 5)) {
      fail(reason ?? 'It never came true');
    }
    await frames(1);
  }
}

/// Waits until the page has stopped to scroll.
Future<void> untilStill() async {
  double last = -1;
  int rests = 0;
  await until(() {
    rests = web.window.scrollY == last ? rests + 1 : 0;
    last = web.window.scrollY;
    return rests >= 20;
  }, reason: 'The page scrolls on and on');
}

/// Gives the window a size for one test.
void windowSize(int width, int height) {
  final web.HTMLElement frame = web.window.frameElement! as web.HTMLElement;
  final String before = frame.getAttribute('style') ?? '';
  addTearDown(() => frame.setAttribute('style', before));
  resizeWindow(width, height);
}

void resizeWindow(int width, int height) {
  (web.window.frameElement! as web.HTMLElement).style
    ..setProperty('width', '${width}px', 'important')
    ..setProperty('height', '${height}px', 'important')
    ..setProperty('border', '0');
}

/// Starts each test at the top of the page [address] without a past.
void freshVisit(String address) {
  web.window.localStorage.clear();
  web.window.sessionStorage.clear();
  web.window.history.replaceState(null, '', address);
  web.window.scrollTo(0.toJS, 0);
}

/// Shows a site at the page [route].
Future<void> showReader(
  ClientTester tester,
  String route, {
  LexiconSite? site,
  LexiconLibrary? library,
  ValueChanged<LexiconPage>? onPage,
}) async {
  final LexiconSite shown = site ?? sampleSite();
  final LexiconLibrary source = library ?? BookLibrary(sampleBook());
  web.window.history.replaceState(null, '', shown.addressOf(route));
  tester.pumpComponent(
    StyledApp(
      child: LexiconReader(
        site: shown,
        library: source,
        page: source.book.page(route)!,
        onPage: onPage,
      ),
    ),
  );
  await frames();
}

// What a reader finds on the page.

const Map<String, String> _roles = <String, String>{
  'banner': 'header',
  'button': 'button',
  'combobox': '[role=combobox]',
  'complementary': 'aside',
  'fold': 'summary',
  'heading': 'h1,h2,h3',
  'link': 'a[href]:not([role])',
  'listbox': '[role=listbox]',
  'main': 'main',
  'navigation': 'nav',
  'option': '[role=option]',
  'status': '[role=status]',
  'tab': '[role=tab]',
  'tooltip': '[role=tooltip]',
};

/// The name of [element] for a screen reader.
String nameOf(web.Element element) =>
    element.getAttribute('aria-label') ??
    element.textContent!.replaceAll(RegExp(r'\s+'), ' ').trim();

/// Whether a screen reader and the keyboard can get to [element].
bool isWithinReach(web.Element element) =>
    element.checkVisibility(
      web.CheckVisibilityOptions(visibilityProperty: true),
    ) &&
    element.closest('[inert],[aria-hidden=true]') == null;

/// Every element with [role] within reach, in the order of the page.
List<web.HTMLElement> all(String role, {String? name, web.Element? within}) {
  final web.NodeList found =
      within?.querySelectorAll(_roles[role]!) ??
      web.document.querySelectorAll(_roles[role]!);
  return <web.HTMLElement>[
    for (int i = 0; i < found.length; i++)
      if (found.item(i)! as web.HTMLElement case final web.HTMLElement element
          when isWithinReach(element) &&
              (name == null || nameOf(element) == name))
        element,
  ];
}

web.HTMLElement one(String role, {String? name, web.Element? within}) {
  final List<web.HTMLElement> found = all(role, name: name, within: within);
  expect(found, hasLength(1), reason: 'a $role with the name $name');
  return found.single;
}

List<String> namesOf(List<web.HTMLElement> elements) => <String>[
  for (final web.HTMLElement element in elements) nameOf(element),
];

web.HTMLElement get pageNav => one('navigation', name: 'Documentation');

/// The title of the page on screen.
String get title => nameOf(all('heading', within: one('main')).first);

web.HTMLElement get focused => web.document.activeElement! as web.HTMLElement;

/// Whether a part of [element] shows inside [frame], or in the window.
bool isInSight(web.Element element, {web.Element? frame}) {
  final web.DOMRect area = element.getBoundingClientRect();
  final web.DOMRect? around = frame?.getBoundingClientRect();
  return area.top >= (around?.top ?? 0) - 1 &&
      area.bottom <= (around?.bottom ?? web.window.innerHeight) + 1;
}

// What a reader does.

/// Presses [element] with the pointer, and returns whether the browser is left
/// with the link on it. It does not follow that link.
Future<bool> press(web.Element element) async {
  bool left = false;
  final JSFunction guard = ((web.Event event) {
    if (event.defaultPrevented) return;
    if ((event.target! as web.Element).closest('a[href]') == null) return;
    left = true;
    event.preventDefault();
  }).toJS;
  element.dispatchEvent(
    web.PointerEvent(
      'pointerdown',
      web.PointerEventInit(
        bubbles: true,
        cancelable: true,
        pointerType: 'mouse',
      ),
    ),
  );
  final web.Element? control = element.closest(
    'a[href],button,input,summary,[tabindex]',
  );
  if (control == null) {
    (web.document.activeElement as web.HTMLElement?)?.blur();
  } else {
    (control as web.HTMLElement).focus(web.FocusOptions(preventScroll: true));
  }
  web.window.addEventListener('click', guard);
  element.dispatchEvent(
    web.MouseEvent(
      'click',
      web.MouseEventInit(bubbles: true, cancelable: true, detail: 1),
    ),
  );
  web.window.removeEventListener('click', guard);
  await frames();
  return left;
}

/// Presses a key where the focus is, and returns whether the page used it.
Future<bool> key(
  String name, {
  bool shift = false,
  bool control = false,
  bool meta = false,
}) async {
  final bool unused = web.document.activeElement!.dispatchEvent(
    web.KeyboardEvent(
      'keydown',
      web.KeyboardEventInit(
        key: name,
        bubbles: true,
        cancelable: true,
        shiftKey: shift,
        ctrlKey: control,
        metaKey: meta,
      ),
    ),
  );
  await frames();
  return !unused;
}

/// Replaces the text of the field that has the focus.
Future<void> type(String text) async {
  final web.HTMLInputElement field = focused as web.HTMLInputElement;
  field.value = text;
  field.dispatchEvent(
    web.InputEvent('input', web.InputEventInit(bubbles: true)),
  );
  await frames();
}

/// Moves the pointer onto [element], or away from it.
Future<void> hover(
  web.Element element, {
  bool leaves = false,
  String pointer = 'mouse',
}) async {
  // The events go to each box around the element, but do not bubble.
  for (web.Element? box = element; box != null; box = box.parentElement) {
    box.dispatchEvent(
      web.PointerEvent(
        leaves ? 'pointerleave' : 'pointerenter',
        web.PointerEventInit(pointerType: pointer),
      ),
    );
  }
  await frames();
}

Future<void> goBack() async {
  final Completer<void> stepped = Completer<void>();
  web.window.addEventListener(
    'popstate',
    ((web.Event _) => stepped.complete()).toJS,
    web.AddEventListenerOptions(once: true),
  );
  web.window.history.back();
  await stepped.future;
  await frames();
}

extension type _Departure(JSObject _) implements web.Event {
  external _Destination get destination;
}

extension type _Destination(JSObject _) implements JSObject {
  external String get url;
  external bool get sameDocument;
}

/// Records the addresses that the browser wants to load, and keeps it here.
List<String> departures() {
  final List<String> found = <String>[];
  final web.EventTarget navigation =
      (web.window as JSObject)['navigation']! as web.EventTarget;
  final JSFunction listener = ((_Departure event) {
    if (event.destination.sameDocument) return;
    found.add(event.destination.url);
    event.preventDefault();
  }).toJS;
  navigation.addEventListener('navigate', listener);
  addTearDown(() => navigation.removeEventListener('navigate', listener));
  return found;
}

/// A library whose pages come when the test says so.
final class SlowLibrary implements LexiconLibrary {
  @override
  final LexiconBook book = sampleBook();
  final Map<String, Completer<LexiconPage?>> asked =
      <String, Completer<LexiconPage?>>{};
  final Completer<List<SearchEntry>> index = Completer<List<SearchEntry>>();

  void answer(String route) => asked[route]!.complete(book.page(route));

  @override
  Future<LexiconPage?> page(String route) =>
      (asked[route] = Completer<LexiconPage?>()).future;

  @override
  Future<List<SearchEntry>> searchIndex() => index.future;
}
