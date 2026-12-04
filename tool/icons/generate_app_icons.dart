// Generates lib/core/icons/app_icons.g.dart from the Iconify icon data.
//
// Run with the Flutter SDK's Dart (a standalone Dart of another version
// breaks cached build hooks): flutter pub run tool/icons/generate_app_icons.dart
//
// Only the icons listed below are bundled (no runtime network access, no
// unused icon sets). Source set: Phosphor Icons (Iconify prefix "ph"),
// MIT licence — see phosphorIconsLicense in lib/core/icons/app_icon.dart.
//
// To add an icon: add a line to [_icons], re-run, then `dart format`.
// Browse names at https://icon-sets.iconify.design/ph/
import 'dart:convert';
import 'dart:io';

/// enum name -> (Phosphor name, variant, palette, mirrors in RTL)
///
/// Variant: `duotone` for feature and status icons, `bold` for small
/// utility glyphs (chevrons, plus/minus, close...).
/// Palette: a colour group for vivid feature icons, or `mono` for icons that
/// take the surrounding colour (status icons, glyphs).
const _icons = <String, (String, String, String, bool)>{
  // Core & vehicles — Hot Pink.
  'home': ('house', 'duotone', 'brand', false),
  'car': ('car-profile', 'duotone', 'brand', false),
  'garage': ('garage', 'duotone', 'brand', false),
  'gauge': ('gauge', 'duotone', 'brand', false),
  'road': ('road-horizon', 'duotone', 'brand', false),
  'dashboard': ('squares-four', 'duotone', 'brand', false),
  'profile': ('user-circle', 'duotone', 'brand', false),
  'more': ('dots-three-outline', 'duotone', 'brand', false),
  'edit': ('pencil-simple', 'duotone', 'brand', false),
  'notifications': ('bell', 'duotone', 'brand', false),
  'notificationsActive': ('bell-ringing', 'duotone', 'brand', false),
  'notificationsNone': ('bell-simple', 'duotone', 'brand', false),
  // Service centers, places, people — blue.
  'serviceCenter': ('wrench', 'duotone', 'blue', false),
  'toolbox': ('toolbox', 'duotone', 'blue', false),
  'service': ('screwdriver', 'duotone', 'blue', false),
  'place': ('map-pin', 'duotone', 'blue', false),
  'map': ('map-trifold', 'duotone', 'blue', false),
  'customers': ('users-three', 'duotone', 'blue', false),
  'noResults': ('magnifying-glass', 'duotone', 'blue', false),
  'language': ('translate', 'duotone', 'blue', false),
  // Parts, stock, stores — orange.
  'parts': ('engine', 'duotone', 'orange', false),
  'inventory': ('package', 'duotone', 'orange', false),
  'store': ('storefront', 'duotone', 'orange', false),
  'rating': ('star', 'duotone', 'orange', false),
  'lightMode': ('sun', 'duotone', 'orange', false),
  // Money, invoices, reports, settings — purple.
  'invoice': ('receipt', 'duotone', 'purple', false),
  'payments': ('money', 'duotone', 'purple', false),
  'savings': ('piggy-bank', 'duotone', 'purple', false),
  'reports': ('chart-bar', 'duotone', 'purple', false),
  'settings': ('gear-six', 'duotone', 'purple', false),
  'darkMode': ('moon', 'duotone', 'purple', false),
  // History, records, contact — teal.
  'history': ('clock-counter-clockwise', 'duotone', 'teal', false),
  'record': ('note-pencil', 'duotone', 'teal', false),
  'call': ('phone', 'duotone', 'teal', false),
  // Status icons: duotone in the surrounding (tone) colour.
  'success': ('check-circle', 'duotone', 'mono', false),
  'warning': ('warning', 'duotone', 'mono', false),
  'error': ('warning-circle', 'duotone', 'mono', false),
  'info': ('info', 'duotone', 'mono', false),
  'help': ('question', 'duotone', 'mono', true),
  'schedule': ('clock', 'duotone', 'mono', false),
  'pending': ('hourglass-medium', 'duotone', 'mono', false),
  'locked': ('lock-simple', 'duotone', 'mono', false),
  'verified': ('shield-check', 'duotone', 'mono', false),
  'blocked': ('prohibit', 'duotone', 'mono', false),
  'outOfStock': ('prohibit-inset', 'duotone', 'mono', false),
  'universal': ('infinity', 'duotone', 'mono', false),
  'demo': ('flask', 'duotone', 'mono', false),
  'branch': ('buildings', 'duotone', 'mono', false),
  'availability': ('cube', 'duotone', 'mono', false),
  'delete': ('trash', 'duotone', 'mono', false),
  'addBox': ('plus-square', 'duotone', 'mono', false),
  'addCircle': ('plus-circle', 'duotone', 'mono', false),
  'removeCircle': ('minus-circle', 'duotone', 'mono', false),
  // Utility glyphs: bold, in the surrounding colour.
  'chevronForward': ('caret-right', 'bold', 'mono', true),
  'add': ('plus', 'bold', 'mono', false),
  'remove': ('minus', 'bold', 'mono', false),
  'check': ('check', 'bold', 'mono', false),
  'close': ('x', 'bold', 'mono', false),
  'search': ('magnifying-glass', 'bold', 'mono', false),
  'filters': ('sliders-horizontal', 'bold', 'mono', false),
  'swap': ('arrows-left-right', 'bold', 'mono', false),
  'reset': ('arrow-counter-clockwise', 'bold', 'mono', false),
  'arrowUp': ('arrow-up', 'bold', 'mono', false),
  'arrowDown': ('arrow-down', 'bold', 'mono', false),
  'trendUp': ('trend-up', 'bold', 'mono', true),
  'trendDown': ('trend-down', 'bold', 'mono', true),
  'trendFlat': ('arrow-right', 'bold', 'mono', true),
  'table': ('rows', 'bold', 'mono', false),
  'listView': ('list-bullets', 'bold', 'mono', true),
  'fitAll': ('arrows-out', 'bold', 'mono', false),
  'myLocation': ('crosshair', 'bold', 'mono', false),
  'back': ('arrow-left', 'bold', 'mono', true),
};

