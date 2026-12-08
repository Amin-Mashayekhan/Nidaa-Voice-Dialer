// Draws the Nidaa logo and writes every icon the platforms need, plus the
// vector files in `brand/`. The logo geometry lives in `brand.dart` in
// dialer_lib; this tool only draws it, so every size on every platform comes
// from one source.
//
//   cd app && dart run tool/make_brand_assets.dart
//
// Run it again after changing the geometry or the colours; it overwrites the
// generated files and nothing else. The output is deterministic.

import 'dart:io';
import 'dart:math' as math;

import 'package:dialer_lib/src/ui/brand.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;

// ---------------------------------------------------------------- shapes

/// A shape as a signed distance in design units: negative inside.
typedef Shape = double Function(double x, double y);

double _roundRect(double x, double y, BrandRect r) {
  final qx = (x - (r.left + r.right) / 2).abs() - (r.width / 2 - r.radius);
  final qy = (y - (r.top + r.bottom) / 2).abs() - (r.height / 2 - r.radius);
  final outside = math.sqrt(
    math.pow(math.max(qx, 0), 2) + math.pow(math.max(qy, 0), 2),
  );
  return outside + math.min(math.max(qx, qy), 0) - r.radius;
}

double _segment(double x, double y, (double, double) a, (double, double) b) {
  final dx = b.$1 - a.$1;
  final dy = b.$2 - a.$2;
  final t = (((x - a.$1) * dx + (y - a.$2) * dy) / (dx * dx + dy * dy)).clamp(
    0.0,
    1.0,
  );
  final px = a.$1 + t * dx - x;
  final py = a.$2 + t * dy - y;
  return math.sqrt(px * px + py * py);
}

double _cross(double x, double y, (double, double) a, (double, double) b) =>
    (b.$1 - a.$1) * (y - a.$2) - (b.$2 - a.$2) * (x - a.$1);

double _tail(double x, double y) {
  const t = BrandGeometry.tail;
  final d = math.min(
    _segment(x, y, t[0], t[1]),
    math.min(_segment(x, y, t[1], t[2]), _segment(x, y, t[2], t[0])),
  );
  final c0 = _cross(x, y, t[0], t[1]);
  final c1 = _cross(x, y, t[1], t[2]);
  final c2 = _cross(x, y, t[2], t[0]);
  final inside =
      (c0 >= 0 && c1 >= 0 && c2 >= 0) || (c0 <= 0 && c1 <= 0 && c2 <= 0);
  return inside ? -d : d;
}

/// The bubble and its tail as one shape (no seam where they meet).
double _bubble(double x, double y) =>
    math.min(_roundRect(x, y, BrandGeometry.bubble), _tail(x, y));

double _bar(double x, double y, int i) =>
    _roundRect(x, y, BrandGeometry.bar(i));

Shape _barShape(int i) =>
    (x, y) => _bar(x, y, i);

double _otherBars(double x, double y) {
  var d = double.infinity;
  for (var i = 0; i < BrandGeometry.barCentresX.length; i++) {
    if (i != BrandGeometry.accentBar) d = math.min(d, _bar(x, y, i));
  }
  return d;
}

double _allBars(double x, double y) =>
    math.min(_otherBars(x, y), _bar(x, y, BrandGeometry.accentBar));

/// The bubble with the bars cut out of it: all five, or all but the accent.
double _bubbleCut(double x, double y) =>
    math.max(_bubble(x, y), -_allBars(x, y));

double _bubbleCutKeepAccent(double x, double y) =>
    math.max(_bubble(x, y), -_otherBars(x, y));

double _tile(double x, double y) => _roundRect(x, y, BrandGeometry.tile);

double _everywhere(double x, double y) => -1000000;

// ---------------------------------------------------------------- drawing

/// One layer: a shape and its colour.
class Layer {
  const Layer(this.shape, this.argb);
  final Shape shape;
  final int argb;
}

