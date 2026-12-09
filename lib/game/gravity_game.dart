import 'dart:math';

import 'package:flutter/widgets.dart';

import '../models/game_level.dart';
import '../models/game_obstacle.dart';
import '../models/game_phase.dart';
import '../models/game_settings.dart';
import 'trail_particle.dart';

class GravityGame {
  GravityGame({Random? random, this.settings = const GameSettings()})
      : random = random ?? Random();

  final Random random;
  final GameSettings settings;

  Size size = Size.zero;
  Offset ball = Offset.zero;
  Offset velocity = Offset.zero;
  Offset target = Offset.zero;
  Offset? shieldPickup;
  List<GameObstacle> obstacles = [];
  int score = 0;
  int lives = 3;
  int shieldCharges = 0;
  GamePhase phase = GamePhase.menu;
  final List<TrailParticle> trailParticles = [];
  double _trailSpawnElapsed = 0;

  static const double dangerAlertDistance = 72;
  static const int maximumTrailParticles = 12;
  static const double _trailSpawnInterval = 0.04;
  double get radius => 14;
  double get targetRadius => 12;
  GameLevel get level => GameLevel.forScore(score, settings);
  int get targetsUntilNextLevel => level.targetsUntilNext(score, settings);
  double get dangerDistance {
    if (obstacles.isEmpty) return double.infinity;
    var closest = double.infinity;
    for (final obstacle in obstacles) {
      final nearest = Offset(
        ball.dx.clamp(obstacle.bounds.left, obstacle.bounds.right).toDouble(),
        ball.dy.clamp(obstacle.bounds.top, obstacle.bounds.bottom).toDouble(),
      );
      closest = min(closest, max(0, (ball - nearest).distance - radius));
    }
    return closest;
  }

  double get dangerIntensity =>
      (1 - dangerDistance / dangerAlertDistance).clamp(0.0, 1.0).toDouble();

  void reset(Size nextSize) {
    score = 0;
    lives = settings.startingLives;
    shieldCharges = 0;
    shieldPickup = null;
    phase = GamePhase.menu;
    trailParticles.clear();
    _trailSpawnElapsed = 0;
    _configureBoard(nextSize);
    ball = Offset(nextSize.width / 2, nextSize.height / 2);
    velocity = Offset.zero;
    relocate();
  }

  void resize(Size nextSize) {
    if (nextSize == size) return;
    final oldSize = size;
    final hasPreviousSize = oldSize.width >= 40 && oldSize.height >= 40;
    final ballX = hasPreviousSize ? ball.dx / oldSize.width : 0.5;
    final ballY = hasPreviousSize ? ball.dy / oldSize.height : 0.5;
    final velocityX = hasPreviousSize ? velocity.dx / oldSize.width : 0.0;
    final velocityY = hasPreviousSize ? velocity.dy / oldSize.height : 0.0;
    trailParticles.clear();
    _trailSpawnElapsed = 0;
    _configureBoard(nextSize);
    ball = Offset(ballX * nextSize.width, ballY * nextSize.height);
    velocity = Offset(velocityX * nextSize.width, velocityY * nextSize.height);
    relocate();
    if (shieldPickup != null) _spawnShieldPickup();
  }

  void _configureBoard(Size nextSize) {
    size = nextSize;
    obstacles = [
      GameObstacle(Rect.fromLTRB(nextSize.width * .12, nextSize.height * .30,
          nextSize.width * .45, nextSize.height * .35)),
      GameObstacle(Rect.fromLTRB(nextSize.width * .55, nextSize.height * .60,
          nextSize.width * .88, nextSize.height * .65)),
      GameObstacle(Rect.fromLTRB(nextSize.width * .20, nextSize.height * .78,
          nextSize.width * .60, nextSize.height * .83)),
    ];
  }

  void start() {
    if (phase == GamePhase.menu) phase = GamePhase.playing;
  }

  void pause() {
    if (phase == GamePhase.playing) phase = GamePhase.paused;
  }

  void resume() {
    if (phase == GamePhase.paused) phase = GamePhase.playing;
  }

