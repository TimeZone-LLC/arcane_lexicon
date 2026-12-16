import 'package:arcane_jaspr/arcane_jaspr.dart';
import 'package:arcane_jaspr_minimalism/arcane_jaspr_minimalism.dart';
import 'package:jaspr/dom.dart' as dom;
import 'package:jaspr/jaspr.dart' show client;

@client
class AsciiMotionDemo extends StatefulWidget {
  const AsciiMotionDemo({super.key});

  @override
  State<AsciiMotionDemo> createState() => _AsciiMotionDemoState();
}

class _AsciiMotionDemoState extends State<AsciiMotionDemo> {
  bool _paused = false;
  int _replay = 0;

  @override
  Widget build(BuildContext context) => ArcaneThemeProvider(
    stylesheet: const MinimalismStylesheet(),
    child: dom.section(
      <Widget>[
        const dom.p(<Widget>[
          Text('Select Minimalism in the stylesheet menu to view this example.'),
        ], classes: 'lexicon-minimalism-theme-hint'),
        dom.div(<Widget>[
          dom.div(
            <Widget>[
              MinimalismDatum(
                label: 'Motion specimen',
                value: 'Minimalism',
                animated: !_paused,
              ),
              dom.div(<Widget>[
                dom.div(<Widget>[
                  MinimalismReveal(
                    animated: !_paused,
                    child: const dom.h2(<Widget>[
                      Text('Space for the words.'),
                    ], classes: 'lexicon-minimalism-title'),
                  ),
                  MinimalismReveal(
                    animated: !_paused,
                    delay: const Duration(milliseconds: 100),
                    child: const dom.p(<Widget>[
                      Text(
                        'Open space, fine lines, and a quiet orbit. '
                        'Labels resolve once; the page stays readable.',
                      ),
                    ], classes: 'lexicon-minimalism-description'),
                  ),
                  dom.div(<Widget>[
                    MinimalismText(
                      'Paper / ink / motion',
                      motion: _paused
                          ? MinimalismTextMotion.none
                          : MinimalismTextMotion.decode,
                      duration: const Duration(milliseconds: 850),
                    ),
                  ], classes: 'lexicon-minimalism-caption'),
                ], classes: 'lexicon-minimalism-copy'),
                dom.div(<Widget>[
                  MinimalismOrbit(animated: !_paused),
                  const dom.span(<Widget>[
                    Text('Minimalism'),
                  ], classes: 'lexicon-minimalism-orbit-label'),
                ], classes: 'lexicon-minimalism-orbit'),
              ], classes: 'lexicon-minimalism-composition'),
            ],
            key: ValueKey<int>(_replay),
            classes: 'lexicon-minimalism-stage',
            attributes: <String, String>{
              'data-minimalism-motion': _paused ? 'off' : 'on',
              'data-minimalism-replay': '$_replay',
            },
          ),
          dom.div(<Widget>[
            Button.ghost(
              label: _paused ? 'Resume motion' : 'Pause motion',
              attributes: <String, String>{
                'aria-pressed': '$_paused',
                'data-minimalism-pause': 'true',
              },
              onPressed: () => setState(() => _paused = !_paused),
            ),
            Button.ghost(
              label: 'Replay entrance',
              disabled: _paused,
              attributes: const <String, String>{
                'data-minimalism-replay-control': 'true',
              },
              onPressed: () => setState(() => _replay++),
            ),
            dom.span(
              <Widget>[Text(_paused ? 'Motion paused' : 'Motion enabled')],
              attributes: const <String, String>{'role': 'status'},
              classes: 'lexicon-minimalism-motion-status',
            ),
          ], classes: 'lexicon-minimalism-controls'),
          const dom.p(<Widget>[
            Text('Your system’s reduced-motion preference takes priority.'),
          ], classes: 'lexicon-minimalism-preference'),
        ], classes: 'lexicon-minimalism-preview'),
      ],
      classes: 'lexicon-minimalism-demo',
      attributes: const <String, String>{'aria-label': 'Minimalism motion example'},
    ),
  );
}
