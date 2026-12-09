class GameSettings {
  const GameSettings({
    this.startingLives = 3,
    this.pointsPerTarget = 10,
    this.targetsPerLevel = 3,
    this.victoryLevel = 5,
    this.baseAcceleration = 95,
    this.maximumSpeed = 450,
  });

  final int startingLives;
  final int pointsPerTarget;
  final int targetsPerLevel;
  final int victoryLevel;
  final double baseAcceleration;
  final double maximumSpeed;

  int get pointsPerLevel => pointsPerTarget * targetsPerLevel;
  int get victoryScore => pointsPerLevel * victoryLevel;
}