  bool hits(Offset point, double collisionRadius, Rect rect) {
    final nearest = Offset(
      point.dx.clamp(rect.left, rect.right).toDouble(),
      point.dy.clamp(rect.top, rect.bottom).toDouble(),
    );
    return (point - nearest).distance <= collisionRadius;
  }

  void relocate() {
    target = _randomOpenPosition(targetRadius + 4, radius + targetRadius + 12);
  }

  void _spawnShieldPickup() {
    if (shieldCharges >= 2) {
      shieldPickup = null;
      return;
    }
    shieldPickup = _randomOpenPosition(
      12,
      radius + 24,
      targetDistance: radius + targetRadius + 12,
    );
  }

  Offset _randomOpenPosition(
    double obstaclePadding,
    double ballDistance, {
    double targetDistance = 0,
  }) {
    for (var i = 0; i < 300; i++) {
      final point = Offset(
        20 + random.nextDouble() * max(0, size.width - 40),
        20 + random.nextDouble() * max(0, size.height - 40),
      );
      final clearOfObstacle = !obstacles.any(
        (obstacle) => hits(point, obstaclePadding, obstacle.bounds),
      );
      if ((point - ball).distance > ballDistance &&
          (point - target).distance > targetDistance &&
          clearOfObstacle) {
        return point;
      }
    }
    return const Offset(20, 20);
  }

  /// Returns 1 for a target, 2 for a shield, -1 for damage, -2 for shield use.
  int step(Offset tilt, double dt) {
    if (phase != GamePhase.playing || size.width < 40 || size.height < 40) {
      return 0;
    }

    final acceleration = settings.baseAcceleration * level.difficultyMultiplier;
    velocity = (velocity + tilt * (acceleration * dt)) *
        pow(level.damping, dt * 60).toDouble();
    if (velocity.distance > settings.maximumSpeed) {
      velocity = velocity / velocity.distance * settings.maximumSpeed;
    }
    final previousBall = ball;
    final nextPosition = ball + velocity * dt;
    if (nextPosition.dx < radius || nextPosition.dx > size.width - radius) {
      velocity = Offset(-velocity.dx * .65, velocity.dy);
    }
    if (nextPosition.dy < radius || nextPosition.dy > size.height - radius) {
      velocity = Offset(velocity.dx, -velocity.dy * .65);
    }
    ball = Offset(
      nextPosition.dx.clamp(radius, size.width - radius).toDouble(),
      nextPosition.dy.clamp(radius, size.height - radius).toDouble(),
    );
    _updateTrail(previousBall, dt);

    if (shieldPickup != null &&
        (ball - shieldPickup!).distance <= radius + 12) {
      shieldPickup = null;
      shieldCharges = min(2, shieldCharges + 1);
      return 2;
    }
    if (obstacles.any((obstacle) => hits(ball, radius, obstacle.bounds))) {
      ball = Offset(size.width / 2, size.height / 2);
      velocity = Offset.zero;
      if (shieldCharges > 0) {
        shieldCharges--;
        return -2;
      }
      lives--;
      if (lives <= 0) phase = GamePhase.gameOver;
      return -1;
    }
    if ((ball - target).distance <= radius + targetRadius) {
      score += settings.pointsPerTarget;
      if (score >= settings.victoryScore) {
        phase = GamePhase.victory;
      } else {
        relocate();
        if (score % settings.pointsPerLevel == 0) _spawnShieldPickup();
      }
      return 1;
    }
    return 0;
  }

  void _updateTrail(Offset previousBall, double dt) {
    for (final particle in trailParticles) {
      particle.update(dt);
    }
    trailParticles.removeWhere((particle) => particle.remainingLife <= 0);

    final movement = ball - previousBall;
    final speed = velocity.distance;
    if (movement.distance <= 0.05 || speed <= 0.75) {
      _trailSpawnElapsed = 0;
      return;
    }

    _trailSpawnElapsed += dt;
    if (_trailSpawnElapsed < _trailSpawnInterval) return;
    _trailSpawnElapsed %= _trailSpawnInterval;
    final direction = velocity / speed;
    trailParticles.add(
      TrailParticle(
        position: previousBall - direction * (radius * 0.35),
        drift: direction * -20,
      ),
    );
    if (trailParticles.length > maximumTrailParticles) {
      trailParticles.removeAt(0);
    }
  }
}
