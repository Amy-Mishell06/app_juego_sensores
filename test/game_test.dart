import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_gravity_ball/game.dart';

void main() {
  test('recoger objetivo suma diez puntos', () {
    final g = GravityGame()..reset(const Size(320, 500));
    g.running = true;
    g.target = g.ball;
    expect(g.step(Offset.zero, .016), 1);
    expect(g.score, 10);
  });
  test('choque resta una vida', () {
    final g = GravityGame()..reset(const Size(320, 500));
    g.running = true;
    g.ball = g.obstacles.first.center;
    expect(g.step(Offset.zero, .016), -1);
    expect(g.lives, 2);
  });
  test('cada tres objetivos aumenta el nivel y la dificultad', () {
    final g = GravityGame()..reset(const Size(320, 500));
    g.running = true;
    g.score = 20;

    g.target = g.ball;
    expect(g.step(Offset.zero, .016), 1);
    expect(g.score, 30);
    expect(g.level, 2);
    expect(g.difficultyMultiplier, greaterThan(1));
  });
}
