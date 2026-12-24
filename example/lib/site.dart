import 'package:arcane_lexicon/arcane_lexicon.dart';
import 'package:arcane_ui/arcane_ui.dart';

/// The page of a printed dictionary: ink on paper, with headwords in red.
const LexiconColors _colors = LexiconColors(
  page: Color(0xFFFBF9F4),
  surface: Color(0xFFF2EEE5),
  raised: Color(0xFFE9E3D6),
  line: Color(0xFFDDD6C7),
  lineStrong: Color(0xFFB9B09E),
  controlLine: Color(0xFF857E72),
  text: Color(0xFF1F1B16),
  muted: Color(0xFF5F5A52),
  accent: Color(0xFFB23A2A),
  accentText: Color(0xFF9B2C1F),
  selection: Color(0xFFF0D5C8),
  success: Color(0xFF2F6B3A),
  warning: Color(0xFF7A4B00),
  danger: Color(0xFFA32018),
);

const LexiconFonts _fonts = LexiconFonts(
  body: <String>['Charter', 'Bitstream Charter', 'Cambria', 'serif'],
  heading: <String>['Charter', 'Bitstream Charter', 'Cambria', 'serif'],
);

const String _source = 'https://github.com/TimeZone-LLC/arcane_lexicon';

final LexiconSite site = LexiconSite(
  name: 'Arcane Lexicon',
  look: LexiconLook(
    colors: _colors,
    fonts: _fonts,
    corners: const BoxCorners.all(Length.px(3)),
    dark: false,
  ),
  links: const <SiteLink>[
    SiteLink('Source', _source),
    SiteLink('Package', 'https://pub.dev/packages/arcane_lexicon'),
  ],
  footerText: 'Documentation websites from Markdown files.',
  basePath: const String.fromEnvironment('BASE_URL'),
);
