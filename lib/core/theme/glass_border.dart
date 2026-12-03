import 'package:flutter/material.dart';

/// Rounded border for subtle glass surfaces (DESIGN.md §2.2).
///
/// Paints a hairline whose colour fades from a soft pink [edgeHighlight] at
/// the top-start corner into the neutral [borderColor], plus a very faint
/// pink [sheen] across the same corner. Used through `CardTheme`, so every
/// existing [Card] picks it up without changing any screen.
class GlassBorder extends RoundedRectangleBorder {
  const GlassBorder({
    required this.borderColor,
    required this.edgeHighlight,
    required this.sheen,
    this.width = 1,
    super.borderRadius,
  }) : super(side: BorderSide.none);

  final Color borderColor;
  final Color edgeHighlight;
  final Color sheen;
  final double width;

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.all(width);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final rrect = borderRadius.resolve(textDirection).toRRect(rect);

    // Faint sheen, strongest at the top-start corner.
    final sheenGradient = LinearGradient(
      begin: AlignmentDirectional.topStart,
      end: AlignmentDirectional.bottomEnd,
      colors: [sheen, sheen.withValues(alpha: 0)],
      stops: const [0, 0.5],
    );
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = sheenGradient.createShader(
          rect,
          textDirection: textDirection,
        ),
    );

    // Hairline: pink at the top-start corner, neutral elsewhere.
    final edgeGradient = LinearGradient(
      begin: AlignmentDirectional.topStart,
      end: AlignmentDirectional.bottomEnd,
      colors: [edgeHighlight, borderColor, borderColor],
      stops: const [0, 0.35, 1],
    );
    canvas.drawRRect(
      rrect.deflate(width / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..shader = edgeGradient.createShader(
          rect,
          textDirection: textDirection,
        ),
    );
  }

  @override
  GlassBorder copyWith({BorderSide? side, BorderRadiusGeometry? borderRadius}) {
    return GlassBorder(
      borderColor: borderColor,
      edgeHighlight: edgeHighlight,
      sheen: sheen,
      width: width,
      borderRadius: borderRadius ?? this.borderRadius,
    );
  }

  @override
  ShapeBorder scale(double t) => GlassBorder(
    borderColor: borderColor,
    edgeHighlight: edgeHighlight,
    sheen: sheen,
    width: width * t,
    borderRadius: borderRadius * t,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is GlassBorder) return _lerp(a, this, t);
    return super.lerpFrom(a, t);
  }

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) {
    if (b is GlassBorder) return _lerp(this, b, t);
    return super.lerpTo(b, t);
  }

  static GlassBorder _lerp(GlassBorder a, GlassBorder b, double t) {
    return GlassBorder(
      borderColor: Color.lerp(a.borderColor, b.borderColor, t)!,
      edgeHighlight: Color.lerp(a.edgeHighlight, b.edgeHighlight, t)!,
      sheen: Color.lerp(a.sheen, b.sheen, t)!,
      width: a.width + (b.width - a.width) * t,
      borderRadius: BorderRadiusGeometry.lerp(
        a.borderRadius,
        b.borderRadius,
        t,
      )!,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is GlassBorder &&
      other.borderColor == borderColor &&
      other.edgeHighlight == edgeHighlight &&
      other.sheen == sheen &&
      other.width == width &&
      other.borderRadius == borderRadius;

  @override
  int get hashCode =>
      Object.hash(borderColor, edgeHighlight, sheen, width, borderRadius);
}
