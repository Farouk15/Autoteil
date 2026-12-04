import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';

part 'app_icons.g.dart';

/// Colour group of an icon (DESIGN.md §2.6). Feature icons are drawn in a
/// vivid gradient of their group; [mono] icons take the surrounding colour.
enum AppIconPalette {
  brand(AppPalette.hotPink, AppPalette.hotPinkDeep),
  blue(AppPalette.iconBlueStart, AppPalette.iconBlueEnd),
  orange(AppPalette.iconOrangeStart, AppPalette.iconOrangeEnd),
  purple(AppPalette.iconPurpleStart, AppPalette.iconPurpleEnd),
  teal(AppPalette.iconTealStart, AppPalette.iconTealEnd),
  mono(null, null);

  const AppIconPalette(this.start, this.end);

  final Color? start;
  final Color? end;
}

/// Draws an [AppIcon]: the single icon widget of the app (replaces [Icon]).
///
/// Feature icons (vehicles, centers, parts, invoices...) are duotone in
/// their group's gradient. Status icons and small glyphs use the colour
/// given, or the ambient [IconTheme] colour, like [Icon]. Use
/// [AppIconView.mono] where the surrounding colour must win (icons on a
/// filled pink button, unselected navigation items). Disabled contexts
/// (a faded [IconTheme] colour) also fall back to mono.
///
/// Size, opacity and RTL mirroring follow [Icon]'s rules; the icons are
/// bundled SVG data, so nothing loads over the network.
class AppIconView extends StatelessWidget {
  const AppIconView(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  }) : _forceMono = false;

  /// Always in the given or ambient colour, never the vivid gradient.
  const AppIconView.mono(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  }) : _forceMono = true;

  final AppIcon icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;
  final bool _forceMono;

  /// Ambient colours fainter than this are treated as "disabled".
  static const double _disabledAlpha = 0.6;

  /// Opacity of the duotone fill layer in vivid icons (Phosphor: 0.2).
  static const String _vividFillOpacity = '.45';

  static final Map<AppIcon, String> _monoSvg = {};
  static final Map<AppIcon, String> _vividSvg = {};

  /// Whether this icon would render in its vivid gradient here.
  @visibleForTesting
  bool isVivid(BuildContext context) {
    final ambient = IconTheme.of(context).color;
    return !_forceMono &&
        color == null &&
        icon.palette != AppIconPalette.mono &&
        (ambient == null || ambient.a >= _disabledAlpha);
  }

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final size = this.size ?? theme.size ?? 24;
    Widget picture;
    if (isVivid(context)) {
      picture = SvgPicture.string(
        _vividSvg[icon] ??= _vivid(icon),
        width: size,
        height: size,
      );
    } else {
      final color = this.color ?? theme.color ?? AppPalette.opaqueBlack;
      picture = SvgPicture.string(
        _monoSvg[icon] ??= _wrap(icon.body),
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      );
    }
    final opacity = theme.opacity ?? 1;
    if (opacity < 1) picture = Opacity(opacity: opacity, child: picture);
    if (icon.mirrorInRtl && Directionality.of(context) == TextDirection.rtl) {
      picture = Transform.flip(flipX: true, child: picture);
    }
    picture = SizedBox.square(
      dimension: size,
      child: Center(child: picture),
    );
    return semanticLabel == null
        ? ExcludeSemantics(child: picture)
        : Semantics(
            label: semanticLabel,
            child: ExcludeSemantics(child: picture),
          );
  }

  static String _wrap(String body, [String defs = '']) =>
      '<svg xmlns="http://www.w3.org/2000/svg" '
      'viewBox="0 0 ${AppIcon.viewBox} ${AppIcon.viewBox}">$defs$body</svg>';

  /// The body re-coloured with its group gradient, fill layer stronger.
  static String _vivid(AppIcon icon) {
    final p = icon.palette;
    final defs =
        '<defs><linearGradient id="g" gradientUnits="userSpaceOnUse" '
        'x1="0" y1="0" x2="${AppIcon.viewBox}" y2="${AppIcon.viewBox}">'
        '<stop offset="0" stop-color="${_hex(p.start!)}"/>'
        '<stop offset="1" stop-color="${_hex(p.end!)}"/>'
        '</linearGradient></defs>';
    final body = icon.body
        .replaceAll('currentColor', 'url(#g)')
        .replaceAll('opacity=".2"', 'opacity="$_vividFillOpacity"');
    return _wrap(body, defs);
  }

  static String _hex(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
}

/// Phosphor Icons licence, shown on the app's licences page.
const phosphorIconsLicense = '''
MIT License

Copyright (c) 2023 Phosphor Icons

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
''';

/// Adds the bundled icon licences to the app's licence registry.
void registerIconLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks([
      'Phosphor Icons',
    ], phosphorIconsLicense);
  });
}
