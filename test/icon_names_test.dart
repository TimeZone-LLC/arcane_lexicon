@TestOn('vm')
library;

import 'package:arcane_lexicon/server.dart';
import 'package:arcane_lexicon/arcane_lexicon.dart';
import 'package:arcane_lexicon_core/compiler.dart';
import 'package:arcane_ui/arcane_ui.dart' show ArcaneIcon, IconData;
import 'package:html/dom.dart' as html;
import 'package:jaspr_test/server_test.dart';

import 'support/sample_site.dart';

/// The letter that a page gets for the icon [name].
String _letter(String name) {
  final Block block = parseBlocks('<Panel title="A" icon="$name" />').single;
  return (block as PanelBlock).icon!;
}

/// The sidebar of a site with icons on one page and one section.
Future<html.Element> _sidebar(
  ServerTester tester, {
  bool sidebarIcons = true,
}) async {
  final LexiconSite site = sampleSite();
  tester.pumpComponent(
    LexiconPages(
      site: LexiconSite(
        name: site.name,
        look: site.look,
        sidebarIcons: sidebarIcons,
      ),
      book: LexiconBook(
        NavTree(
          pages: <LexiconPage>[
            LexiconPage(route: '/', title: 'Hive', isIndex: true),
          ],
          sections: <NavSection>[
            NavSection(
              route: '/guide',
              title: 'Guide',
              icon: _letter('book'),
              pages: <LexiconPage>[
                LexiconPage(
                  route: '/guide/feed',
                  title: 'Feed',
                  icon: _letter('heart'),
                ),
                LexiconPage(route: '/guide/rest', title: 'Rest'),
              ],
            ),
          ],
        ),
      ),
      head: const SiteHead(
        origin: 'https://hive.example.com',
        description: 'How to keep bees.',
      ),
    ),
  );
  final DocumentResponse response = await tester.request('/');
  return response.document!
      .querySelectorAll('nav[aria-label=Documentation]')
      .single;
}

List<String> _texts(html.Element root, String selector) => <String>[
  for (final html.Element element in root.querySelectorAll(selector))
    element.text,
];

void main() {
  test('each name stands for the letter of that icon', () {
    expect(
      <String, String>{
        for (final String name in _icons.keys) name: _letter(name),
      },
      <String, String>{
        for (final MapEntry<String, IconData>(:String key, :IconData value)
            in _icons.entries)
          key: value().character,
      },
    );
  });

  group('the sidebar', () {
    testServer('shows the icons of pages and sections', (
      ServerTester tester,
    ) async {
      final html.Element sidebar = await _sidebar(tester);
      final String book = ArcaneIcon.book().character;
      final String heart = ArcaneIcon.heart().character;
      expect(_texts(sidebar, 'summary'), <String>['${book}Guide']);
      expect(_texts(sidebar, 'a'), <String>['Home', '${heart}Feed', 'Rest']);
      expect(
        _texts(sidebar, '[aria-hidden=true]'),
        containsAll(<String>[book, heart]),
      );
    });

    testServer('leaves them out on request', (ServerTester tester) async {
      final html.Element sidebar = await _sidebar(tester, sidebarIcons: false);
      expect(_texts(sidebar, 'summary'), <String>['Guide']);
      expect(_texts(sidebar, 'a'), <String>['Home', 'Feed', 'Rest']);
    });
  });
}

