class SensorSettings {
  const SensorSettings({
    this.sensitivity = 1,
    this.deadZone = 0.15,
    this.smoothing = 0.30,
  });

  final double sensitivity;
  final double deadZone;
  final double smoothing;
}
