import 'dart:math' as math;
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:open_statale/canvas/painted_text.dart';

typedef Json = Map<String, Object?>;

String hex(Color c) {
  String h(double v) => (v * 255).round().toRadixString(16).padLeft(2, '0');
  return '#${h(c.r)}${h(c.g)}${h(c.b)}${h(c.a)}'.toUpperCase();
}

double r2(double v) => v.isFinite ? (v * 100).roundToDouble() / 100 : 0;
List<double> rect(Rect r) => [r2(r.left), r2(r.top), r2(r.width), r2(r.height)];

class Rec {
  Rec(Element root) {
    _index(root);
  }

  final svg = <RenderObject, SvgPicture>{};
  final stack = <Json>[
    {
      't': 'box',
      'r': [0, 0, 0, 0],
      'ops': [],
      'ch': [],
    },
  ];
  Matrix4 m = Matrix4.identity();
  Offset? at;

  void _index(Element e) {
    if (e.widget case final SvgPicture w) {
      final ro = e.findRenderObject();
      if (ro != null) svg[ro] = w;
    }
    e.visitChildren(_index);
  }

  Rect global(Rect r) => MatrixUtils.transformRect(m, r);
  double get scale => Offset(m.storage[0], m.storage[1]).distance;
  void add(Json n) => (stack.last['ch']! as List).add(n);
  void op(Json o) => (stack.last['ops']! as List).add(o);

  T group<T>(Json n, T Function() f) {
    add(n);
    stack.add(n);
    try {
      return f();
    } finally {
      stack.removeLast();
    }
  }

  List<Json> spans(InlineSpan s, TextStyle? parent) {
    final out = <Json>[];
    void go(InlineSpan s, TextStyle style) {
      final st = s.style == null ? style : style.merge(s.style);
      if (s is TextSpan) {
        if (s.text case final t? when t.isNotEmpty) {
          out.add({
            's': t,
            'ff': st.fontFamily,
            'fs': st.fontSize ?? 14,
            'fw': (st.fontWeight ?? FontWeight.w400).value,
            'ls': st.letterSpacing ?? 0,
            'c': hex(
              st.foreground?.color ?? st.color ?? const Color(0xFF000000),
            ),
            'lh': st.height,
            'u': st.decoration == TextDecoration.underline,
          });
        }
        for (final c in s.children ?? const <InlineSpan>[]) {
          go(c, st);
        }
      } else {
        out.add({'s': '\uFFFC', 'widget': true});
      }
    }

    go(s, parent ?? const TextStyle());
    return out;
  }
}

class CapContext extends PaintingContext {
  CapContext(this.rec, ContainerLayer layer, Rect bounds)
    : super(layer, bounds);
  final Rec rec;
  late final RecCanvas _c = RecCanvas(rec);

  @override
  Canvas get canvas => _c;
  @override
  void stopRecordingIfNeeded() {}
  @override
  void setIsComplexHint() {}
  @override
  void setWillChangeHint() {}
  @override
  void addLayer(Layer layer) =>
      rec.op({'k': 'layer', 'n': '${layer.runtimeType}'});

