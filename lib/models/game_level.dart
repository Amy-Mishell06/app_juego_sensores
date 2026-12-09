import 'game_settings.dart';

class GameLevel {
  const GameLevel(this.number);

  factory GameLevel.forScore(int score, GameSettings settings) {
    return GameLevel(score ~/ settings.pointsPerLevel + 1);
  }

  final int number;

  double get difficultyMultiplier => 1 + (number - 1) * 0.12;

  double get damping => (0.97 - (number - 1) * 0.006).clamp(0.90, 0.97);

  int targetsUntilNext(int score, GameSettings settings) {
    final pointsInLevel = score % settings.pointsPerLevel;
    return ((settings.pointsPerLevel - pointsInLevel) /
            settings.pointsPerTarget)
        .ceil();
  }

  double progress(int score, GameSettings settings) =>
      (score % settings.pointsPerLevel) / settings.pointsPerLevel;
}
