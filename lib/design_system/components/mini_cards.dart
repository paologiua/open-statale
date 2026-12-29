import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';

/// The cards of Home in miniature, only their shapes: the ticket of the fees,
/// the plain card of the registrations, the sheet of the results.
enum MiniCard { ticket, plain, sheet }

/// Up to three [cards] fanned out, the first in front. Decorative.
class MiniCards extends StatelessWidget {
  const MiniCards(this.cards, {super.key})
    : assert(cards.length > 0 && cards.length <= 3);

  final List<MiniCard> cards;

  static const _card = Size(44, 30);
  static const _height = 48.0;

  /// How large it shows, of the measures here.
  static const _scale = 0.8;

  /// For each number of cards, where the centre of each is and its turn.
  static const _places = [
    [(24.0, 24.0, -8.0)],
    [(24.0, 26.0, -10.0), (50.0, 23.0, 8.0)],
    [(24.0, 26.0, -10.0), (50.0, 21.0, 2.0), (74.0, 27.0, 12.0)],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final places = _places[cards.length - 1];
    return ExcludeSemantics(
      child: SizedBox(
        width: (places.last.$1 + _card.width / 2 + 2) * _scale,
        height: _height * _scale,
        child: FittedBox(
          child: SizedBox(
            width: places.last.$1 + _card.width / 2 + 2,
            height: _height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (var i = cards.length - 1; i >= 0; i--)
                  Positioned(
                    left: places[i].$1 - _card.width / 2,
                    top: places[i].$2 - _card.height / 2,
                    child: Transform.rotate(
                      angle: places[i].$3 * math.pi / 180,
                      child: CustomPaint(
                        size: _card,
                        painter: _MiniPainter(
                          cards[i],
                          tint: switch (cards[i]) {
                            MiniCard.ticket => colors.sun,
                            MiniCard.plain => colors.mint,
                            MiniCard.sheet => colors.violet,
                          },
                          edge: colors.background,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniPainter extends CustomPainter {
  const _MiniPainter(this.card, {required this.tint, required this.edge});

  final MiniCard card;
  final AppTint tint;

  /// The colour of the page, in a line around the card.
  final Color edge;

  static const _fold = 11.0;
  static const _stub = 13.0;

  @override
  void paint(Canvas canvas, Size size) {
    final body = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(6)),
      );
    final x = size.width - _stub;
    final shape = switch (card) {
      MiniCard.plain => body,
      MiniCard.sheet => Path.combine(
        PathOperation.difference,
        body,
        Path()..addPolygon([
          Offset(size.width - _fold, 0),
          Offset(size.width, 0),
          Offset(size.width, _fold),
        ], true),
      ),
      MiniCard.ticket => Path.combine(
        PathOperation.difference,
        body,
        Path()
          ..addOval(Rect.fromCircle(center: Offset(x, 0), radius: 3))
          ..addOval(Rect.fromCircle(center: Offset(x, size.height), radius: 3)),
      ),
    };
    canvas
      ..drawPath(
        shape,
        Paint()
          ..color = edge
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 5,
      )
      ..drawPath(shape, Paint()..color = tint.background);
    if (card == MiniCard.sheet) {
      canvas.drawPath(
        Path()
          ..moveTo(size.width - _fold, 0)
          ..lineTo(size.width, _fold)
          ..lineTo(size.width - _fold + 3, _fold)
          ..quadraticBezierTo(
            size.width - _fold,
            _fold,
            size.width - _fold,
            _fold - 3,
          )
          ..close(),
        Paint()..color = Color.lerp(tint.background, tint.foreground, 0.3)!,
      );
    }
    if (card != MiniCard.ticket) return;
    final dash = Paint()
      ..color = tint.foreground
      ..strokeWidth = 1.4;
    for (var y = 5.5; y < size.height - 5; y += 5) {
      canvas.drawLine(Offset(x, y), Offset(x, y + 2.5), dash);
    }
    final words = Paint()
      ..color = tint.foreground
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.4;
    canvas
      ..drawLine(const Offset(8, 11), const Offset(22, 11), words)
      ..drawLine(const Offset(8, 19), const Offset(17, 19), words);
  }

  @override
  bool shouldRepaint(_MiniPainter old) =>
      old.card != card ||
      old.edge != edge ||
      old.tint.background != tint.background ||
      old.tint.foreground != tint.foreground;
}