  @override
  void paintChild(RenderObject child, Offset offset) {
    if (child is RenderBox && !child.hasSize) return;
    if (child is RenderSliver && !(child.geometry?.visible ?? false)) return;
    final size = child is RenderBox ? child.size : Size.zero;
    final r = rec.global(offset & size);
    final flex = child.parentData is FlexParentData
        ? (child.parentData! as FlexParentData).flex ?? 0
        : 0;
    final n = <String, Object?>{
      't': 'box',
      'ro': '${child.runtimeType}',
      'r': rect(r),
      'ops': <Object?>[],
      'ch': <Object?>[],
      if (child is! RenderBox) 'sliver': true,
      if (flex > 0) 'flex': flex,
    };
    if (rec.svg[child] case final w?) {
      final loader = w.bytesLoader;
      n['t'] = 'img';
      n['src'] = loader is SvgAssetLoader ? loader.assetName : '?';
      n['label'] = w.semanticsLabel ?? '';
      if (w.colorFilter != null) n['filter'] = '${w.colorFilter}';
      rec.add(n);
      return;
    }
    if (child is RenderParagraph) {
      rec.at = offset;
      _text(n, child);
      return;
    }
    if (child is RenderEditable) {
      final spans = child.text == null
          ? <Json>[]
          : rec.spans(child.text!, null);
      n
        ..['t'] = 'field'
        ..['spans'] = spans
        ..['obscure'] = child.obscureText;
      rec.add(n);
      return;
    }
    if (child is RenderImage) {
      n
        ..['t'] = 'img'
        ..['src'] = 'raster:${child.image?.width}x${child.image?.height}';
      rec.add(n);
      return;
    }
    if (child is RenderSemanticsGestureHandler) {
      if (child.onTap != null) n['tap'] = true;
    }
    if (child is RenderSemanticsAnnotations) {
      final p = child.properties;
      if (p.label case final l? when l.isNotEmpty) n['label'] = l;
      if (p.header ?? false) n['header'] = true;
      if (p.textField ?? false) n['textField'] = true;
      if (p.button ?? false) n['button'] = true;
      if (p.selected ?? false) n['selected'] = true;
    }
    if (child is RenderAnimatedOpacity || child is RenderOpacity) {
      final o = child is RenderOpacity
          ? child.opacity
          : (child as RenderAnimatedOpacity).opacity.value;
      if (o == 0) return;
      if (o < 1) n['op'] = r2(o);
    }
    rec.group(n, () => child.paint(this, offset));
  }

  void _text(Json n, RenderParagraph p) {
    final spans = rec.spans(p.text, null);
    final plain = spans.map((s) => s['s']).join();
    if (plain.isEmpty) return;
    final ff = '${spans.first['ff']}';
    if (ff.contains('Phosphor') || ff.contains('Lucide')) {
      final turn =
          math.atan2(rec.m.storage[1], rec.m.storage[0]) * 180 / math.pi;
      if (turn.abs() > .5) {
        n['rot'] = r2(turn);
        final c = rec.global((rec.at ?? Offset.zero) & p.size).center;
        n['r'] = rect(
          Rect.fromCenter(
            center: c,
            width: p.size.width * rec.scale,
            height: p.size.height * rec.scale,
          ),
        );
      }
      n
        ..['t'] = 'icon'
        ..['ff'] = ff
        ..['cp'] = plain.runes.first
        ..['fs'] = spans.first['fs']
        ..['c'] = spans.first['c'];
      rec.add(n);
      return;
    }
    final boxes = p.getBoxesForSelection(
      TextSelection(baseOffset: 0, extentOffset: plain.length),
    );
    final tops = <int>{for (final b in boxes) b.bottom.round()};
    // How many lines, by the height of one.
    final one = p.getFullHeightForCaret(const TextPosition(offset: 0));
    n
      ..['t'] = 'text'
      ..['spans'] = spans
      ..['align'] = p.textAlign.name
      ..['lines'] = tops.length
      ..['caret'] = r2(one)
      ..['scale'] = r2(rec.scale)
      ..['max'] = p.maxLines
      ..['over'] = p.didExceedMaxLines
      ..['tw'] = r2(p.textSize.width)
      ..['iw'] = p.text.toPlainText().contains('\uFFFC')
          ? 0
          : r2(p.getMaxIntrinsicWidth(double.infinity));
    rec.group(n, () {
      // The widgets within the text.
      for (var c = p.firstChild; c != null; c = p.childAfter(c)) {
        final at = (c.parentData! as TextParentData).offset;
        if (at != null) paintChild(c, (rec.at ?? Offset.zero) + at);
      }
    });
  }

