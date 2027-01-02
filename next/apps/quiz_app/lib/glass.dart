import 'dart:math';

import 'package:flutter/material.dart';

/// The night-blue "glass" look: a quiet starry sky behind the page, framed
/// panels with a light rim, deep-blue title bars.
class Glass {
  const Glass.forBrightness(Brightness b) : dark = b == Brightness.dark;
  factory Glass.of(BuildContext context) =>
      Glass.forBrightness(Theme.of(context).brightness);
  final bool dark;

  Color _c(int light, int night) => Color(dark ? night : light);

  Color get core => _c(0xffffffff, 0xff182840);
  Color get tile => _c(0xfff1f6fc, 0xff203551);
  Color get border => _c(0xffc3d6ea, 0xff3f5f82);
  Color get rim => _c(0x70ffffff, 0x2487caff);
  Color get rimEdge => _c(0xd1ffffff, 0x3d87caff);
  Color get title => _c(0xffd4eaff, 0xff164b76);
  Color get header => _c(0xffe3f0ff, 0xff203f62);
  Color get text => _c(0xff102038, 0xfff3f8ff);
  Color get muted => _c(0xff415c79, 0xffbed1e9);
  Color get accent => _c(0xff105e98, 0xff87caff);

  /// The A/B/C/D badges, by position only.
  List<Color> get options => dark
      ? const [
          Color(0xff1f5f95),
          Color(0xff1a6355),
          Color(0xff5a4a9c),
          Color(0xff8a4a5e),
        ]
      : const [
          Color(0xffc5def7),
          Color(0xffbfe6da),
          Color(0xffd8d0f7),
          Color(0xfff5d0da),
        ];

  List<BoxShadow> get shadow => [
    BoxShadow(
      color: dark ? const Color(0x75000000) : const Color(0x1f1c3a5c),
      blurRadius: dark ? 24 : 14,
      offset: const Offset(0, 8),
    ),
  ];
}

/// A rounded edge with a translucent rim drawn outside it. Works as the shape
/// of any Material, so cards, the rail and the contents share one frame.
class GlassBorder extends RoundedRectangleBorder {
  const GlassBorder({
    super.side,
    super.borderRadius,
    required this.rim,
    required this.edge,
  });
  GlassBorder.of(Glass g, {double radius = 22})
    : this(
        side: BorderSide(color: g.border),
        borderRadius: BorderRadius.circular(radius),
        rim: g.rim,
        edge: g.rimEdge,
      );
  final Color rim, edge;

  static const width = 5.0;

  @override
  GlassBorder copyWith({
    BorderSide? side,
    BorderRadiusGeometry? borderRadius,
  }) => GlassBorder(
    side: side ?? this.side,
    borderRadius: borderRadius ?? this.borderRadius,
    rim: rim,
    edge: edge,
  );

  static void paintRim(Canvas canvas, RRect box, Color rim, Color edge) {
    final line = Paint()..style = PaintingStyle.stroke;
    canvas
      ..drawRRect(
        box.inflate(width / 2),
        line
          ..strokeWidth = width
          ..color = rim,
      )
      ..drawRRect(
        box.inflate(width),
        line
          ..strokeWidth = 1
          ..color = edge,
      );
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    paintRim(
      canvas,
      borderRadius.resolve(textDirection).toRRect(rect),
      rim,
      edge,
    );
    super.paint(canvas, rect, textDirection: textDirection);
  }

  @override
  bool operator ==(Object other) =>
      other is GlassBorder &&
      super == other &&
      other.rim == rim &&
      other.edge == edge;
  @override
  int get hashCode => Object.hash(super.hashCode, rim, edge);
}

