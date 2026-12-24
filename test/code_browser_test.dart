@TestOn('browser')
library;

import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:jaspr_test/client_test.dart';
import 'package:web/web.dart' as web;

import 'support/live_reader.dart';

List<web.HTMLElement> get _tips => all('tooltip');

web.HTMLElement get _copy => all('button', name: 'Copy code').first;

/// Every tooltip, also one that fades.
int get _boxes => web.document.querySelectorAll('[role=tooltip]').length;

/// Puts [value] in the place of the clipboard for one test.
void _clipboard(JSObject? value) {
  final JSObject navigator = web.window.navigator as JSObject;
  (globalContext['Object']! as JSObject).callMethod(
    'defineProperty'.toJS,
    navigator,
    'clipboard'.toJS,
    JSObject()
      ..['value'] = value
      ..['configurable'] = true.toJS,
  );
  addTearDown(() => navigator.delete('clipboard'.toJS));
}

/// Records what the page copies.
List<String> _copies() {
  final List<String> texts = <String>[];
  _clipboard(
    JSObject()
      ..['writeText'] = ((String text) {
        texts.add(text);
        return Future<JSAny?>.value().toJS;
      }).toJS,
  );
  return texts;
}

void main() {
  setUp(() {
    windowSize(1300, 700);
    freshVisit('/');
  });

  testClient('a tooltip shows while the pointer is on the button', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/tools/scale');
    expect(_boxes, 0);
    await hover(_copy);
    await until(() => _tips.isNotEmpty);
    expect(nameOf(_tips.single), 'Copy code');
    final web.DOMRect tip = _tips.single.getBoundingClientRect();
    final web.DOMRect button = _copy.getBoundingClientRect();
    expect(tip.bottom, lessThan(button.top));
    expect(
      tip.left + tip.width / 2,
      closeTo(button.left + button.width / 2, 1),
    );
    await hover(_copy, leaves: true);
    await until(() => _boxes == 0);
  });

  testClient('a finger brings no tooltip', (ClientTester tester) async {
    await showReader(tester, '/guide/tools/scale');
    await hover(_copy, pointer: 'touch');
    await frames(4);
    expect(_boxes, 0);
  });

  testClient('a tooltip shows while the button has the focus', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/tools/scale');
    _copy.focus();
    await until(() => _tips.isNotEmpty);
    await hover(_copy);
    await hover(_copy, leaves: true);
    await frames(4);
    expect(_tips, hasLength(1), reason: 'the focus is still there');
    all('button', name: 'Copy code').last.focus();
    await until(
      () => _tips.length == 1 && _tips.single.parentElement!.contains(focused),
      reason: 'The tooltip goes along with the focus',
    );
    one('main').focus();
    await until(() => _boxes == 0);
  });

  testClient('Escape takes the tooltip away and leaves the focus', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/tools/scale');
    _copy.focus();
    await until(() => _tips.isNotEmpty);
    await key('Escape');
    await until(() => _boxes == 0);
    expect(focused, _copy);
    one('main').focus();
    await frames();
    _copy.focus();
    await until(() => _tips.isNotEmpty, reason: 'It comes back later');
  });

  testClient('a pointer that only passes leaves no tooltip', (
    ClientTester tester,
  ) async {
    await showReader(tester, '/guide/tools/scale');
    unawaited(hover(_copy));
    await hover(_copy, leaves: true);
    await until(() => _boxes == 0);
    expect(_tips, isEmpty);
  });

  testClient('a tooltip stays inside the window', (ClientTester tester) async {
    windowSize(320, 500);
    await showReader(tester, '/guide/tools/scale');
    web.window.scrollBy(
      web.ScrollToOptions(
        top: _copy.getBoundingClientRect().top - 10,
        behavior: 'instant',
      ),
    );
    for (int visit = 0; visit < 2; visit++) {
      await hover(_copy);
      await until(() => _tips.isNotEmpty);
      final web.DOMRect area = _tips.single.getBoundingClientRect();
      expect(area.left, greaterThanOrEqualTo(7.5));
      expect(area.top, greaterThanOrEqualTo(7.5));
      expect(area.right, lessThanOrEqualTo(312.5));
      expect(area.bottom, lessThanOrEqualTo(492.5));
      await hover(_copy, leaves: true);
      await frames(1);
    }
  });

  testClient('the button copies the code', (ClientTester tester) async {
    final List<String> copied = _copies();
    await showReader(tester, '/guide/tools/scale');
    await press(_copy);
    await press(all('button', name: 'Copy code').single);
    expect(copied, <String>[
      '# Read the scale\nhive weigh --unit "kg"\n',
      'plain text\n',
    ]);
    expect(all('button', name: 'Copied'), hasLength(2));
  });

  testClient('the confirmation stays for two seconds', (
    ClientTester tester,
  ) async {
    _copies();
    await showReader(tester, '/guide/tools/scale');
    final web.HTMLElement button = _copy;
    final Stopwatch time = Stopwatch()..start();
    await press(button);
    await until(() => nameOf(button) == 'Copied');
    expect(button.getAttribute('aria-live'), 'polite');
    await until(() => nameOf(button) == 'Copy code');
    expect(time.elapsed.inMilliseconds, inInclusiveRange(1950, 3000));
  });

  testClient('a second copy starts the time anew', (ClientTester tester) async {
    final List<String> copied = _copies();
    await showReader(tester, '/guide/tools/scale');
    final web.HTMLElement button = _copy;
    await press(button);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    final Stopwatch time = Stopwatch()..start();
    await press(button);
    expect(copied, hasLength(2));
    await until(() => nameOf(button) == 'Copy code');
    expect(time.elapsed.inMilliseconds, inInclusiveRange(1950, 3000));
  });

  testClient('a page that may not copy confirms nothing', (
    ClientTester tester,
  ) async {
    _clipboard(null);
    await showReader(tester, '/guide/tools/scale');
    final web.HTMLElement button = _copy;
    await press(button);
    await frames(4);
    expect(nameOf(button), 'Copy code');
  });
}