const Map<String, IconData> _icons = <String, IconData>{
  'activity': ArcaneIcon.activity,
  'alert-circle': ArcaneIcon.circleAlert,
  'alert-triangle': ArcaneIcon.triangleAlert,
  'archive': ArcaneIcon.archive,
  'arrow-down': ArcaneIcon.arrowDown,
  'arrow-left': ArcaneIcon.arrowLeft,
  'arrow-right': ArcaneIcon.arrowRight,
  'arrow-up': ArcaneIcon.arrowUp,
  'arrow-up-down': ArcaneIcon.arrowUpDown,
  'banknote': ArcaneIcon.banknote,
  'bar-chart': ArcaneIcon.chartBar,
  'battery': ArcaneIcon.battery,
  'bell': ArcaneIcon.bell,
  'book': ArcaneIcon.book,
  'book-open': ArcaneIcon.bookOpen,
  'bookmark': ArcaneIcon.bookmark,
  'box': ArcaneIcon.box,
  'braces': ArcaneIcon.braces,
  'brackets': ArcaneIcon.brackets,
  'building': ArcaneIcon.building,
  'building-2': ArcaneIcon.building2,
  'calendar': ArcaneIcon.calendar,
  'caution': ArcaneIcon.octagonAlert,
  'check': ArcaneIcon.check,
  'check-circle': ArcaneIcon.circleCheck,
  'chevron-down': ArcaneIcon.chevronDown,
  'chevron-left': ArcaneIcon.chevronLeft,
  'chevron-right': ArcaneIcon.chevronRight,
  'chevron-up': ArcaneIcon.chevronUp,
  'circle-alert': ArcaneIcon.circleAlert,
  'clipboard': ArcaneIcon.clipboard,
  'clock': ArcaneIcon.clock,
  'cloud': ArcaneIcon.cloud,
  'code': ArcaneIcon.code,
  'coins': ArcaneIcon.coins,
  'columns': ArcaneIcon.columns2,
  'compass': ArcaneIcon.compass,
  'component': ArcaneIcon.blocks,
  'container': ArcaneIcon.container,
  'copy': ArcaneIcon.copy,
  'cpu': ArcaneIcon.cpu,
  'credit-card': ArcaneIcon.creditCard,
  'database': ArcaneIcon.database,
  'discord': ArcaneIcon.messageCircle,
  'dollar-sign': ArcaneIcon.dollarSign,
  'download': ArcaneIcon.download,
  'edit': ArcaneIcon.squarePen,
  'external-link': ArcaneIcon.externalLink,
  'eye': ArcaneIcon.eye,
  'eye-off': ArcaneIcon.eyeOff,
  'file': ArcaneIcon.file,
  'file-text': ArcaneIcon.fileText,
  'film': ArcaneIcon.film,
  'filter': ArcaneIcon.funnel,
  'flag': ArcaneIcon.flag,
  'folder': ArcaneIcon.folder,
  'folder-closed': ArcaneIcon.folderClosed,
  'folder-open': ArcaneIcon.folderOpen,
  'frame': ArcaneIcon.square,
  'gauge': ArcaneIcon.gauge,
  'github': ArcaneIcon.gitFork,
  'globe': ArcaneIcon.globe,
  'grid': ArcaneIcon.grid3x3,
  'hammer': ArcaneIcon.hammer,
  'hard-drive': ArcaneIcon.hardDrive,
  'headphones': ArcaneIcon.headphones,
  'heart': ArcaneIcon.heart,
  'help': ArcaneIcon.circleQuestionMark,
  'help-circle': ArcaneIcon.circleQuestionMark,
  'home': ArcaneIcon.house,
  'important': ArcaneIcon.circleAlert,
  'info': ArcaneIcon.info,
  'key': ArcaneIcon.key,
  'key-round': ArcaneIcon.keyRound,
  'keyboard': ArcaneIcon.keyboard,
  'laptop': ArcaneIcon.laptop,
  'layers': ArcaneIcon.layers,
  'layout': ArcaneIcon.layoutGrid,
  'layout-dashboard': ArcaneIcon.layoutDashboard,
  'life-buoy': ArcaneIcon.lifeBuoy,
  'lightbulb': ArcaneIcon.lightbulb,
  'line-chart': ArcaneIcon.chartLine,
  'link': ArcaneIcon.link,
  'loader': ArcaneIcon.loader,
  'lock': ArcaneIcon.lock,
  'mail': ArcaneIcon.mail,
  'map': ArcaneIcon.map,
  'map-pin': ArcaneIcon.mapPin,
  'message-circle': ArcaneIcon.messageCircle,
  'message-square': ArcaneIcon.messageSquare,
  'minus': ArcaneIcon.minus,
  'monitor': ArcaneIcon.monitor,
  'moon': ArcaneIcon.moon,
  'navigation': ArcaneIcon.navigation,
  'network': ArcaneIcon.network,
  'note': ArcaneIcon.info,
  'notebook': ArcaneIcon.notebook,
  'octagon-alert': ArcaneIcon.octagonAlert,
  'package': ArcaneIcon.package,
  'palette': ArcaneIcon.palette,
  'panel': ArcaneIcon.panelRight,
  'pencil': ArcaneIcon.pencil,
  'phone': ArcaneIcon.phone,
  'pie-chart': ArcaneIcon.chartPie,
  'play': ArcaneIcon.play,
  'plug': ArcaneIcon.plug,
  'plug-zap': ArcaneIcon.plugZap,
  'plus': ArcaneIcon.plus,
  'power': ArcaneIcon.power,
  'puzzle': ArcaneIcon.puzzle,
  'receipt': ArcaneIcon.receipt,
  'refresh-cw': ArcaneIcon.refreshCw,
  'repeat': ArcaneIcon.repeat,
  'rocket': ArcaneIcon.rocket,
  'rotate-ccw': ArcaneIcon.rotateCcw,
  'rotate-cw': ArcaneIcon.rotateCw,
  'save': ArcaneIcon.save,
  'scan': ArcaneIcon.scan,
  'scroll': ArcaneIcon.scroll,
  'search': ArcaneIcon.search,
  'server': ArcaneIcon.server,
  'settings': ArcaneIcon.settings,
  'settings-2': ArcaneIcon.settings2,
  'shield': ArcaneIcon.shield,
  'shield-alert': ArcaneIcon.shieldAlert,
  'shield-check': ArcaneIcon.shieldCheck,
  'sliders': ArcaneIcon.slidersHorizontal,
  'sliders-horizontal': ArcaneIcon.slidersHorizontal,
  'star': ArcaneIcon.star,
  'sun': ArcaneIcon.sun,
  'table': ArcaneIcon.table,
  'tag': ArcaneIcon.tag,
  'tags': ArcaneIcon.tags,
  'terminal': ArcaneIcon.terminal,
  'timer': ArcaneIcon.timer,
  'tip': ArcaneIcon.lightbulb,
  'trash': ArcaneIcon.trash,
  'trash-2': ArcaneIcon.trash2,
  'triangle-alert': ArcaneIcon.triangleAlert,
  'type': ArcaneIcon.typeIcon,
  'unlock': ArcaneIcon.lockOpen,
  'upload': ArcaneIcon.upload,
  'user': ArcaneIcon.user,
  'user-check': ArcaneIcon.userCheck,
  'user-cog': ArcaneIcon.userCog,
  'user-plus': ArcaneIcon.userPlus,
  'users': ArcaneIcon.users,
  'wallet': ArcaneIcon.wallet,
  'warning': ArcaneIcon.triangleAlert,
  'wifi': ArcaneIcon.wifi,
  'wrench': ArcaneIcon.wrench,
  'x': ArcaneIcon.x,
  'x-circle': ArcaneIcon.circleX,
  'zap': ArcaneIcon.zap,
};