/// One page block on the wallpaper.
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.radius = 22,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  @override
  Widget build(BuildContext context) {
    final glass = Glass.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: glass.shadow,
      ),
      child: Material(
        color: glass.core,
        clipBehavior: Clip.antiAlias,
        shape: GlassBorder.of(glass, radius: radius),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// A horizontal slice of a page block whose rows are built lazily: the first
/// slice draws the top corners, the last one the bottom corners.
class GlassSlice extends StatelessWidget {
  const GlassSlice({
    super.key,
    required this.child,
    this.first = false,
    this.last = false,
  });
  final Widget child;
  final bool first, last;
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _SlicePainter(Glass.of(context), first, last),
    child: child,
  );
}

class _SlicePainter extends CustomPainter {
  const _SlicePainter(this.glass, this.first, this.last);
  final Glass glass;
  final bool first, last;
  @override
  void paint(Canvas canvas, Size size) {
    const far = 60.0, rim = GlassBorder.width + 2;
    final shape = RRect.fromRectAndRadius(
      Rect.fromLTRB(
        0,
        first ? 0 : -far,
        size.width,
        size.height + (last ? 0 : far),
      ),
      const Radius.circular(22),
    );
    canvas
      ..save()
      ..clipRect(
        Rect.fromLTRB(
          -rim,
          first ? -rim : 0,
          size.width + rim,
          size.height + (last ? rim : 0),
        ),
        // A soft edge would leave a hairline between two slices.
        doAntiAlias: false,
      )
      ..drawRRect(shape, Paint()..color = glass.core);
    GlassBorder.paintRim(canvas, shape, glass.rim, glass.rimEdge);
    canvas
      ..drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = glass.border,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_SlicePainter old) =>
      old.glass.dark != glass.dark || old.first != first || old.last != last;
}

/// The bar that names a page block.
class GlassHeader extends StatelessWidget {
  const GlassHeader({super.key, required this.title, this.trailing});
  final Widget title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) {
    final glass = Glass.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: glass.header,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
        border: Border(bottom: BorderSide(color: glass.border)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Row(
          children: [
            Expanded(child: title),
            ?trailing,
          ],
        ),
      ),
    );
  }
}

/// A number in a thin framed pill.
class GlassCount extends StatelessWidget {
  const GlassCount(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) {
    final glass = Glass.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: glass.core,
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: glass.border),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium
              ?.copyWith(fontWeight: FontWeight.w800, color: glass.muted),
        ),
      ),
    );
  }
}

/// The sky every page lies on; the scaffolds themselves are see-through.
class NightBackdrop extends StatelessWidget {
  const NightBackdrop({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(child: CustomPaint(painter: _SkyPainter(dark))),
        child,
      ],
    );
  }
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter(this.dark);
  final bool dark;
  @override
  void paint(Canvas canvas, Size size) {
    final area = Offset.zero & size;
    canvas.drawRect(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: dark
              ? const [Color(0xff0b1628), Color(0xff102038), Color(0xff163455)]
              : const [Color(0xfff4f9ff), Color(0xffe6f0fb), Color(0xffd3e5f7)],
        ).createShader(area),
    );
    if (!dark) return;
    // The same seed every time: the sky must not jump between pages.
    final random = Random(7);
    final star = Paint();
    for (var i = 0; i < 130; i++) {
      star.color = Color.fromRGBO(
        190,
        220,
        255,
        .12 + random.nextDouble() * .4,
      );
      canvas.drawCircle(
        Offset(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
        ),
        .5 + random.nextDouble() * 1.1,
        star,
      );
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.dark != dark;
}

/// A, B, C… in a coloured square in front of an answer.
class GlassLetter extends StatelessWidget {
  const GlassLetter(this.index, {super.key, this.size = 36});
  final int index;
  final double size;
  @override
  Widget build(BuildContext context) {
    final glass = Glass.of(context);
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: glass.options[index % glass.options.length],
          borderRadius: BorderRadius.circular(size * .3),
        ),
        child: Text(
          String.fromCharCode(65 + index),
          textScaler: TextScaler.noScaling,
          style: TextStyle(
            fontSize: size * .47,
            fontWeight: FontWeight.w900,
            color: glass.text,
          ),
        ),
      ),
    );
  }
}
