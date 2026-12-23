import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The drawings of the app, from Open Doodles (CC0). They have black lines
/// and see-through bodies: put them only on `colors.hero` or on the art
/// surfaces, which stay light in the dark theme too.
enum AppDrawing {
  sittingReading('sitting_reading', 892 / 708),
  reading('reading', 598 / 692),
  meditating('meditating', 867 / 667),
  running('running', 930 / 617),
  groovy('groovy', 904 / 739),
  strolling('strolling', 747 / 723),
  chilling('chilling', 937 / 598),
  clumsy('clumsy', 972 / 772);

  const AppDrawing(this._file, this.aspectRatio);

  final String _file;

  /// Width over height.
  final double aspectRatio;

  String get asset => 'assets/illustrations/$_file.svg';
}

/// One of the [AppDrawing]s, as large as its parent lets it. Decorative:
/// hidden from screen readers.
class AppIllustration extends StatelessWidget {
  const AppIllustration(this.drawing, {super.key, this.width, this.height});

  final AppDrawing drawing;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    drawing.asset,
    width: width,
    height: height,
    excludeFromSemantics: true,
  );
}