/// How a canvas maps onto the design space.
class Placement {
  const Placement(this.scale, this.offsetX, this.offsetY);

  /// The tile, [fraction] of the canvas, centred.
  factory Placement.tile(int size, double fraction) {
    final scale = size * fraction / BrandGeometry.size;
    return Placement(
      scale,
      size * (1 - fraction) / 2,
      size * (1 - fraction) / 2,
    );
  }

  /// The mark alone, [markPx] tall or wide (whichever is larger), with its
  /// centre at ([cx], [cy]) on the canvas.
  factory Placement.mark(double markPx, double cx, double cy) {
    const b = BrandGeometry.markBounds;
    final scale = markPx / math.max(b.width, b.height);
    return Placement(
      scale,
      cx - (b.left + b.right) / 2 * scale,
      cy - (b.top + b.bottom) / 2 * scale,
    );
  }

  final double scale;
  final double offsetX;
  final double offsetY;
}

/// Paints [layers] in order, each anti-aliased over about one pixel.
img.Image render(int width, int height, Placement at, List<Layer> layers) {
  final out = img.Image(width: width, height: height, numChannels: 4);
  final pixel = 1 / at.scale;
  for (var py = 0; py < height; py++) {
    for (var px = 0; px < width; px++) {
      final x = (px + 0.5 - at.offsetX) / at.scale;
      final y = (py + 0.5 - at.offsetY) / at.scale;
      var r = 0.0;
      var g = 0.0;
      var b = 0.0;
      var a = 0.0;
      for (final layer in layers) {
        final coverage = (0.5 - layer.shape(x, y) / pixel).clamp(0.0, 1.0);
        if (coverage == 0) continue;
        final la = coverage * ((layer.argb >> 24) & 0xFF) / 255;
        final lr = ((layer.argb >> 16) & 0xFF) / 255;
        final lg = ((layer.argb >> 8) & 0xFF) / 255;
        final lb = (layer.argb & 0xFF) / 255;
        // "Over", with premultiplied colour.
        r = lr * la + r * (1 - la);
        g = lg * la + g * (1 - la);
        b = lb * la + b * (1 - la);
        a = la + a * (1 - la);
      }
      if (a == 0) continue;
      out.setPixelRgba(
        px,
        py,
        (r / a * 255).round(),
        (g / a * 255).round(),
        (b / a * 255).round(),
        (a * 255).round(),
      );
    }
  }
  return out;
}

/// The mark as white bubble, indigo bars, amber middle bar, for use on the
/// indigo tile.
List<Layer> _markOnTile() => [
  const Layer(_bubble, BrandColors.paper),
  const Layer(_otherBars, BrandColors.indigo),
  Layer(_barShape(BrandGeometry.accentBar), BrandColors.amber),
];

/// The mark alone: the bubble with the four plain bars cut out of it and the
/// accent bar drawn in [accent] on the bubble. [accent] null cuts every bar
/// out (a one-colour silhouette).
List<Layer> _markAlone(int bubble, int? accent) => [
  Layer(accent == null ? _bubbleCut : _bubbleCutKeepAccent, bubble),
  if (accent != null) Layer(_barShape(BrandGeometry.accentBar), accent),
];

/// The full icon: the mark on the indigo rounded square. [fraction] is the
/// tile's share of the canvas (1 = edge to edge).
img.Image fullIcon(int size, {double fraction = 1}) => render(
  size,
  size,
  Placement.tile(size, fraction),
  [const Layer(_tile, BrandColors.indigo), ..._markOnTile()],
);

/// The mark on a full indigo square, for shapes the system cuts itself. The
/// mark is [markFraction] of the canvas.
img.Image fullBleed(int size, double markFraction) => render(
  size,
  size,
  Placement.mark(size * markFraction, size / 2, size / 2),
  [const Layer(_everywhere, BrandColors.indigo), ..._markOnTile()],
);

