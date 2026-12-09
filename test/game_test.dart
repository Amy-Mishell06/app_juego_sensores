import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_gravity_ball/game/gravity_game.dart';
import 'package:flutter_gravity_ball/models/game_phase.dart';

void main() {
  test('recoger objetivo suma diez puntos', () {
    final g = GravityGame()..reset(const Size(320, 500));
    g.start();
    g.target = g.ball;
    expect(g.step(Offset.zero, .016), 1);
    expect(g.score, 10);
  });
  test('choque resta una vida', () {
    final g = GravityGame()..reset(const Size(320, 500));
    g.start();
    g.ball = g.obstacles.first.bounds.center;
    expect(g.step(Offset.zero, .016), -1);
    expect(g.lives, 2);
  });
  test('cada tres objetivos aumenta el nivel y la dificultad', () {
    final g = GravityGame()..reset(const Size(320, 500));
    g.start();
    g.score = 20;

    g.target = g.ball;
    expect(g.step(Offset.zero, .016), 1);
    expect(g.score, 30);
    expect(g.level.number, 2);
    expect(g.level.difficultyMultiplier, greaterThan(1));
  });

  test('permite navegar entre menu, partida, pausa y reanudacion', () {
    final g = GravityGame()..reset(const Size(320, 500));
    expect(g.phase, GamePhase.menu);

    g.start();
    expect(g.phase, GamePhase.playing);
    g.pause();
    expect(g.phase, GamePhase.paused);
    g.resume();
    expect(g.phase, GamePhase.playing);
  });

  test('termina la partida al perder todas las vidas', () {
    final g = GravityGame()..reset(const Size(320, 500));
    g.start();

    for (var hit = 0; hit < g.settings.startingLives; hit++) {
      g.ball = g.obstacles.first.bounds.center;
      expect(g.step(Offset.zero, .016), -1);
    }

    expect(g.phase, GamePhase.gameOver);
  });

  test('declara victoria al completar el objetivo de puntuacion', () {
    final g = GravityGame()..reset(const Size(320, 500));
    g.start();
    g.score = g.settings.victoryScore - g.settings.pointsPerTarget;
    g.target = g.ball;

    expect(g.step(Offset.zero, .016), 1);
    expect(g.phase, GamePhase.victory);
  });

  test('redimensionar el tablero conserva el estado de la partida', () {
    final g = GravityGame()..reset(const Size(320, 500));
    g.start();
    g.score = 40;
    g.lives = 2;

    g.resize(const Size(360, 540));

    expect(g.phase, GamePhase.playing);
    expect(g.score, 40);
    expect(g.lives, 2);
    expect(g.size, const Size(360, 540));
  });

  test('recoger escudo protege de una colision y conserva la vida', () {
    final g = GravityGame()..reset(const Size(320, 500));
    g.start();
    g.score = 20;
    g.target = g.ball;

    expect(g.step(Offset.zero, .016), 1);
    expect(g.shieldPickup, isNotNull);

    g.ball = g.shieldPickup!;
    expect(g.step(Offset.zero, .016), 2);
    expect(g.shieldCharges, 1);

    g.ball = g.obstacles.first.bounds.center;
    expect(g.step(Offset.zero, .016), -2);
    expect(g.lives, g.settings.startingLives);
    expect(g.shieldCharges, 0);
  });

  test('una partida completa progresa hasta la victoria', () {
    final g = GravityGame()..reset(const Size(320, 500));
    g.start();

    for (var target = 0;
        target < g.settings.victoryScore ~/ g.settings.pointsPerTarget;
        target++) {
      g.target = g.ball;
      expect(g.step(Offset.zero, .016), 1);
    }

    expect(g.score, g.settings.victoryScore);
    expect(g.phase, GamePhase.victory);
  });

  test('el halo de peligro aumenta al acercarse a un obstaculo', () {
    final g = GravityGame()..reset(const Size(320, 500));
    final hazard = g.obstacles.first.bounds;

    g.ball = Offset(hazard.left - g.radius - 5, hazard.center.dy);
    expect(g.dangerDistance, closeTo(5, 0.001));
    final nearIntensity = g.dangerIntensity;

    g.ball = const Offset(310, 480);
    expect(g.dangerIntensity, 0);
    expect(nearIntensity, greaterThan(0.9));
  });

  test('la estela expira durante el juego y se congela al pausar', () {
    final g = GravityGame()..reset(const Size(320, 500));
    g.start();
    g.target = const Offset(300, 450);

    g.step(const Offset(6, 0), .035);
    g.step(const Offset(6, 0), .035);
    expect(g.trailParticles, isNotEmpty);
    final particle = g.trailParticles.first;
    final initialAge = particle.age;
    final initialOpacity = particle.opacity;

    g.pause();
    g.step(const Offset(6, 0), .1);
    expect(particle.age, initialAge);

    g.resume();
    g.step(Offset.zero, .1);
    expect(particle.age, greaterThan(initialAge));
    expect(particle.opacity, lessThan(initialOpacity));
    g.step(Offset.zero, .13);
    g.step(Offset.zero, .13);
    expect(g.trailParticles, isNot(contains(particle)));
  });
}
