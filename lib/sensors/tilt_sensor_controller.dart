import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../models/sensor_settings.dart';
import 'tilt_reading.dart';

class TiltSensorController {
  TiltSensorController({
    required this.onReading,
    required this.onError,
    this.settings = const SensorSettings(),
  });

  final ValueChanged<TiltReading> onReading;
  final ValueChanged<Object> onError;
  final SensorSettings settings;

  StreamSubscription<AccelerometerEvent>? _subscription;
  Offset _baseline = Offset.zero;
  Offset _filtered = Offset.zero;
  Offset _latestRaw = Offset.zero;
  double _latestZ = 0;

  void start() {
    if (_subscription != null) return;
    _subscription =
        accelerometerEventStream(samplingPeriod: SensorInterval.gameInterval)
            .listen(
      _handleEvent,
      onError: (Object error) => onError(error),
    );
  }

  void _handleEvent(AccelerometerEvent event) {
    _latestRaw = Offset(-event.x, event.y);
    _latestZ = event.z;
    final delta = _latestRaw - _baseline;
    final magnitude = delta.distance;
    final deadZone = settings.deadZone;
    final adjusted = magnitude <= deadZone
        ? Offset.zero
        : delta * ((magnitude - deadZone) / magnitude);
    final next = adjusted * settings.sensitivity;
    _filtered = Offset(
      _filtered.dx * (1 - settings.smoothing) + next.dx * settings.smoothing,
      _filtered.dy * (1 - settings.smoothing) + next.dy * settings.smoothing,
    );
    onReading(TiltReading(tilt: _filtered, z: _latestZ));
  }

  void calibrate() {
    _baseline = _latestRaw;
    _filtered = Offset.zero;
    onReading(TiltReading(tilt: Offset.zero, z: _latestZ));
  }

  void pause() => _subscription?.pause();

  void resume() {
    if (_subscription?.isPaused ?? false) _subscription?.resume();
  }

  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
  }
}