/// The mark alone on transparent ground.
img.Image markOnly(
  int size,
  double fraction, {
  int bubble = BrandColors.indigo,
  int? accent = BrandColors.amber,
}) => render(
  size,
  size,
  Placement.mark(size * fraction, size / 2, size / 2),
  _markAlone(bubble, accent),
);

/// The Play Store feature graphic: indigo ground, the mark on the start side.
img.Image featureGraphic() {
  const w = 1024;
  const h = 500;
  return render(w, h, Placement.mark(320, 250, h / 2), [
    const Layer(_everywhere, BrandColors.indigo),
    ..._markAlone(BrandColors.paper, BrandColors.amber),
  ]);
}

// ---------------------------------------------------------------- vectors

String _hex(int argb) =>
    '#${(argb & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

String _n(double v) => v == v.roundToDouble() ? v.toInt().toString() : '$v';

String _rect(BrandRect r, String fill) =>
    '<rect x="${_n(r.left)}" y="${_n(r.top)}" width="${_n(r.width)}" '
    'height="${_n(r.height)}" rx="${_n(r.radius)}" fill="$fill"/>';

String _tailPoints() =>
    BrandGeometry.tail.map((t) => '${_n(t.$1)},${_n(t.$2)}').join(' ');

String _bubbleSvg(String fill) =>
    '${_rect(BrandGeometry.bubble, fill)}\n'
    '  <polygon points="${_tailPoints()}" fill="$fill"/>';

String _barsSvg({required String others, required String accent}) {
  final out = <String>[];
  for (var i = 0; i < BrandGeometry.barCentresX.length; i++) {
    final isAccent = i == BrandGeometry.accentBar;
    out.add(_rect(BrandGeometry.bar(i), isAccent ? accent : others));
  }
  return out.join('\n  ');
}

String iconSvg() =>
    '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" role="img" aria-label="Nidaa">
  ${_rect(BrandGeometry.tile, _hex(BrandColors.indigo))}
  ${_bubbleSvg(_hex(BrandColors.paper))}
  ${_barsSvg(others: _hex(BrandColors.indigo), accent: _hex(BrandColors.amber))}
</svg>
''';

/// The mark alone: the bars are cut out of the bubble, so it works on any
/// background.
String markSvg(int bubble) {
  const b = BrandGeometry.markBounds;
  final box =
      'x="${_n(b.left)}" y="${_n(b.top)}" '
      'width="${_n(b.width)}" height="${_n(b.height)}"';
  final cuts = [
    for (var i = 0; i < BrandGeometry.barCentresX.length; i++)
      if (i != BrandGeometry.accentBar) _rect(BrandGeometry.bar(i), '#000'),
  ].join('\n    ');
  return '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="${_n(b.left)} ${_n(b.top)} ${_n(b.width)} ${_n(b.height)}" role="img" aria-label="Nidaa">
  <mask id="bars" maskUnits="userSpaceOnUse" $box>
    <rect $box fill="#fff"/>
    $cuts
  </mask>
  <g mask="url(#bars)">
  ${_bubbleSvg(_hex(bubble))}
  </g>
  ${_rect(BrandGeometry.bar(BrandGeometry.accentBar), _hex(BrandColors.amber))}
</svg>
''';
}

// ---------------------------------------------------------------- output

void _png(String path, img.Image image) {
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsBytesSync(img.encodePng(image));
  stdout.writeln('wrote ${p.normalize(path)}');
}

void _text(String path, String text) {
  File(path)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(text);
  stdout.writeln('wrote ${p.normalize(path)}');
}

