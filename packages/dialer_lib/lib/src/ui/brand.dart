/// The Nidaa logo as geometry, and the brand colours. Pure Dart: the app's
/// mark (`BrandMark`) and the icon generator (`app/tool/make_brand_assets.dart`)
/// both draw from these numbers, so every size on every platform comes from
/// one source. See `docs/brand/brand-guide.md`.
///
/// The mark: a speech bubble (a person says a name) holding a sound wave
/// of five bars; the middle bar is the warm accent, the moment the name is
/// caught. Design space: 1024 x 1024.
library;

/// Brand colours as ARGB.
abstract final class BrandColors {
  /// "Nidaa indigo": the tile, the primary colour.
  static const int indigo = 0xFF4338CA;

  /// A deeper indigo for text on light backgrounds and dark surfaces.
  static const int ink = 0xFF1E1B4B;

  /// "Signal amber": the accent, used sparingly.
  static const int amber = 0xFFF59E0B;

  /// The bubble.
  static const int paper = 0xFFFFFFFF;

  /// A pale indigo for the mark on dark backgrounds.
  static const int mist = 0xFFC7D2FE;

  /// Amber for small marks (the favourite star) on light surfaces: the
  /// brand amber is too pale there to reach 3:1.
  static const int amberOnLight = 0xFFB45309;

  /// Amber for small marks on dark surfaces.
  static const int amberOnDark = 0xFFFBBF24;
}

/// A rounded rectangle in design units.
class BrandRect {
  const BrandRect(this.left, this.top, this.right, this.bottom, this.radius);
  final double left;
  final double top;
  final double right;
  final double bottom;
  final double radius;

  double get width => right - left;
  double get height => bottom - top;
}

abstract final class BrandGeometry {
  static const double size = 1024;

  /// The full icon's tile.
  static const BrandRect tile = BrandRect(0, 0, 1024, 1024, 228);

  /// The speech bubble.
  static const BrandRect bubble = BrandRect(200, 232, 824, 712, 156);

  /// The bubble's tail, a triangle at its lower start corner: three
  /// points (x, y). Mirrors with the layout only in the app's own mark,
  /// never in the icon.
  static const List<(double, double)> tail = [
    (296, 640),
    (296, 858),
    (488, 680),
  ];

  /// The sound wave: five bars, centred on the bubble.
  static const double barWidth = 52;
  static const double barCentreY = 472;
  static const List<double> barCentresX = [352, 432, 512, 592, 672];
  static const List<double> barHeights = [120, 224, 304, 224, 120];

  /// The accent bar's position in [barCentresX].
  static const int accentBar = 2;

  static BrandRect bar(int i) => BrandRect(
    barCentresX[i] - barWidth / 2,
    barCentreY - barHeights[i] / 2,
    barCentresX[i] + barWidth / 2,
    barCentreY + barHeights[i] / 2,
    barWidth / 2,
  );

  /// The box around the mark alone (bubble and tail), for placing it on
  /// canvases of other shapes.
  static const BrandRect markBounds = BrandRect(200, 232, 824, 858, 0);
}