  @override
  void pushLayer(
    ContainerLayer childLayer,
    PaintingContextCallback painter,
    Offset offset, {
    Rect? childPaintBounds,
  }) {
    final n = <String, Object?>{
      't': 'box',
      'ro': 'layer:${childLayer.runtimeType}',
      if (childLayer is BackdropFilterLayer) 'filter': '${childLayer.filter}',
      'r': null,
      'ops': [],
      'ch': [],
    };
    final old = rec.m;
    if (childLayer is LeaderLayer && offset == Offset.zero) {
      rec.m = old.multiplied(
        Matrix4.translationValues(
          childLayer.offset.dx,
          childLayer.offset.dy,
          0,
        ),
      );
    }
    rec.group(n, () => painter(this, offset));
    rec.m = old;
  }

  Json _clip(Rect r, List<double> radii) => {
    't': 'box',
    'ro': 'clip',
    'r': rect(rec.global(r)),
    'clip': radii,
    'ops': <Object?>[],
    'ch': <Object?>[],
  };

  @override
  ClipRectLayer? pushClipRect(
    bool needsCompositing,
    Offset offset,
    Rect clipRect,
    PaintingContextCallback painter, {
    Clip clipBehavior = Clip.hardEdge,
    ClipRectLayer? oldLayer,
  }) {
    if (clipBehavior == Clip.none) {
      painter(this, offset);
    } else {
      rec.group(
        _clip(clipRect.shift(offset), [0, 0, 0, 0]),
        () => painter(this, offset),
      );
    }
    return null;
  }

  @override
  ClipRRectLayer? pushClipRRect(
    bool needsCompositing,
    Offset offset,
    Rect bounds,
    RRect clipRRect,
    PaintingContextCallback painter, {
    Clip clipBehavior = Clip.antiAlias,
    ClipRRectLayer? oldLayer,
  }) {
    if (clipBehavior == Clip.none) {
      painter(this, offset);
    } else {
      rec.group(
        _clip(clipRRect.outerRect.shift(offset), radiiOf(clipRRect)),
        () => painter(this, offset),
      );
    }
    return null;
  }

  @override
  ClipRSuperellipseLayer? pushClipRSuperellipse(
    bool needsCompositing,
    Offset offset,
    Rect bounds,
    ui.RSuperellipse s,
    PaintingContextCallback painter, {
    Clip clipBehavior = Clip.antiAlias,
    ClipRSuperellipseLayer? oldLayer,
  }) {
    rec.group(
      _clip(s.outerRect.shift(offset), [
        s.tlRadiusX,
        s.trRadiusX,
        s.brRadiusX,
        s.blRadiusX,
      ]),
      () => painter(this, offset),
    );
    return null;
  }

  @override
  ClipPathLayer? pushClipPath(
    bool needsCompositing,
    Offset offset,
    Rect bounds,
    Path clipPath,
    PaintingContextCallback painter, {
    Clip clipBehavior = Clip.antiAlias,
    ClipPathLayer? oldLayer,
  }) {
    rec.group(
      _clip(clipPath.getBounds().shift(offset), [0, 0, 0, 0]),
      () => painter(this, offset),
    );
    return null;
  }

  @override
  ColorFilterLayer pushColorFilter(
    Offset offset,
    ColorFilter colorFilter,
    PaintingContextCallback painter, {
    ColorFilterLayer? oldLayer,
  }) {
    painter(this, offset);
    return ColorFilterLayer(colorFilter: colorFilter);
  }

  @override
  OpacityLayer pushOpacity(
    Offset offset,
    int alpha,
    PaintingContextCallback painter, {
    OpacityLayer? oldLayer,
  }) {
    painter(this, offset);
    return OpacityLayer(alpha: alpha);
  }

  @override
  TransformLayer? pushTransform(
    bool needsCompositing,
    Offset offset,
    Matrix4 transform,
    PaintingContextCallback painter, {
    TransformLayer? oldLayer,
  }) {
    final old = rec.m;
    rec.m = old.multiplied(
      Matrix4.translationValues(offset.dx, offset.dy, 0)
          .multiplied(transform)
          .multiplied(Matrix4.translationValues(-offset.dx, -offset.dy, 0)),
    );
    painter(this, offset);
    rec.m = old;
    return null;
  }

