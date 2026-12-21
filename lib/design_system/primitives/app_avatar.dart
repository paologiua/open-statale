import 'package:flutter/widgets.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_typography.dart';

/// A round avatar with the person's initials on a pastel tint.
class AppAvatar extends StatelessWidget {
  const AppAvatar({
    super.key,
    required this.name,
    required this.tint,
    this.size = 56,
  });

  final String name;
  final AppTint tint;
  final double size;

  static String initialsOf(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: tint.background,
          shape: BoxShape.circle,
        ),
        child: Text(
          initialsOf(name),
          style: AppTypography.title.copyWith(
            fontSize: size * 0.38,
            color: tint.foreground,
          ),
        ),
      ),
    );
  }
}
