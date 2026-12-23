import 'package:flutter/widgets.dart';

/// The unimia wordmark in one [color], readable on the surface below it.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, required this.color, this.height = 28});

  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => ColorFiltered(
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    child: Image.asset(
      'assets/images/logo.png',
      height: height,
      semanticLabel: 'unimia',
    ),
  );
}