  @override
  void clipRectAndPaint(
    Rect rect,
    Clip clipBehavior,
    Rect bounds,
    VoidCallback painter,
  ) => rec.group(_clip(rect, [0, 0, 0, 0]), painter);
  @override
  void clipRRectAndPaint(
    RRect rrect,
    Clip clipBehavior,
    Rect bounds,
    VoidCallback painter,
  ) => rec.group(_clip(rrect.outerRect, radiiOf(rrect)), painter);
}

List<double> radiiOf(RRect r) =>
    [r.tlRadiusX, r.trRadiusX, r.brRadiusX, r.blRadiusX].map(r2).toList();

class RecCanvas implements Canvas {
  RecCanvas(this.rec);
  final Rec rec;
  final _saved = <Matrix4>[];

  Json _p(Paint p) => {
    'c': hex(p.color),
    if (p.style == PaintingStyle.stroke) 'sw': r2(p.strokeWidth * rec.scale),
    if (p.strokeCap == StrokeCap.round) 'cap': 'round',
    if (p.maskFilter != null)
      'blur': double.parse(
        RegExp(r'([\d.]+)\)$').firstMatch('${p.maskFilter}')!.group(1)!,
      ),
    if (p.shader != null) 'shader': true,
  };

  Offset _o(Offset o) => MatrixUtils.transformPoint(rec.m, o);

  @override
  void save() => _saved.add(rec.m.clone());
  @override
  void saveLayer(Rect? bounds, Paint paint) => _saved.add(rec.m.clone());
  @override
  void restore() {
    if (_saved.isNotEmpty) rec.m = _saved.removeLast();
  }

  @override
  int getSaveCount() => _saved.length + 1;
  @override
  void restoreToCount(int count) {
    while (_saved.length >= count && _saved.isNotEmpty) {
      restore();
    }
  }

  @override
  void translate(double dx, double dy) =>
      rec.m = rec.m.multiplied(Matrix4.translationValues(dx, dy, 0));
  @override
  void scale(double sx, [double? sy]) =>
      rec.m = rec.m.multiplied(Matrix4.diagonal3Values(sx, sy ?? sx, 1));
  @override
  void rotate(double radians) =>
      rec.m = rec.m.multiplied(Matrix4.rotationZ(radians));
  @override
  void transform(dynamic matrix4) =>
      rec.m = rec.m.multiplied(Matrix4.fromFloat64List(matrix4));

  @override
  void drawRect(Rect r, Paint p) => rec.op({
    'k': 'rrect',
    'r': rect(rec.global(r)),
    'rad': [0, 0, 0, 0],
    ..._p(p),
  });
  @override
  void drawRRect(RRect r, Paint p) => rec.op({
    'k': 'rrect',
    'r': rect(rec.global(r.outerRect)),
    'rad': radiiOf(r),
    ..._p(p),
  });
  @override
  void drawRSuperellipse(ui.RSuperellipse s, Paint p) => rec.op({
    'k': 'rrect',
    'r': rect(rec.global(s.outerRect)),
    'rad': [
      s.tlRadiusX,
      s.trRadiusX,
      s.brRadiusX,
      s.blRadiusX,
    ].map(r2).toList(),
    ..._p(p),
  });
  @override
  void drawDRRect(RRect o, RRect i, Paint p) => rec.op({
    'k': 'drrect',
    'r': rect(rec.global(o.outerRect)),
    'rad': radiiOf(o),
    'w': r2(i.left - o.left),
    ..._p(p),
  });
  @override
  void drawOval(Rect r, Paint p) => rec.op({
    'k': 'rrect',
    'r': rect(rec.global(r)),
    'rad': List.filled(4, r2(r.shortestSide / 2)),
    ..._p(p),
  });
  @override
  void drawCircle(Offset c, double radius, Paint p) =>
      drawOval(Rect.fromCircle(center: c, radius: radius), p);
  @override
  void drawLine(Offset a, Offset b, Paint p) {
    final x = _o(a), y = _o(b);
    rec.op({
      'k': 'path',
      'd': 'M${r2(x.dx)} ${r2(x.dy)}L${r2(y.dx)} ${r2(y.dy)}',
      ..._p(p),
      'sw': r2(p.strokeWidth),
    });
  }