Future<void> main() async {
  final names = {
    for (final (name, variant, _, _) in _icons.values) '$name-$variant',
  };
  final uri = Uri.https('api.iconify.design', '/ph.json', {
    'icons': (names.toList()..sort()).join(','),
  });
  final client = HttpClient();
  final response = await (await client.getUrl(uri)).close();
  final json = jsonDecode(
    await response.transform(utf8.decoder).join(),
  ) as Map<String, dynamic>;
  client.close();

  final data = json['icons'] as Map<String, dynamic>;
  final missing = names.where((n) => !data.containsKey(n)).toList();
  if (missing.isNotEmpty) {
    stderr.writeln('Missing in Iconify: $missing');
    exit(1);
  }
  final size = json['width'] ?? 256;

  final out = StringBuffer()
    ..writeln(
      '// GENERATED by tool/icons/generate_app_icons.dart — do not edit.',
    )
    ..writeln(
      '// Icons: Phosphor Icons (https://phosphoricons.com), MIT licence,',
    )
    ..writeln('// via Iconify. Licence: phosphorIconsLicense in app_icon.dart.')
    ..writeln()
    ..writeln("part of 'app_icon.dart';")
    ..writeln()
    ..writeln('/// Every icon AutoTeil uses (DESIGN.md §2.6).')
    ..writeln('enum AppIcon {');
  for (final MapEntry(key: id, value: (name, variant, palette, mirror))
      in _icons.entries) {
    final body =
        (data['$name-$variant'] as Map<String, dynamic>)['body'] as String;
    out
      ..writeln('  /// ph:$name-$variant')
      ..writeln('  $id(')
      ..writeln('    ${_dartString(body)},')
      ..writeln('    AppIconPalette.$palette,')
      ..writeln('    mirrorInRtl: $mirror,')
      ..writeln('  ),');
  }
  out
    ..writeln('  ;')
    ..writeln()
    ..writeln(
      '  const AppIcon(this.body, this.palette, {required this.mirrorInRtl});',
    )
    ..writeln()
    ..writeln(
      '  /// SVG body (inside a $size×$size viewBox), drawn in `currentColor`.',
    )
    ..writeln('  final String body;')
    ..writeln('  final AppIconPalette palette;')
    ..writeln()
    ..writeln('  /// Directional icons flip in right-to-left layouts.')
    ..writeln('  final bool mirrorInRtl;')
    ..writeln()
    ..writeln('  static const int viewBox = $size;')
    ..writeln('}');

  File('lib/core/icons/app_icons.g.dart').writeAsStringSync(out.toString());
  stdout.writeln('Wrote ${_icons.length} icons.');
}

String _dartString(String s) => "r'${s.replaceAll("'", '"')}'";
