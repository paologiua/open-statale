import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The openStatale wordmark: "open" in violet and "Statale" in ink, for the
/// light bands. [AppLogo.single] has one colour, for where the violet can't
/// be used.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height = 28}) : color = null;

  const AppLogo.single({
    super.key,
    required Color this.color,
    this.height = 28,
  });

  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/images/wordmark.svg',
    height: height,
    semanticsLabel: 'openStatale',
    colorFilter: color == null
        ? null
        : ColorFilter.mode(color!, BlendMode.srcIn),
  );
}