  @override
  void drawArc(Rect r, double start, double sweep, bool useCenter, Paint p) =>
      drawPath(Path()..addArc(r, start, sweep), p);

  @override
  void drawPath(Path path, Paint p) {
    final b = path.getBounds();
    final d = StringBuffer();
    for (final metric in path.computeMetrics()) {
      final pts = <Offset>[];
      final n = (metric.length / 0.5).ceil().clamp(1, 4000);
      for (var i = 0; i <= n; i++) {
        pts.add(
          _o(metric.getTangentForOffset(metric.length * i / n)!.position),
        );
      }
      final keep = _rdp(pts, 0.04);
      d.write('M${keep.map((o) => '${r2(o.dx)} ${r2(o.dy)}').join('L')}');
      if (metric.isClosed) d.write('Z');
    }
    rec.op({'k': 'path', 'd': '$d', 'b': rect(rec.global(b)), ..._p(p)});
  }

  static List<Offset> _rdp(List<Offset> p, double eps) {
    if (p.length < 3) return p;
    // Closed shapes: split at the farthest point.
    final a = p.first, b = p.last;
    var best = 0.0, at = 0;
    final ab = b - a;
    for (var i = 1; i < p.length - 1; i++) {
      final ap = p[i] - a;
      final dist = ab.distance < 1e-6
          ? ap.distance
          : ((ab.dx * ap.dy - ab.dy * ap.dx).abs() / ab.distance);
      if (dist > best) {
        best = dist;
        at = i;
      }
    }
    if (best <= eps) return [a, b];
    return [
      ..._rdp(p.sublist(0, at + 1), eps).take(1 << 30).toList()..removeLast(),
      ..._rdp(p.sublist(at), eps),
    ];
  }

  @override
  void drawParagraph(ui.Paragraph paragraph, Offset offset) {
    final o = _o(offset);
    rec.op({
      'k': 'paragraph',
      'r': [
        r2(o.dx),
        r2(o.dy),
        r2(paragraph.longestLine),
        r2(paragraph.height),
      ],
    });
  }

  @override
  void drawShadow(
    Path path,
    Color color,
    double elevation,
    bool transparentOccluder,
  ) {}
  @override
  void clipRect(
    Rect rect, {
    ui.ClipOp clipOp = ui.ClipOp.intersect,
    bool doAntiAlias = true,
  }) {}
  @override
  void clipRRect(RRect rrect, {bool doAntiAlias = true}) {}
  @override
  void clipPath(Path path, {bool doAntiAlias = true}) {}
  @override
  dynamic noSuchMethod(Invocation i) =>
      rec.op({'k': 'unknown', 'n': '${i.memberName}'});
}

/// The layers of what is on screen, and its picture at 2x.
Future<void> capture(
  Element root,
  RenderView view,
  String name, {
  Json extra = const {},
}) async {
  final dir = Directory('../out')..createSync(recursive: true);
  final layer = view.debugLayer! as OffsetLayer;
  final image = await layer.toImage(view.paintBounds, pixelRatio: 1);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  File('${dir.path}/$name.png').writeAsBytesSync(png!.buffer.asUint8List());

  final rec = Rec(root);
  textHook = (text, canvas, offset) {
    if (canvas is! RecCanvas) return false;
    final r = rec.global(offset & text.size);
    rec.add({
      't': 'text',
      'r': rect(r),
      'spans': rec.spans(text.text!, null),
      'align': 'start',
      'lines': 1,
      'scale': 1,
      'tw': r2(text.width),
      'iw': r2(text.width),
      'painted': true,
    });
    return true;
  };
  final context = CapContext(rec, ContainerLayer(), view.paintBounds);
  final child = view.child!;
  // Reads the render tree outside of the pipeline: no new layers are kept.
  context.paintChild(child, Offset.zero);
  textHook = null;
  File('${dir.path}/$name.json').writeAsStringSync(
    jsonEncode({
      'w': view.size.width,
      'h': view.size.height,
      ...extra,
      'root': rec.stack.first,
    }),
  );
}