void main() {
  final app = Directory.current.path;
  if (!File(p.join(app, 'pubspec.yaml')).existsSync() ||
      !Directory(p.join(app, 'android')).existsSync()) {
    stderr.writeln('Run this from the app folder.');
    exitCode = 64;
    return;
  }
  final brand = p.join(app, '..', 'brand');

  // Brand files.
  _text(p.join(brand, 'icon.svg'), iconSvg());
  _text(p.join(brand, 'mark.svg'), markSvg(BrandColors.indigo));
  _text(p.join(brand, 'mark-dark.svg'), markSvg(BrandColors.mist));
  _png(p.join(brand, 'icon-1024.png'), fullIcon(1024));
  _png(p.join(brand, 'icon-512.png'), fullIcon(512));
  _png(p.join(brand, 'mark-512.png'), markOnly(512, 0.9));
  _png(p.join(brand, 'feature-graphic-1024x500.png'), featureGraphic());

  // Android. The adaptive icon is what launchers show; the plain icons
  // remain for anything that asks for them.
  final res = p.join(app, 'android', 'app', 'src', 'main', 'res');
  const densities = {
    'mdpi': 1.0,
    'hdpi': 1.5,
    'xhdpi': 2.0,
    'xxhdpi': 3.0,
    'xxxhdpi': 4.0,
  };
  densities.forEach((name, factor) {
    final dir = p.join(res, 'mipmap-$name');
    _png(p.join(dir, 'ic_launcher.png'), fullIcon((48 * factor).round()));
    // 108 dp layers; the mark keeps inside the 66 dp safe zone.
    final layer = (108 * factor).round();
    final at = Placement.mark(layer * 0.58, layer / 2, layer / 2);
    _png(
      p.join(dir, 'ic_launcher_foreground.png'),
      render(
        layer,
        layer,
        at,
        _markAlone(BrandColors.paper, BrandColors.amber),
      ),
    );
    _png(
      p.join(dir, 'ic_launcher_monochrome.png'),
      render(layer, layer, at, _markAlone(BrandColors.paper, null)),
    );
  });
  _text(p.join(res, 'mipmap-anydpi-v26', 'ic_launcher.xml'), '''
<?xml version="1.0" encoding="utf-8"?>
<!-- Generated by app/tool/make_brand_assets.dart. -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background"/>
    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome"/>
</adaptive-icon>
''');
  _text(p.join(res, 'values', 'ic_launcher_background.xml'), '''
<?xml version="1.0" encoding="utf-8"?>
<!-- Generated by app/tool/make_brand_assets.dart. -->
<resources>
    <color name="ic_launcher_background">${_hex(BrandColors.indigo)}</color>
</resources>
''');

  // Web.
  final web = p.join(app, 'web');
  _png(p.join(web, 'favicon.png'), fullIcon(48));
  _png(p.join(web, 'icons', 'Icon-192.png'), fullIcon(192));
  _png(p.join(web, 'icons', 'Icon-512.png'), fullIcon(512));
  // Maskable: the system may cut to a circle, so the mark stays in the
  // central 80 %.
  _png(p.join(web, 'icons', 'Icon-maskable-192.png'), fullBleed(192, 0.56));
  _png(p.join(web, 'icons', 'Icon-maskable-512.png'), fullBleed(512, 0.56));

  // macOS: the tile sits inside a margin, as the system's icons do.
  final mac = p.join(
    app,
    'macos',
    'Runner',
    'Assets.xcassets',
    'AppIcon.appiconset',
  );
  for (final size in [16, 32, 64, 128, 256, 512, 1024]) {
    _png(p.join(mac, 'app_icon_$size.png'), fullIcon(size, fraction: 0.8));
  }

  // Windows.
  final ico = img.IcoEncoder().encodeImages([
    for (final size in [16, 24, 32, 48, 64, 256]) fullIcon(size),
  ]);
  final icoPath = p.join(app, 'windows', 'runner', 'resources', 'app_icon.ico');
  File(icoPath).writeAsBytesSync(ico);
  stdout.writeln('wrote ${p.normalize(icoPath)}');

  // Linux: a picture of the icon for packagers; the runner does not load it.
  _png(p.join(app, 'linux', 'runner', 'nidaa.png'), fullIcon(256));
}
