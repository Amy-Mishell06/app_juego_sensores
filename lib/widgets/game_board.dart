import 'package:material_ui/material_ui.dart';

import '../game/gravity_game.dart';

class GameBoard extends StatelessWidget {
  const GameBoard({required this.game, super.key});

  final GravityGame game;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _GamePainter(game),
        child: const SizedBox.expand(),
      );
}

class _GamePainter extends CustomPainter {
  _GamePainter(this.game);

  final GravityGame game;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(const Color(0xffeef2ff), BlendMode.src);
    final grid = Paint()..color = const Color(0xffdbe3f5);
    for (double x = 0; x < size.width; x += 32) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    for (final obstacle in game.obstacles) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(obstacle.bounds, const Radius.circular(6)),
        Paint()..color = Colors.redAccent,
      );
    }
    canvas.drawCircle(
        game.target, game.targetRadius, Paint()..color = Colors.green);
    if (game.shieldPickup case final pickup?) {
      canvas.drawCircle(pickup, 12, Paint()..color = Colors.deepPurpleAccent);
      canvas.drawCircle(
        pickup,
        7,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
      canvas.drawLine(
        pickup + const Offset(-3, 0),
        pickup + const Offset(3, 0),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 2,
      );
      canvas.drawLine(
        pickup + const Offset(0, -3),
        pickup + const Offset(0, 3),
        Paint()
          ..color = Colors.white
          ..strokeWidth = 2,
      );
    }
    final danger = game.dangerIntensity;
    if (danger > 0) {
      final alpha = (18 + 76 * danger).round();
      canvas.drawCircle(
        game.ball,
        game.radius + 18 + danger * 8,
        Paint()..color = Color.fromARGB(alpha, 238, 45, 54),
      );
    }
    final trailPaint = Paint();
    for (final particle in game.trailParticles) {
      trailPaint.color =
          Colors.deepOrangeAccent.withValues(alpha: particle.opacity);
      canvas.drawCircle(particle.position, particle.radius, trailPaint);
    }
    canvas.drawCircle(
        game.ball, game.radius, Paint()..color = Colors.deepOrange);
    canvas.drawCircle(
        game.ball - const Offset(4, 4), 4, Paint()..color = Colors.white70);
  }

  @override
  bool shouldRepaint(covariant _GamePainter oldDelegate) => true;
}
